---
title: engine-llama
tags:
  - runa
  - module
---

# engine-llama

The llama.cpp implementation of `Engine`, and the only module that uses cinterop. No raw pointer
leaves it.

## Main entry points

- [`LlamaEngine.kt`](../../engine-llama/src/nativeMain/kotlin/runa/engine/llama/LlamaEngine.kt):
  `LlamaEngine`. Its `EngineInfo` lists the ggml backends that were compiled in and asks
  `llama_supports_gpu_offload()`.
- [`LlamaModel.kt`](../../engine-llama/src/nativeMain/kotlin/runa/engine/llama/LlamaModel.kt):
  the loaded model; it owns the native model and context and frees them in `close()`.
- [`LlamaLog.kt`](../../engine-llama/src/nativeMain/kotlin/runa/engine/llama/LlamaLog.kt): passes
  llama.cpp's log to the caller.
- Common code, tested without llama.cpp:
  [`ChatTurn.kt`](../../engine-llama/src/commonMain/kotlin/runa/engine/llama/ChatTurn.kt) (the
  JSON that crosses the shim),
  [`Sizing.kt`](../../engine-llama/src/commonMain/kotlin/runa/engine/llama/Sizing.kt) (KV cache
  size, GPU layer count; a corrupt header gives the largest size, never a small one),
  [`StopFilter.kt`](../../engine-llama/src/commonMain/kotlin/runa/engine/llama/StopFilter.kt) and
  [`Utf8Assembler.kt`](../../engine-llama/src/commonMain/kotlin/runa/engine/llama/Utf8Assembler.kt).

## Native build

- [`src/nativeInterop/cinterop/llama.def`](../../engine-llama/src/nativeInterop/cinterop/llama.def)
  declares the headers for cinterop.
- [`src/nativeInterop/shim`](../../engine-llama/src/nativeInterop/shim) is a C API
  (`runa_llama.h`) over llama.cpp's C++ `common` library, which has the chat templates, the tool
  call parsers and the grammars. Its CMake project builds llama.cpp as well.
- [`build.gradle.kts`](../../engine-llama/build.gradle.kts) registers one `cmakeLlama<Target>`
  task per target (`CmakeStaticLibraries` from `build-logic`) and passes the resulting static
  libraries to cinterop. The options turn llama.cpp's tools, examples, server and tests off,
  set `GGML_NATIVE` and OpenMP off, turn Metal on with the shader library embedded on macOS, and
  turn AVX2 and related extensions on for x86-64.
- Linux targets are compiled with the clang and sysroot of the Kotlin/Native distribution, so
  both Linux architectures build on any host; macOS uses Xcode's toolchain.
- `mingwX64` gets the bindings and compiles, but has no llama.cpp libraries and cannot link.
- The llama.cpp version that `EngineInfo` reports is read from the submodule's `CMakeLists.txt`
  into a generated `LlamaBuild.kt`.

## Depends on

[[engine]] (`api`), [[gguf]], [[platform]].

## Tests

`ChatTurnTest`, `SizingTest`, `StopFilterTest` and `Utf8AssemblerTest` need no model.
`LlamaEngineTest` and `LeakTest` skip unless `RUNA_TEST_MODEL` names a GGUF file; see
[[Build#Tests]].
