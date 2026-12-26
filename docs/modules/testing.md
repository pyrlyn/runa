---
title: testing
tags:
  - runa
  - module
---

# testing

Test helpers shared by modules. Its main code is test code elsewhere, so it depends on
`kotlin.test`.

## Main entry point

[`Golden.kt`](../../testing/src/commonMain/kotlin/runa/testing/Golden.kt):

- `assertGolden(name, actual)` compares `actual` with `src/commonTest/fixtures/<name>` of the
  module under test. With `RUNA_UPDATE_GOLDEN=1` it rewrites the file instead.
- `fixture(name)` reads a fixture a test feeds in.

## Depends on

[[platform]], Okio, `kotlin.test`.

## Used by

The tests of [[cli]], [[daemon]] and [[client]]. `CommandsReferenceTest` in `cli` uses it to
write and check [[commands]].
