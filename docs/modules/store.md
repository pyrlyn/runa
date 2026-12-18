---
title: store
tags:
  - runa
  - module
---

# store

The models on disk, laid out as `<models dir>/<publisher>/<repo>/<file>.gguf`, the layout LM
Studio uses. Nothing here needs the daemon.

## Main entry points

- [`ModelStore.kt`](../../store/src/commonMain/kotlin/runa/store/ModelStore.kt): `ModelStore`.
  `list()` returns a `StoreListing`; a file that cannot be read is reported in its `problems`
  instead of failing the listing. The same file holds the import (`ImportSource`, `ImportPlan`,
  `ImportMode`).
- [`StoredModel.kt`](../../store/src/commonMain/kotlin/runa/store/StoredModel.kt): `StoredModel`,
  one variant of a model, and the name matching (`StoreListing.find`, `StoredModel.isNamed`).
- [`ModelIndex.kt`](../../store/src/commonMain/kotlin/runa/store/ModelIndex.kt): the cache of
  parsed headers in the models directory, rewritten when the files changed.

## Depends on

[[gguf]] and [[config]] (both `api`), kotlinx.serialization.

## Used by

[[cli]] for `ls`, `import`, `get` and `run`; [[daemon]] to resolve the model a load names.
