package ci

import (
	"github.com/pyrlyn/ci/pipeline"
	shared "github.com/pyrlyn/ci/steps"
)

// Gradle build of the Kotlin/Native CLI (PLAN.md, section 10): `./gradlew check` and the release
// executable on each target's own runner, since a target's tests run only on its own OS. Job
// names `<os> (<target>)` are the checks to require on main.
//
// Order: ktlint, then Linux, then macOS; a failed job stops the rest. A pull request starts CI once,
// when it is opened or marked ready for review; drafts and later pushes start nothing. Comment `/ci`
// or `run ci` on the pull request to run it for the last commit (ci-command.yml); `manual-result`
// then copies the result to that commit.
workflows: ci: {
	name: "ci"
	on: {
		push: branches: ["main"]
		pull_request: {
			branches: ["main"]
			types:    pipeline.#PullRequestTypes
		}
		workflow_dispatch: null
	}
	permissions: contents: "read"

	// A pull request and the manual runs on its branch share a group, so a new run replaces the old one.
	concurrency: pipeline.#Concurrency & {"cancel-in-progress": "${{ github.ref != 'refs/heads/main' }}"}
	env: {
		SKIP_TESTS:      "${{ vars.SKIP_CI_TESTS == 'true' }}"
		TEST_MODEL:      "bartowski/Qwen2.5-0.5B-Instruct-GGUF@Q4_K_M"
		TEST_MODEL_FILE: "bartowski/Qwen2.5-0.5B-Instruct-GGUF/Qwen2.5-0.5B-Instruct-Q4_K_M.gguf"
	}
	jobs: {
		workflows: pipeline.#Generated
		ktlint: {
			if:                pipeline.#NotDraft
			"runs-on":         "ubuntu-24.04"
			"timeout-minutes": 20
			steps: [{
				// The submodule too: the Gradle build reads the version of llama.cpp from it.
				uses: shared.#Actions.checkout.ref
				with: {
					submodules:            "recursive"
					"persist-credentials": false
				}
			}, {
				name: "Install tools (mise.toml)"
				uses: shared.#Actions.mise.ref
				with: {
					version: "2026.12.15"
					install: true
				}
			}, {
				uses: shared.#Actions.setupGradle.ref
			}, {
				run: "./gradlew ktlintCheck --console=plain"
			}]
		}
		linux: {
			name:              "ubuntu-24.04 (linuxX64)"
			needs:             ["workflows", "ktlint"]
			"runs-on":         "ubuntu-24.04"
			"timeout-minutes": 60
			env: {
				RUN:          true
				BUILD_TARGET: "linuxX64"
				BUILD_TASK:   "LinuxX64"
			}
			steps: [{
				if:   "env.RUN == 'true'"
				uses: shared.#Actions.checkout.ref
				with: {
					submodules:            "recursive"
					"persist-credentials": false
				}
			}, {
				if:   "env.RUN == 'true'"
				name: "Install tools (mise.toml)"
				uses: shared.#Actions.mise.ref
				with: {
					version: "2026.12.15"
					install: true
				}
			}, {
				if:   "env.RUN == 'true'"
				uses: shared.#Actions.setupGradle.ref
			}, {
				if:   "env.RUN == 'true'"
				name: "Cache the Kotlin/Native toolchain"
				uses: shared.#Actions.cache.ref
				with: {
					path: "~/.konan"
					key:  "konan-${{ runner.os }}-${{ runner.arch }}-${{ hashFiles('gradle/libs.versions.toml') }}"
				}
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Check (tests and ktlint)"
				run:  "./gradlew check --console=plain"
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS == 'true'"
				name: "tests skipped (SKIP_CI_TESTS)"
				run:  #"echo "::notice title=SKIP_CI_TESTS::tests skipped by SKIP_CI_TESTS""#
			}, {
				if:   "env.RUN == 'true'"
				name: "Link the release executable"
				run:  "./gradlew :app:linkReleaseExecutable${{ env.BUILD_TASK }} --console=plain"
			}, {
				if:   "env.RUN == 'true'"
				name: "Smoke test"
				run:  "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe --version"
			}, {

				// Integration (PLAN.md, phase 10): archives packed the way release.yml packs them, installed
				// by scripts/install.sh and named by scripts/formula.sh.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Install script and formula test"
				env: RUNA: "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
				run: #"app/integration/install.sh "$RUNA""#
			}, {

				// Integration (PLAN.md, phase 4): the engine tests skip without real weights, so one small
				// public model is fetched with runa itself, which checks its SHA-256, and kept in a cache.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				id:   "model"
				name: "Cache the test model"
				uses: shared.#Actions.cache.ref
				with: {
					path: "${{ runner.temp }}/runa/models"
					key:  "test-model-qwen2.5-0.5b-instruct-q4_k_m"
				}
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true' && steps.model.outputs.cache-hit != 'true'"
				name: "Download the test model"
				env: RUNA_HOME: "${{ runner.temp }}/runa"
				run: #"app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe --yes get "$TEST_MODEL""#
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Engine tests on the test model"
				env: RUNA_TEST_MODEL: "${{ runner.temp }}/runa/models/${{ env.TEST_MODEL_FILE }}"
				run: "./gradlew :engine-llama:${{ env.BUILD_TARGET }}Test --console=plain"
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "The same seed gives the same answer"
				env: {
					RUNA_HOME: "${{ runner.temp }}/runa"
					RUNA:      "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
				}
				run: """
					ask() { "$RUNA" run "$TEST_MODEL" "Name three colours." --temp 0 --seed 1 --max-tokens 32; }
					first="$(ask)"
					second="$(ask)"
					printf '%s\\n' "$first"
					test -n "$first"
					test "$first" = "$second"

					"""
			}, {

				// Integration (PLAN.md, phase 5): the real daemon process, started, loaded, killed and stopped.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Daemon integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/daemon.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 6): the OpenAI-compatible server, with curl as its client.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Server integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/server.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 6): `runa chat` in a pipe and the conversations behind it.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Chat integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/chat.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 7): `runa log stream` and the daemon's log file.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Log integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/logs.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 6): the example of docs/openai.md, with the official `openai`
				// Python client from PyPI (docs/examples/requirements.txt) as the server's client.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "OpenAI client smoke test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/openai.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {
				if:   "env.RUN == 'true'"
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name:                "runa-${{ env.BUILD_TARGET }}"
					path:                "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					"if-no-files-found": "error"
				}
			}]
		}
		macos: {
			name:  "macos-15 (macosArm64)"
			needs: "linux"
			// MACOS_CI_DISABLED moves the macOS job to Ubuntu as a no-op, so its check still reports.
			"runs-on":         "${{ vars.MACOS_CI_DISABLED == 'true' && 'ubuntu-24.04' || 'macos-15' }}"
			"timeout-minutes": 60
			env: {
				RUN:          "${{ vars.MACOS_CI_DISABLED != 'true' }}"
				BUILD_TARGET: "macosArm64"
				BUILD_TASK:   "MacosArm64"
			}
			steps: [{
				if:   "env.RUN == 'true'"
				uses: shared.#Actions.checkout.ref
				with: {
					submodules:            "recursive"
					"persist-credentials": false
				}
			}, {
				if:   "env.RUN == 'true'"
				name: "Install tools (mise.toml)"
				uses: shared.#Actions.mise.ref
				with: {
					version: "2026.12.15"
					install: true
				}
			}, {
				if:   "env.RUN == 'true'"
				uses: shared.#Actions.setupGradle.ref
			}, {
				if:   "env.RUN == 'true'"
				name: "Cache the Kotlin/Native toolchain"
				uses: shared.#Actions.cache.ref
				with: {
					path: "~/.konan"
					key:  "konan-${{ runner.os }}-${{ runner.arch }}-${{ hashFiles('gradle/libs.versions.toml') }}"
				}
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Check (tests and ktlint)"
				run:  "./gradlew check --console=plain"
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS == 'true'"
				name: "tests skipped (SKIP_CI_TESTS)"
				run:  #"echo "::notice title=SKIP_CI_TESTS::tests skipped by SKIP_CI_TESTS""#
			}, {
				if:   "env.RUN == 'true'"
				name: "Link the release executable"
				run:  "./gradlew :app:linkReleaseExecutable${{ env.BUILD_TASK }} --console=plain"
			}, {
				if:   "env.RUN == 'true'"
				name: "Smoke test"
				run:  "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe --version"
			}, {

				// Integration (PLAN.md, phase 10): archives packed the way release.yml packs them, installed
				// by scripts/install.sh and named by scripts/formula.sh.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Install script and formula test"
				env: RUNA: "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
				run: #"app/integration/install.sh "$RUNA""#
			}, {

				// Integration (PLAN.md, phase 4): the engine tests skip without real weights, so one small
				// public model is fetched with runa itself, which checks its SHA-256, and kept in a cache.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				id:   "model"
				name: "Cache the test model"
				uses: shared.#Actions.cache.ref
				with: {
					path: "${{ runner.temp }}/runa/models"
					key:  "test-model-qwen2.5-0.5b-instruct-q4_k_m"
				}
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true' && steps.model.outputs.cache-hit != 'true'"
				name: "Download the test model"
				env: RUNA_HOME: "${{ runner.temp }}/runa"
				run: #"app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe --yes get "$TEST_MODEL""#
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Engine tests on the test model"
				env: RUNA_TEST_MODEL: "${{ runner.temp }}/runa/models/${{ env.TEST_MODEL_FILE }}"
				run: "./gradlew :engine-llama:${{ env.BUILD_TARGET }}Test --console=plain"
			}, {
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "The same seed gives the same answer"
				env: {
					RUNA_HOME: "${{ runner.temp }}/runa"
					RUNA:      "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
				}
				run: """
					ask() { "$RUNA" run "$TEST_MODEL" "Name three colours." --temp 0 --seed 1 --max-tokens 32; }
					first="$(ask)"
					second="$(ask)"
					printf '%s\\n' "$first"
					test -n "$first"
					test "$first" = "$second"

					"""
			}, {

				// Integration (PLAN.md, phase 5): the real daemon process, started, loaded, killed and stopped.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Daemon integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/daemon.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 6): the OpenAI-compatible server, with curl as its client.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Server integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/server.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 6): `runa chat` in a pipe and the conversations behind it.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Chat integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/chat.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 7): `runa log stream` and the daemon's log file.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "Log integration test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/logs.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {

				// Integration (PLAN.md, phase 6): the example of docs/openai.md, with the official `openai`
				// Python client from PyPI (docs/examples/requirements.txt) as the server's client.
				if:   "env.RUN == 'true' && env.SKIP_TESTS != 'true'"
				name: "OpenAI client smoke test"
				env: {
					RUNA:   "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					MODELS: "${{ runner.temp }}/runa/models"
				}
				run: #"app/integration/openai.sh "$RUNA" "$MODELS" "$TEST_MODEL""#
			}, {
				if:   "env.RUN == 'true'"
				uses: shared.#Actions.uploadArtifact.ref
				with: {
					name:                "runa-${{ env.BUILD_TARGET }}"
					path:                "app/build/bin/${{ env.BUILD_TARGET }}/releaseExecutable/runa.kexe"
					"if-no-files-found": "error"
				}
			}]
		}
		"manual-result": pipeline.#ManualResult & {needs: ["workflows", "ktlint", "linux", "macos"]}
	}
}
