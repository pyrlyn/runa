---
title: engine
tags:
  - runa
  - module
---

# engine

The inference interface. The daemon, `runa run` and the tests see only this module, so no other
module depends on a backend's C API.

## Main entry points

- [`Engine.kt`](../../engine/src/commonMain/kotlin/runa/engine/Engine.kt):
  - `Engine`: `info` (`EngineInfo`: name, version, accelerators, GPU offload),
    `estimateMemory(model, config)` and `load(model, config, onProgress)`.
  - `LoadedModel`: `contextLength`, `supportsEmbeddings`, `tokenize`, `render`, `generate`,
    `embed`, `close`. `generate` returns a cold `Flow<GenerationEvent>` that ends with exactly
    one `GenerationEvent.Finished` unless it is cancelled.
- [`Generation.kt`](../../engine/src/commonMain/kotlin/runa/engine/Generation.kt): the request
  and its parts (`GenerationRequest`, `Prompt`, `Sampling`, `Tool`, `ToolChoice`,
  `ResponseFormat`), the events, `GenerationStats`, `FinishReason`, and `toCompletion`, which
  collects a flow into a `Completion`.

## Depends on

[[core]], Okio and kotlinx.coroutines, all exported as `api`.

## Implementations

[[engine-llama]] (`LlamaEngine`) and [[engine-testing]] (`FakeEngine`).
`EngineContractTest` in this module's tests states what every engine must do, and runs against
`FakeEngine`.
