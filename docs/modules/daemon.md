---
title: daemon
tags:
  - runa
  - module
---

# daemon

The background process: it holds the loaded models and serves the native and the
OpenAI-compatible API. See [[Architecture]] for how the pieces fit.

## Main entry points

- [`Daemon.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/Daemon.kt): `runDaemon(settings,
  engine)` takes the lock, starts the loopback listener, writes the discovery file and serves
  until SIGTERM or `POST /api/v1/shutdown`.
- [`ModelRegistry.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/ModelRegistry.kt):
  `ModelRegistry`, `LoadSpec`, `LoadDefaults`, `LoadResult`, `LoadEstimate`.
- [`AutoLoad.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/AutoLoad.kt): `machineMemory`
  and the choice `--auto` makes; see [[hardware]].
- [`DaemonApi.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/DaemonApi.kt): the native
  routes.
- [`ChatApi.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/ChatApi.kt) and
  [`Conversations.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/Conversations.kt):
  `/api/v1/chat` and the conversations it keeps in memory.
- [`OpenAiApi.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/OpenAiApi.kt) and
  [`OpenAiTypes.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/OpenAiTypes.kt): the
  `/v1/*` routes and their JSON; see [[openai]].
- [`Generating.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/Generating.kt): writes a
  generation as server-sent events, for the chat and the OpenAI routes alike.
- [`Http.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/Http.kt): `Access` (who may call
  what) and the two listeners; [`Listen.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/Listen.kt)
  starts a server; [`PublicServer.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/PublicServer.kt)
  is the listener `runa server start` opens.
- [`DaemonLog.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/DaemonLog.kt) and
  [`LogFile.kt`](../../daemon/src/commonMain/kotlin/runa/daemon/LogFile.kt): the log bus and the
  rotating file; see [[logs]].

## Depends on

[[engine]] and [[config]] (`api`), [[store]], the Ktor server with the CIO engine and the CORS
plugin, kotlinx.serialization. It does not depend on [[engine-llama]]: the engine is passed in.

## Tests

Against `FakeEngine` of [[engine-testing]], with a real loopback socket where the test is about
HTTP (`PublicServerTest`, `LogStreamTest`) and golden server-sent-event streams in
`daemon/src/commonTest/fixtures`. The tests use [[client]] and the CIO client to call the daemon.
