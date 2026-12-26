---
title: Build, test and CI
tags:
  - runa
  - guide
---

# Build, test and CI

## Toolchain

| Tool | Where the version is pinned |
| --- | --- |
| JDK, runs Gradle and the Kotlin/Native compiler | [`mise.toml`](../mise.toml) |
| CMake, builds the llama.cpp static libraries | [`mise.toml`](../mise.toml) |
| jactionlint, hk, shellcheck, the workflow lint | [`mise.toml`](../mise.toml) |
| Gradle | [`gradle/wrapper/gradle-wrapper.properties`](../gradle/wrapper/gradle-wrapper.properties) |
| Kotlin, Ktor, Clikt, Mordant, Okio, kotlinx.coroutines, kotlinx.serialization, ktlint | [`gradle/libs.versions.toml`](../gradle/libs.versions.toml) |

The Kotlin/Native toolchain itself is downloaded by the Kotlin Gradle plugin; mise provides only
the JDK, CMake and the lint tools. `min_version` in `mise.toml` is the oldest mise that works.

llama.cpp is a git submodule at `third_party/llama.cpp`, so the checkout needs its submodules.

## Build

```sh
mise install               # JDK 21 and the lint tools from mise.toml
./gradlew build            # every module, tests on the host target, ktlint
./gradlew :app:linkReleaseExecutableMacosArm64   # or LinuxX64 / LinuxArm64
app/build/bin/macosArm64/releaseExecutable/runa.kexe --version
```

Targets are `macosArm64`, `linuxX64` and `linuxArm64` (`build-logic/src/main/kotlin/runa.kmp.gradle.kts`).
`gradle.properties` sets `kotlin.native.ignoreDisabledTargets=true`, so a Linux host skips
`macosArm64` instead of failing. `mingwX64` is added only with `-Pruna.mingw=true`; it compiles
and cannot link, because there is no llama.cpp build for it.

Every module compiles with warnings as errors. Library modules use `explicitApi()`.

The first build of [[engine-llama]] runs CMake on llama.cpp for each enabled target; see that
note for the options.

## Tests

```sh
./gradlew check            # tests of the host target and ktlint; what CI runs
```

- Unit tests are in each module's `commonTest`, with native-only tests in `nativeTest`,
  `unixTest`, `appleTest` and `linuxTest`. A target's tests run only on its own operating system.
- No model weights are in git. Tests build synthetic GGUF headers with the writer of [[gguf]],
  and the daemon and the commands are tested against `FakeEngine` of [[engine-testing]].
- The engine tests on real weights skip unless `RUNA_TEST_MODEL` names a GGUF file. CI sets it
  and runs `./gradlew :engine-llama:<target>Test`, for example `:engine-llama:macosArm64Test`.
- Golden files live in `src/commonTest/fixtures` of a module. When an output change is intended,
  rewrite them:

  ```sh
  RUNA_UPDATE_GOLDEN=1 ./gradlew allTests
  ```

  [[commands]] is one of these files: `RUNA_UPDATE_GOLDEN=1 ./gradlew :cli:allTests` rewrites it
  from the help of every command, and the test fails when it is out of date.

### Integration scripts

The scripts in [`app/integration/`](../app/integration) run a built executable in a home
directory of their own (`RUNA_HOME` in a temporary directory), so they neither see nor disturb a
daemon the user runs.

| Script | Arguments | What it drives |
| --- | --- | --- |
| `install.sh` | `<runa>` | `scripts/install.sh` and `scripts/formula.sh` against locally packed archives, with no network |
| `daemon.sh` | `<runa> <models dir> <model>` | The real daemon: start, load, kill, stop |
| `server.sh` | `<runa> <models dir> <model>` | The OpenAI-compatible server, with `curl` |
| `chat.sh` | `<runa> <models dir> <model>` | `runa chat` in a pipe and its conversations |
| `logs.sh` | `<runa> <models dir> <model>` | `runa log stream` and the log file |
| `openai.sh` | `<runa> <models dir> <model>` | [`docs/examples/openai_client.py`](examples/openai_client.py) with the `openai` Python package |

## Lint and format

- ktlint runs as part of `./gradlew build` and `./gradlew check`. `./gradlew ktlintFormat` fixes
  formatting.
- Workflow files are linted by jactionlint through hk (`hk.pkl`), as a pre-push hook and in
  `hk check`. `mise x -- hk install --mise` installs the hook; `.github/jactionlint.yaml` holds
  the configuration and the baseline.

## CI

[`.github/workflows/ci.yml`](../.github/workflows/ci.yml) runs on pushes to `main` and once per
pull request to `main`, when it is opened, reopened or marked ready for review. Drafts and later
pushes start nothing. To run it again for the last commit, someone with write access comments
`/ci` or `run ci` on the pull request
([`ci-command.yml`](../.github/workflows/ci-command.yml)); the `manual result` job then copies the
outcome of that run to the commit.

The jobs run one after another, and a failed one stops the rest:

| Job | Runner | What it does |
| --- | --- | --- |
| `ktlint` | Linux | `./gradlew ktlintCheck` |
| `linux` | Linux x64 | the steps below for `linuxX64` |
| `macos` | macOS arm64 | the steps below for `macosArm64` |

`linuxArm64` has no CI job. The `linux` and `macos` jobs each

1. checks out with submodules and installs the tools of `mise.toml`;
2. runs `./gradlew check`;
3. links the release executable (`./gradlew :app:linkReleaseExecutable<Target>`) and runs it with
   `--version`;
4. runs `app/integration/install.sh`;
5. fetches the test model `bartowski/Qwen2.5-0.5B-Instruct-GGUF@Q4_K_M` with `runa get` into a
   cache, runs the engine tests on it and checks that the same seed gives the same answer twice;
6. runs the daemon, server, chat, log and OpenAI client integration scripts;
7. uploads the executable as the artifact `runa-<target>`.

Two repository variables change this: `MACOS_CI_DISABLED=true` turns the macOS job into a no-op on
an Ubuntu runner, and `SKIP_CI_TESTS=true` skips the test steps and keeps ktlint and the build. A
green run then says nothing about the tests, so run `./gradlew check` locally.

Dependency updates come from Renovate (`renovate.json`).

## Releases

The version is the `version` of `gradle.properties`; `app` bakes it and the git commit into the
executable.

- `scripts/build-release.sh` builds the release executable of one target
  (`TARGET=<triple> [TAG=vX.Y.Z] scripts/build-release.sh`) into `build/release/<triple>/runa`.
- `scripts/release.sh [patch|minor|major] --dry-run` prints the version that would be released
  and changes nothing; `--local` makes the version commit and stops.
- `scripts/install.sh` and `scripts/formula.sh` are the install script and the generator of the
  Homebrew formula; [[install]] describes them for users.

> [!warning]
> No release has been made, and one cannot be made from the repository as it stands.
> `scripts/release.sh` without an option starts a `bump.yml` workflow, and [[install]] describes
> `bump.yml` and `release.yml`, but neither file exists in `.github/workflows/`: they called
> shared workflows of pyrlyn/ci that no longer exist and were removed with them.

## Brand assets

`brand/` has its own small build: `npm ci && node build.mjs` in that directory writes
`brand/dist/` and the token table of `brand/README.md`. It is not part of the Gradle build.
