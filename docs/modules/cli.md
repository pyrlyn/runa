---
title: cli
tags:
  - runa
  - module
---

# cli

The command line: the Clikt command tree, the output, and the logic that finds or starts the
daemon.

## Main entry points

- [`Main.kt`](../../cli/src/commonMain/kotlin/runa/cli/Main.kt): `runCli(args, environment)`
  parses, runs and returns the exit code.
- [`RunaCommand.kt`](../../cli/src/commonMain/kotlin/runa/cli/RunaCommand.kt): the root command
  with the global options (`--json`, `--log-level`, `--log-prompts`, `--quiet`, `--verbose`,
  `--host`, `--port`, `--token`, `--backend`, `-y/--yes`, `-v/--version`) and the subcommands.
- [`CliEnvironment.kt`](../../cli/src/commonMain/kotlin/runa/cli/CliEnvironment.kt): everything
  the CLI reads from the outside world (environment, file system, terminal, HTTP engine,
  hardware, the engine and the daemon), so tests replace all of it.
- [`Globals.kt`](../../cli/src/commonMain/kotlin/runa/cli/Globals.kt): what a command gets from
  the root: resolved settings, paths, the renderer.
- [`commands/`](../../cli/src/commonMain/kotlin/runa/cli/commands): one file per command.
  [`ChatInput.kt`](../../cli/src/commonMain/kotlin/runa/cli/commands/ChatInput.kt) is the input
  state machine of `runa chat`, kept pure so it can be tested alone.
- [`daemon/DaemonConnector.kt`](../../cli/src/commonMain/kotlin/runa/cli/daemon/DaemonConnector.kt):
  finds, probes and starts the daemon; see [[Architecture#Finding the daemon]].
  [`daemon/ModelBackends.kt`](../../cli/src/commonMain/kotlin/runa/cli/daemon/ModelBackends.kt)
  picks the daemon or LM Studio by the `backend` setting.
- [`output/`](../../cli/src/commonMain/kotlin/runa/cli/output): `Renderer` with a human and a
  JSON implementation, table listings, units and statistics.
- [`HelpGroups.kt`](../../cli/src/commonMain/kotlin/runa/cli/HelpGroups.kt): the grouped help.

The hidden command `__daemon` (`DaemonProcessCommand` in `commands/DaemonCommand.kt`) is the
daemon itself; `daemon up` starts the executable again with it.

## Depends on

[[client]], [[store]], [[hub]], [[config]] and [[engine]] (the last two as `api`), Clikt,
Mordant, kotlinx.serialization and kotlinx.coroutines. The engine and the daemon are passed in
through `CliEnvironment`: this module knows no inference backend and does not contain the daemon.

## Tests

The commands run against `FakeDaemon` and `FakeLmStudio` with `FakeEngine`, and their output is
compared with golden files in [`cli/src/commonTest/fixtures`](../../cli/src/commonTest/fixtures).
`CommandsReferenceTest` writes [[commands]] from the help of every command. `CliFuzzTest` is a
property test: damaged command lines must exit with 0, 2 or 3, never with an unexpected error.
