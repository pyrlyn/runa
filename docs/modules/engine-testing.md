---
title: engine-testing
tags:
  - runa
  - module
---

# engine-testing

`FakeEngine`, an `Engine` without a model, for the tests of everything that takes an engine: a
token is a word and the completion echoes the prompt. In a chat it calls a tool when it must,
and asked for JSON it answers `{"echo": prompt}`.

## Main entry point

[`FakeEngine.kt`](../../engine-testing/src/commonMain/kotlin/runa/engine/testing/FakeEngine.kt).

## Depends on

[[engine]] (`api`).

## Used by

The tests of [[engine]], [[daemon]] and [[cli]].
