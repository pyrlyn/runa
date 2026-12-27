# AGENTS.md

If an AGENTS.md or CLAUDE.md exists higher in the tree, follow it too; on conflict, ask the creator.

## What this repo is

runa is a command-line tool for local models, written in Kotlin/Native and built as one executable
for macOS on Apple Silicon and for Linux on x86-64 and arm64. It downloads GGUF models from Hugging
Face, loads them in a background daemon through llama.cpp, serves them over an OpenAI-compatible
HTTP API and chats with them in the terminal. `PLAN.md` holds the phases, their status and the
decisions behind them.

| Path | Role |
| --- | --- |
| `app/` | The `runa` executable and the integration scripts that run it |
| `cli/`, `client/`, `daemon/` | The commands, the HTTP clients they use, and the daemon with its APIs |
| `engine/`, `engine-llama/`, `engine-testing/` | The inference interface, its llama.cpp implementation and the fake for tests |
| `core/`, `platform/`, `config/`, `gguf/`, `store/`, `hub/`, `testing/` | Shared types, OS access, settings, the GGUF reader, the model store, the Hugging Face client, test helpers |
| `build-logic/` | Gradle convention plugins and the CMake task that builds llama.cpp |
| `third_party/llama.cpp` | llama.cpp as a git submodule; third-party code |
| `docs/` | The documentation vault |

## Documentation

Docs and specs are kept in Obsidian format. The repository root is the vault (`.obsidian/`);
notes live in `docs/` and start from `docs/Home.md`.

- Every note starts with YAML frontmatter: `title` and `tags` (the repository name plus the note
  type: `moc`, `overview`, `architecture`, `module`, `guide`, `reference`, `spec`, `research` or
  `adr`).
- Link notes with wiki-links (`[[Note]]`, `[[Note#Heading]]`, `[[Note|text]]`) and embed with
  `![[file]]`. Use Markdown links only for URLs and for source files and folders.
- Every new note is linked from `docs/Home.md` or from a note it links to. No orphan notes and no
  broken wiki-links.
- `README.md`, `AGENTS.md`, `CONTRIBUTING.md`, the changelog and the plan files stay plain GitHub
  Markdown.
- A change that alters behavior a note describes updates that note in the same pull request.

## CI workflows

`.github/workflows/*.yml` are generated from the CUE package in `ci/cue`, which takes the shared
rules from [pyrlyn/ci](https://github.com/pyrlyn/ci). Edit the CUE, never the YAML:

```bash
bash ci/cue/gen.sh         # write the workflows
bash ci/cue/gen.sh check   # fail when they differ
bash ci/cue/gen.sh update  # take the newest pyrlyn/ci, then write them
```
