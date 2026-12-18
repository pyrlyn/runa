---
title: Architecture
tags:
  - runa
  - architecture
---

# Architecture

runa is one executable that plays two roles: the command a person types, and a background daemon
that keeps models in memory. The two talk over HTTP on a loopback port. The design, with the
reasons for each decision, is section 5 of [PLAN.md](../PLAN.md); this note describes what the
code does.

## Processes

```mermaid
flowchart LR
    user([terminal]) --> cli
    other([other programs]) -->|"/v1/* OpenAI API"| public

    subgraph cliproc["runa (command process)"]
        cli["cli: Clikt commands"]
        local["store, hub, gguf, platform"]
        oneshot["engine (runa run)"]
        cli --> local
        cli --> oneshot
    end

    subgraph daemonproc["runa __daemon (background process)"]
        private["private listener, 127.0.0.1"]
        public["public listener (server start)"]
        api["DaemonApi, ChatApi, OpenAiApi"]
        registry["ModelRegistry"]
        engine["Engine: LlamaEngine"]
        private --> api
        public --> api
        api --> registry --> engine
    end

    cli -->|"/api/v1/* with the daemon's token"| private
    cli -.->|"--backend lmstudio"| lmstudio([LM Studio REST API])
    local -->|HTTPS| hf([Hugging Face Hub])
    engine --> llama["llama.cpp (static libraries)"]
    oneshot --> llama
```

- **Local commands** need no daemon: `ls`, `import`, `get`, `run`, `runtime survey`, `config`,
  `version`, `completion`. `runa run` loads the model in the command's own process and unloads
  it when the answer is written.
- **Daemon commands** (`load`, `ps`, `chat`, `server start`, `log stream`, `daemon up`) find the
  daemon and start it when it does not run. `status`, `daemon status`, `server status`,
  `server stop` and `unload` never start it.
- **The daemon** is the same executable started with the hidden command `__daemon`
  (`DaemonProcessCommand` in `cli`). On Unix it is detached with a double `fork` and `setsid`
  (`platform/src/unixMain/kotlin/runa/platform/Process.unix.kt`), so it is not a child of the
  command that started it.

## Finding the daemon

`DaemonConnector` (`cli/src/commonMain/kotlin/runa/cli/daemon/DaemonConnector.kt`) decides which
daemon a command talks to.

1. The daemon takes a lock on `run/daemon.lock` and holds it for as long as it runs
   (`runDaemon` in `daemon/src/commonMain/kotlin/runa/daemon/Daemon.kt`). A second daemon for the
   same directory fails to take the lock and exits.
2. Once its loopback listener is up, the daemon writes `run/daemon.json` with its pid, port,
   token and version (`DiscoveryFile` and `DaemonInfo` in `config`).
3. A command reads that file and then checks the lock, not the pid: a pid can be reused, a lock
   cannot outlive its process. A discovery file whose lock is free is stale and is removed.
4. A command that needs the daemon and finds none starts one and waits up to 30 seconds for it.
5. A daemon named by address (a `--host` that is not loopback, or `--port` with a token) is only
   ever connected to, never started, and needs `--port` and `--token` or `RUNA_TOKEN`.

The file locations come from `RunaPaths` in `platform`; see [[platform]] and
[[getting-started#Settings]].

## The two HTTP APIs

The daemon serves both APIs from the same Ktor CIO server code, on up to two listeners
(`Listener.PRIVATE` and `Listener.PUBLIC` in `daemon/src/commonMain/kotlin/runa/daemon/Http.kt`).

| API | Routes | Used by |
| --- | --- | --- |
| Native | `/api/v1/status`, `/api/v1/models`, `/api/v1/models/load`, `/api/v1/models/unload`, `/api/v1/chat`, `/api/v1/server`, `/api/v1/shutdown`, `/api/v1/logs/stream` | the commands, through `DaemonClient` |
| OpenAI-compatible | `/v1/models`, `/v1/chat/completions`, `/v1/completions`, `/v1/embeddings` | other programs; see [[openai]] |

The native route paths and their JSON types live in `core`
(`core/src/commonMain/kotlin/runa/core/api/DaemonApi.kt`), so the daemon that writes them and the
client that reads them share one definition. The shapes follow LM Studio's v1 REST API, which is
why one interface, `ModelBackend`, serves both runa's daemon and LM Studio; see [[client]].

Access is decided by `Access` in `Http.kt`: the daemon's own token, a random value written to the
discovery file, opens everything. The OpenAI-compatible routes on the public listener are open, or
take the API key that `runa server start --api-key` was given; that key never opens the native
API. `runa server stop` closes the public listener only, and the daemon keeps serving the
commands on its loopback port.

Long answers are server-sent events: load progress, the native chat stream, the OpenAI streaming
chunks and the log stream.

## Loaded models

`ModelRegistry` (`daemon/src/commonMain/kotlin/runa/daemon/ModelRegistry.kt`) holds the loaded
instances. A load takes a `LoadSpec` (model, context length, GPU offload, parallel slots, idle
time to live, identifier, `auto`) and falls back to the `context_length`, `gpu` and `ttl`
settings of `config.json`. It also

- unloads an instance that was idle for longer than its time to live;
- loads a stored model on the first request that names it, once however many requests arrive
  together;
- resolves `--auto` on the daemon's own machine (`AutoLoad.kt`); the rules are in
  [[hardware|Hardware survey and load --auto]].

Conversations of `runa chat` are kept by the daemon in memory only (`Conversations.kt`, the last
1024 responses) and are gone when it stops.

## The engine boundary

`engine` defines two interfaces, `Engine` (memory estimate, load) and `LoadedModel` (tokenize,
render, generate as a `Flow<GenerationEvent>`, embed). The rule of the plan, which the build files
enforce:

- `daemon` and `cli` depend on `engine` only, never on `engine-llama`;
- `app` is the only module that names `LlamaEngine`, and passes its constructor to both
  `runCli` and `runDaemon` (`app/src/commonMain/kotlin/runa/app/Main.kt`).

So every module except `engine-llama` and `app` builds and is tested without the llama.cpp
libraries, against `FakeEngine` of [[engine-testing]]. One contract test
(`engine/src/commonTest/kotlin/runa/engine/EngineContractTest.kt`) states what every engine must
do.

Inside [[engine-llama]], llama.cpp must not be entered twice at once, so each loaded model runs
its calls one at a time on a serial view of `Dispatchers.IO` (`limitedParallelism(1)`). Chat
templates, tool calls and JSON answers come from llama.cpp's C++ `common` library, which cinterop
cannot reach, so a small C shim (`engine-llama/src/nativeInterop/shim`) exposes them as a C API.

## Logs

`DaemonLog` is a bus with three sources: `model` (prompts and answers), `server` (the daemon's
own lines and one line per request) and `runtime` (llama.cpp's log). `runa log stream` reads it
live over `/api/v1/logs/stream`; a listener that falls more than 1024 events behind loses the
oldest. The log file is the daemon's standard output, rotated at 10 MB by `LogFile`. Prompts are
written to the file only with `--log-prompts`. Details for users are in [[logs]].

## Errors and exit codes

`core` defines `UserInputError` (a mistake in what was asked) and `BackendError` (the daemon, the
hub or LM Studio failed). `runCli` (`cli/src/commonMain/kotlin/runa/cli/Main.kt`) turns them into
exit codes 2 and 3; anything else prints a stack trace and exits with 1. The table is at the top
of [[commands]].
