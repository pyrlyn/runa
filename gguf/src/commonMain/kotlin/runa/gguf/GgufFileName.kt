package runa.gguf

/** The extension of every model file runa handles. */
public const val GGUF_EXTENSION: String = ".gguf"

/** `name-00001-of-00003.gguf`, the naming of llama.cpp's `gguf-split`. */
public data class GgufSplitPart(
    /** The file name without the part suffix and the extension. */
    val stem: String,
    val index: Int,
    val total: Int,
    private val separator: String = "-of-",
    private val extension: String = GGUF_EXTENSION,
) {
    public val isValid: Boolean get() = index in 1..total

    /** The file name of part [index] of the same model. */
    public fun fileName(index: Int): String = "$stem-${pad(index)}$separator${pad(total)}$extension"

    private fun pad(number: Int) = number.toString().padStart(5, '0')

    public companion object {
        private val PATTERN = Regex("(.+)-(\\d{5})(-of-)(\\d{5})(\\.gguf)", RegexOption.IGNORE_CASE)

        /** Null when [fileName] is not a part of a split model. */
        public fun parse(fileName: String): GgufSplitPart? =
            PATTERN.matchEntire(fileName)?.destructured?.let { (stem, index, separator, total, extension) ->
                GgufSplitPart(stem, index.toInt(), total.toInt(), separator, extension)
            }
    }
}

/** One unsplit file, or exactly one of every part of a single split model. */
public fun isCompleteGgufSet(fileNames: List<String>): Boolean {
    val first = fileNames.firstOrNull() ?: return false
    val split = GgufSplitPart.parse(first) ?: return fileNames.size == 1
    if (fileNames.size != split.total) return false
    val indices = mutableSetOf<Int>()
    return fileNames.all { name ->
        val part = GgufSplitPart.parse(name)
        part != null && part.stem == split.stem && part.total == split.total && part.isValid && indices.add(part.index)
    }
}

/** True for a visible file with the `.gguf` extension. */
public fun isGgufFileName(fileName: String): Boolean = fileName.endsWith(GGUF_EXTENSION, ignoreCase = true) && !fileName.startsWith(".")

/** The file name without `.gguf` and without a split-part suffix. */
public fun ggufStem(fileName: String): String = GgufSplitPart.parse(fileName)?.stem ?: fileName.dropLast(GGUF_EXTENSION.length)

// The quantization tag that converters put at the end of a file name: `-Q4_K_M`, `.IQ3_XXS`, `-f16`.
private val QUANTIZATION_SUFFIX = Regex("[-._]((?:I?Q\\d|TQ\\d|BF\\d|F\\d)[A-Z0-9_]*)$", RegexOption.IGNORE_CASE)

/** The quantization named at the end of a file stem, in upper case; for when the metadata is not at hand. */
public fun quantizationInName(stem: String): String? =
    QUANTIZATION_SUFFIX
        .find(stem)
        ?.groupValues
        ?.get(1)
        ?.uppercase()

/** [stem] without its quantization tag: the model's own name. */
public fun withoutQuantization(stem: String): String = stem.replace(QUANTIZATION_SUFFIX, "")
