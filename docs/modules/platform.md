---
title: platform
tags:
  - runa
  - module
---

# platform

Everything that differs between operating systems, behind common declarations. Source sets follow
the hierarchy of `runa.kmp`: `commonMain`, `unixMain` (shared by Linux and macOS), `appleMain`,
`linuxMain` and `mingwMain`.

## Main entry points

- [`RunaPaths.kt`](../../platform/src/commonMain/kotlin/runa/platform/RunaPaths.kt):
  `resolveRunaPaths` and `RunaPaths`. `RUNA_HOME` overrides everything; otherwise Linux honours
  `XDG_CONFIG_HOME`, `XDG_DATA_HOME` and `XDG_STATE_HOME`, Windows uses `%LOCALAPPDATA%\runa`,
  and the fallback is `~/.runa`.
- [`Process.kt`](../../platform/src/commonMain/kotlin/runa/platform/Process.kt): `spawnDetached`,
  `executablePath`, `currentProcessId`, `restrictToOwner`, and `FileLock`, the lock a running
  daemon holds. The Unix implementation of `spawnDetached` detaches with a double `fork` and
  `setsid`.
- [`Files.kt`](../../platform/src/commonMain/kotlin/runa/platform/Files.kt): `writeAtomically`
  and `createHardLink`.
- [`Interrupt.kt`](../../platform/src/commonMain/kotlin/runa/platform/Interrupt.kt):
  `exitOnInterrupt` for Ctrl-C, and `catchTermination` with `terminationRequested` for the
  daemon's SIGTERM.
- [`Hardware.kt`](../../platform/src/commonMain/kotlin/runa/platform/Hardware.kt): `surveyHardware`
  and `HardwareSurvey`, common code over
  [`SystemSources`](../../platform/src/commonMain/kotlin/runa/platform/SystemSources.kt), which
  each operating system implements. What each source reads is in [[hardware]].
- [`Memory.kt`](../../platform/src/commonMain/kotlin/runa/platform/Memory.kt):
  `physicalMemoryBytes`.
- [`Environment.kt`](../../platform/src/commonMain/kotlin/runa/platform/Environment.kt):
  `systemEnv`, `hostOs`.

## Depends on

Okio, exported as `api`.

## Notes

The daemon does not run on Windows: `Process.mingw.kt` says so, because there is no llama.cpp
build for that target.
