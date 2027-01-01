---
title: runa documentation
tags:
  - runa
  - moc
---

# runa documentation

runa is a command-line tool for local models: it downloads GGUF models, loads them in a background
daemon through llama.cpp, serves them over an OpenAI-compatible API and chats with them.

## Start here

- [[Status]]: availability and current installation path.
- [[Overview]]: what runa is, what works today and what is still open.
- [[getting-started|Getting started]]: from nothing to a model that answers.
- [[install|Installing runa]]: the install script, Homebrew, the archives, what Linux must have.
- [[remaining-work|Remaining work]]: what is still open, by priority.

## Using runa

- [[commands|Commands]]: every command with the help it prints. This file is written by a test
  (`CommandsReferenceTest`) and is not edited by hand, so it carries no frontmatter.
- [[openai|The OpenAI-compatible API]]: endpoints, `curl` and the `openai` Python client.
- [[logs|Logs]]: `runa log stream` and the daemon's log file.
- [[hardware|Hardware survey and load --auto]]: what `runa runtime survey` reports and how
  `runa load --auto` chooses.
- [[lmstudio|LM Studio]]: the same commands against a running LM Studio.

## How it is built

- [[Architecture]]: the two processes, the HTTP APIs between them, the engine boundary.
- [[Modules]]: the Gradle modules, with one note each:
  [[core]], [[platform]], [[config]], [[gguf]], [[store]], [[hub]], [[engine]],
  [[engine-llama]], [[engine-testing]], [[testing]], [[daemon]], [[client]], [[cli]], [[app]].
- [[Build]]: toolchain, build, tests, lint, CI and releases.

## Files outside the vault

- [README](../README.md): the short introduction.
- [PLAN.md](../PLAN.md): the phases of the Kotlin/Native rewrite, their status, and the decisions
  and measurements of each.
- [CONTRIBUTING.md](../CONTRIBUTING.md): how changes are made.
- [AGENTS.md](../AGENTS.md): the rules for this repository, including the documentation rule.
- [brand/README.md](../brand/README.md) and [brand/DESIGN.md](../brand/DESIGN.md): the logo, the
  colour tokens and how they are built.
- [docs/examples/](examples/): the `openai` Python client example that CI runs.
