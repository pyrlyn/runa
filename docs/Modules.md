---
title: Modules
tags:
  - runa
  - module
---

# Modules

runa is a Kotlin Multiplatform Gradle build of fourteen modules, listed in
[`settings.gradle.kts`](../settings.gradle.kts). Every module applies a convention plugin from
`build-logic/`: `runa.kmp` (the native targets, ktlint, warnings as errors) or `runa.library`
(the same plus `explicitApi()`).

| Module | Purpose |
| --- | --- |
| [[core]] | Domain types, the JSON types and routes of the daemon API, error types, exit codes |
| [[platform]] | Paths, processes, file locks, signals and the hardware survey, per operating system |
| [[config]] | `config.json`, setting precedence, the daemon's discovery file |
| [[gguf]] | Reader and writer of GGUF headers |
| [[store]] | The models on disk: listing, index, import |
| [[hub]] | Hugging Face client: file lists, variant choice, resumable downloads |
| [[engine]] | The inference interfaces `Engine` and `LoadedModel` |
| [[engine-llama]] | The llama.cpp implementation of `Engine`; the only module with cinterop |
| [[engine-testing]] | `FakeEngine`, an engine without weights for tests |
| [[testing]] | `assertGolden`, the golden file check |
| [[daemon]] | The background process: model registry, HTTP APIs, log bus |
| [[client]] | HTTP clients for the daemon and for LM Studio behind one interface |
| [[cli]] | The command tree, output rendering, the chat input state machine |
| [[app]] | `main()` and the `runa` executable |

## Dependencies

Main source sets only, as the `build.gradle.kts` files declare them. Test dependencies are named
in each module's note.

```mermaid
flowchart TD
    app --> cli
    app --> daemon
    app --> engine-llama
    cli --> client
    cli --> store
    cli --> hub
    cli --> config
    cli --> engine
    daemon --> engine
    daemon --> config
    daemon --> store
    client --> core
    engine-llama --> engine
    engine-llama --> gguf
    engine-llama --> platform
    engine-testing --> engine
    engine --> core
    hub --> core
    hub --> gguf
    hub --> platform
    store --> gguf
    store --> config
    config --> core
    config --> platform
    testing --> platform
```

Two rules shape this graph (see [[Architecture#The engine boundary]]): only `app` depends on
`engine-llama`, and `cli` and `daemon` see inference through the interfaces of `engine`.

## Outside the modules

| Path | Content |
| --- | --- |
| `build-logic/` | The convention plugins and `CmakeStaticLibraries`, the Gradle task that builds llama.cpp for a Kotlin/Native target |
| `third_party/llama.cpp` | llama.cpp as a git submodule |
| `app/integration/` | Shell scripts that run the built executable; see [[Build#Integration scripts]] |
| `scripts/` | `install.sh`, `formula.sh`, `build-release.sh`, `release.sh`; see [[install]] |
| `brand/` | Logo, colour tokens and their build script |
