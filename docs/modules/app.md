---
title: app
tags:
  - runa
  - module
---

# app

The `runa` executable. It is the only module that names the engine implementation.

## Main entry point

[`Main.kt`](../../app/src/commonMain/kotlin/runa/app/Main.kt): `main` installs the Ctrl-C
handler and calls `runCli` with a `CliEnvironment` that carries the version, the commit, the
`LlamaEngine` constructor and `runDaemon`.

## Build

[`build.gradle.kts`](../../app/build.gradle.kts) declares one executable per native target with
the base name `runa`, and generates `BuildInfo.kt` from the `version` of `gradle.properties` and
the current git commit. `runa --version` prints both.

## Depends on

[[cli]], [[daemon]], [[engine-llama]].

## Integration scripts

[`app/integration/`](../../app/integration) holds shell scripts that run the built executable;
see [[Build#Integration scripts]].
