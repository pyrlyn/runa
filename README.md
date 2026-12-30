> [!WARNING]
> **In development.** This project has no stable release yet.

<h1><picture><source media="(prefers-color-scheme: dark)" srcset="assets/logo-dark.svg"><img src="assets/logo.svg" width="32" height="32" align="absmiddle" alt=""></picture> runa</h1>

Local models from the terminal: download GGUF models, load them in a background daemon, serve
them over an OpenAI-compatible API and chat with them, in one native binary.

runa is being rewritten in **Kotlin/Native**. The command set follows
[`lms`](https://github.com/lmstudio-ai/lms), the LM Studio CLI, but runa runs models itself
through llama.cpp and does not need LM Studio.

The implementation plan, phases and acceptance criteria are in [`PLAN.md`](PLAN.md).

## Install

[View the source on GitHub](https://github.com/pyrlyn/runa). There is no published
GitHub Release or Homebrew formula yet, so the downloadable installer is not available.
Build from source below. Planned release installers, archive formats and Linux
requirements are described in [`docs/install.md`](docs/install.md).

## Documentation

- [`docs/Home.md`](docs/Home.md): the map of all documentation, an Obsidian vault.
- [`docs/getting-started.md`](docs/getting-started.md): from nothing to a model that answers.
- [`docs/commands.md`](docs/commands.md): every command and its options, written from `--help`.
- [`docs/openai.md`](docs/openai.md): the OpenAI-compatible API, with `curl` and the `openai`
  Python client.
- [`docs/logs.md`](docs/logs.md): what the daemon and its models do, and what its log file holds.
- [`docs/lmstudio.md`](docs/lmstudio.md): the models of a running LM Studio through the same
  commands.
- [`docs/hardware.md`](docs/hardware.md): what `runa runtime survey` tells about a machine, and
  how `runa load --auto` chooses by it.
- [`docs/install.md`](docs/install.md): installation, and how a release is made.

## Build

```sh
mise install               # JDK 21 and the lint tools from mise.toml
./gradlew build            # every module, tests on the host target, ktlint
./gradlew :app:linkReleaseExecutableMacosArm64   # or LinuxX64 / LinuxArm64
app/build/bin/macosArm64/releaseExecutable/runa.kexe --version
```

## Licence

GPL-3.0 ([`LICENSE`](LICENSE)); for a commercial licence see [`PRICING.md`](PRICING.md).
