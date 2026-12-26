---
title: config
tags:
  - runa
  - module
---

# config

Settings and the file through which a command finds the daemon.

## Main entry points

- [`ConfigKey.kt`](../../config/src/commonMain/kotlin/runa/config/ConfigKey.kt): every setting of
  `config.json`, with its type, environment variable, default and check.
- [`ConfigResolver.kt`](../../config/src/commonMain/kotlin/runa/config/ConfigResolver.kt):
  applies the precedence flag, then environment, then `config.json`, then default, and reports
  the source of each value (`ResolvedSetting`, `ConfigSource`).
- [`ConfigFile.kt`](../../config/src/commonMain/kotlin/runa/config/ConfigFile.kt): reads and
  writes `config.json`.
- [`DiscoveryFile.kt`](../../config/src/commonMain/kotlin/runa/config/DiscoveryFile.kt):
  `run/daemon.json`, written by the daemon when it listens, with `DaemonInfo` (pid, port, token,
  version).
- [`DaemonSettings.kt`](../../config/src/commonMain/kotlin/runa/config/DaemonSettings.kt): what a
  daemon is started with.

## Settings

| Key | Environment | Default |
| --- | --- | --- |
| `models_dir` | | `models` under runa's data directory |
| `host` | `RUNA_HOST` | `127.0.0.1` |
| `port` | `RUNA_PORT` | unset: read from the discovery file |
| `backend` | `RUNA_BACKEND` | `runa` |
| `log_level` | `RUNA_LOG_LEVEL` | `info` |
| `log_prompts` | `RUNA_LOG_PROMPTS` | `false` |
| `server.port` | | `7862` |
| `server.bind` | | `127.0.0.1` |
| `server.cors` | | `false` |
| `context_length` | | unset |
| `gpu` | | `max` |
| `ttl` | | unset: never unload |

`runa config get|set|path` are the commands over this module; see [[commands]].

## Depends on

[[core]] and [[platform]] (both `api`), kotlinx.serialization.
