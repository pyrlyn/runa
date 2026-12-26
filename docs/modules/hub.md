---
title: hub
tags:
  - runa
  - module
---

# hub

The client for the Hugging Face Hub, or a mirror of it.

## Main entry points

- [`HubClient.kt`](../../hub/src/commonMain/kotlin/runa/hub/HubClient.kt): `HubClient` lists the
  files of a repository and downloads them. Redirects are followed by hand, so the access token
  is sent to the Hub's own endpoint only and dropped when the host changes. A gated or missing
  repository is a `UserInputError` that names `HF_TOKEN`.
- [`HubName.kt`](../../hub/src/commonMain/kotlin/runa/hub/HubName.kt): `HubRequest` and `HubRepo`,
  what `owner/repo`, `owner/repo@quantization` or a URL names.
- [`HubVariant.kt`](../../hub/src/commonMain/kotlin/runa/hub/HubVariant.kt): `variantsOf`,
  `defaultVariant` and `fits`, the choice of a quantization by the machine's memory.

## Depends on

[[core]] and [[gguf]] (`api`), [[platform]], the Ktor client core, and one Ktor client engine per
operating system: Darwin on macOS, Curl on Linux, WinHttp on Windows. The build file gives the
reason: the CIO client has no TLS on native.

## Configuration

`runa get` builds the client in [`Globals.kt`](../../cli/src/commonMain/kotlin/runa/cli/Globals.kt)
from `HF_ENDPOINT` (an `https://` URL, or `http://` on localhost) and `HF_TOKEN`.

## Tests

`HubClientTest`, `HubNameTest` and `HubVariantTest` run on Ktor's `MockEngine`; `HttpsSpikeTest`
makes one real HTTPS request.
