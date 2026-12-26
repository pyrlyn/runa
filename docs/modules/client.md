---
title: client
tags:
  - runa
  - module
---

# client

The HTTP clients of the commands, behind one interface.

## Main entry points

- [`ModelBackend.kt`](../../client/src/commonMain/kotlin/runa/client/ModelBackend.kt):
  `ModelBackend`, what the model commands need: `models()`, `load()`, `chat()`, `unload()`. Both
  implementations answer in the types of runa's API; what a service does not tell is `null`.
- [`DaemonClient.kt`](../../client/src/commonMain/kotlin/runa/client/DaemonClient.kt): the typed
  client of runa's daemon.
- [`LmStudioBackend.kt`](../../client/src/commonMain/kotlin/runa/client/LmStudioBackend.kt) and
  [`LmStudioApi.kt`](../../client/src/commonMain/kotlin/runa/client/LmStudioApi.kt): the client
  of LM Studio's v1 REST API and its JSON; see [[lmstudio]].
- [`ApiTransport.kt`](../../client/src/commonMain/kotlin/runa/client/ApiTransport.kt): the HTTP
  plumbing both share.

Every call throws `UserInputError` when the service says the request is wrong and `BackendError`
when it cannot be reached, rejects the token or fails.

## Depends on

[[core]] and the Ktor client core (`api`), kotlinx.serialization.

## Tests

`LmStudioBackendTest` runs against the example responses of LM Studio's documentation, kept in
[`client/src/commonTest/fixtures/lmstudio`](../../client/src/commonTest/fixtures/lmstudio) with a
README that names the page each came from.
