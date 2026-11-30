package runa.cli.output

import com.github.ajalt.mordant.rendering.TextStyles
import com.github.ajalt.mordant.rendering.Widget
import com.github.ajalt.mordant.table.Borders
import com.github.ajalt.mordant.table.table
import com.github.ajalt.mordant.terminal.Terminal

/**
 * The one table style of runa's listings: no borders, a bold header, two spaces between columns,
 * so rows stay easy to read and to cut with `awk`.
 */
internal fun listing(
    headers: List<String>,
    rows: List<List<String>>,
): Widget =
    table {
        tableBorders = Borders.NONE
        cellBorders = Borders.NONE
        padding { right = 2 }
        header {
            style = TextStyles.bold.style
            row { cellsFrom(headers) }
        }
        body { rows.forEach { row { cellsFrom(it) } } }
    }

/**
 * Shows [rows] as a numbered list and asks which one; Enter takes [default]. Returns the row's
 * index, or null when the input ends without an answer.
 */
internal fun Terminal.pick(
    label: String,
    headers: List<String>,
    rows: List<List<String>>,
    default: Int = 0,
): Int? {
    println(listing(listOf("#") + headers, rows.mapIndexed { index, row -> listOf("${index + 1}") + row }), stderr = true)
    return ask(label, default = "${default + 1}", choices = rows.indices.map { "${it + 1}" })?.toInt()?.minus(1)
}

/**
 * Asks for one line; Enter takes [default], and with [choices] only one of them is taken. Null when
 * the input ends. The question goes to standard error: standard output holds the command's result,
 * and `answer=$(runa chat -p ...)` must capture that alone while the user still sees the question.
 */
internal fun Terminal.ask(
    label: String,
    default: String,
    choices: List<String>? = null,
): String? {
    while (true) {
        print("$label ($default): ", stderr = true)
        val answer = readLineOrNull(hideInput = false)?.trim() ?: return null
        val chosen = answer.ifEmpty { default }
        if (choices == null || chosen in choices) return chosen
        println("Invalid value, choose from [${choices.joinToString(", ")}]", stderr = true)
    }
}
