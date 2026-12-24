---
title: Overview
tags:
  - runa
  - overview
---

# Overview

runa is one native executable that works with local language models from the terminal. It

- finds and downloads GGUF models from Hugging Face (`runa get`), lists them (`runa ls`) and adds
  files that are already on disk (`runa import`);
- answers one question in its own process (`runa run`);
- keeps models loaded in a background daemon (`runa load`, `runa unload`, `runa ps`,
  `runa status`, `runa daemon up|down|status`);
- serves them over an OpenAI-compatible HTTP API (`runa server start|stop|status`);
- chats with them (`runa chat`), streams what the daemon does (`runa log stream`) and reports the
  machine's hardware (`runa runtime survey`);
- can turn the model commands to a running LM Studio instead of its own daemon
  (`--backend lmstudio`).

Inference runs through [llama.cpp](https://github.com/ggml-org/llama.cpp), which is a git
submodule at `third_party/llama.cpp` and is linked statically into the executable. The command
set follows [`lms`](https://github.com/lmstudio-ai/lms), the LM Studio CLI; runa does not need
LM Studio.

It is for people who run GGUF models on their own machine and want a command line, a daemon and
an OpenAI-compatible endpoint without a desktop application.

## Current state

The code is written in Kotlin/Native. [PLAN.md](../PLAN.md) describes the work as twelve phases
(0 to 11) and marks every one as implemented. The version in `gradle.properties` is `0.1.0-dev`.

What works, by the status lines of the plan and the tests and CI steps behind them:

| Area | State |
| --- | --- |
| Model store, `ls`, `import` | Done |
| Hugging Face downloads, `get` | Done; resumable, checked against SHA-256 |
| llama.cpp engine, `run` | Done; Metal on macOS, CPU on Linux |
| Daemon, `load`, `unload`, `ps`, `status` | Done on macOS and Linux |
| OpenAI-compatible server, `chat` | Done; tools and JSON-schema answers on chat completions |
| Logs, `log stream` | Done |
| LM Studio backend | Done for `ls`, `ps`, `load`, `unload`, `chat`, `get` |
| Hardware survey, `load --auto` | Done |
| Packaging: install script, Homebrew formula, release scripts | Written; no release has been made |

What is open, as the plan and the code state it:

- **No release yet.** The first release is the acceptance run of phase 10. The workflows that
  make a release are not in the repository at present; see [[Build#Releases]].
- **Windows.** `mingwX64` is behind the Gradle property `runa.mingw`, only compiles, and has no
  llama.cpp build; the daemon does not run there.
- **Later items of phase 9:** speculative decoding (`--draft-model`), `--reasoning` controls,
  CUDA and Vulkan builds, `runa runtime ls`.
- **Known limits:** requests to one loaded instance are decoded one after another; reasoning is
  not separated from the answer; embeddings were tested against the fake engine only; `runa chat`
  has no recall of earlier input on the arrow keys.

The plan also keeps open questions for the owner (Windows for 1.0, more GPU backends, features
of the previous implementation) in its last section.

## Relation to other pyrlyn projects

- The brand assets in `brand/` extend the base tokens of `@pyrlyn/brand`, pinned in
  `brand/package.json`.
- The intended release process uses shared workflows of pyrlyn/ci; see [[Build#Releases]] for
  what of it exists today.

## Where to go next

[[getting-started|Getting started]] for use, [[Architecture]] and [[Modules]] for the code,
[[Build]] for building and testing.
