---
title: gguf
tags:
  - runa
  - module
---

# gguf

A pure-Kotlin reader of GGUF headers. It reads the header only, in order, so the cost does not
depend on the size of the weights.

## Main entry points

- [`GgufReader.kt`](../../gguf/src/commonMain/kotlin/runa/gguf/GgufReader.kt): `readGgufHeader`.
  Limits on metadata entries and array elements reject corrupt or hostile headers before they
  cost memory; a file that is not a readable GGUF fails with `GgufFormatException`.
- [`GgufHeader.kt`](../../gguf/src/commonMain/kotlin/runa/gguf/GgufHeader.kt): `GgufHeader`, its
  metadata and tensors (`GgufTensor`).
- [`GgufValue.kt`](../../gguf/src/commonMain/kotlin/runa/gguf/GgufValue.kt): the metadata value
  types.
- [`GgufFileName.kt`](../../gguf/src/commonMain/kotlin/runa/gguf/GgufFileName.kt): what a file
  name tells: `isGgufFileName`, `quantizationInName`, `withoutQuantization`, split parts
  (`GgufSplitPart`).
- [`GgufWriter.kt`](../../gguf/src/commonMain/kotlin/runa/gguf/GgufWriter.kt): writes headers;
  the tests of this and other modules build synthetic model files with it, so no weights are in
  git.

## Depends on

Okio, exported as `api`.

## Tests

`GgufReaderTest`, `GgufFileNameTest` and `GgufFuzzTest`, a property test with a seeded random
source: written headers are read back the same, and damaged headers are read or refused with
`GgufFormatException` and nothing else.
