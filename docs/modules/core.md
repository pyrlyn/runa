---
title: core
tags:
  - runa
  - module
---

# core

Domain types that every other module shares, and the wire format of the daemon's native API.
It has no dependency on another module.

## Main entry points

- [`ModelKey.kt`](../../core/src/commonMain/kotlin/runa/core/ModelKey.kt): `ModelKey`, the
  `publisher/repo` name of a model, and `ModelKind`.
- [`LoadConfig.kt`](../../core/src/commonMain/kotlin/runa/core/LoadConfig.kt) and
  [`GpuOffload.kt`](../../core/src/commonMain/kotlin/runa/core/GpuOffload.kt): how a model is
  loaded; `GpuOffload` is `off`, `max` or a share from 0 to 1.
- [`Errors.kt`](../../core/src/commonMain/kotlin/runa/core/Errors.kt): `UserInputError`,
  `BackendError` and `ExitCode`. The exit codes they map to are listed in [[commands]].
- [`api/DaemonApi.kt`](../../core/src/commonMain/kotlin/runa/core/api/DaemonApi.kt): the JSON
  types of the native API (`DaemonStatus`, `ModelList`, `LoadRequest`, `LoadResponse`,
  `UnloadRequest`, `ServerRequest` and others), the shared `DaemonJson` configuration and
  `DaemonRoutes`, the route paths.
- [`api/ChatApi.kt`](../../core/src/commonMain/kotlin/runa/core/api/ChatApi.kt): the types of
  `/api/v1/chat` and of its stream.
- [`api/LogEvent.kt`](../../core/src/commonMain/kotlin/runa/core/api/LogEvent.kt): one event of
  the log stream; see [[logs]].
- [`Hosts.kt`](../../core/src/commonMain/kotlin/runa/core/Hosts.kt): `isLoopbackHost` and
  `httpUrl`.
- [`Backend.kt`](../../core/src/commonMain/kotlin/runa/core/Backend.kt) and
  [`LogLevel.kt`](../../core/src/commonMain/kotlin/runa/core/LogLevel.kt): the values of the
  `backend` and `log_level` settings.

## Depends on

kotlinx.serialization (JSON), exported as `api`.

## Used by

[[config]], [[hub]], [[engine]], [[client]] directly, and every module above them. The daemon
writes the API types and [[client]] reads them, so the two cannot drift apart.
