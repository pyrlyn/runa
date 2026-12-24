import runa.gguf.GgufSplitPart
import runa.hub.HubFile
import runa.hub.variantsOf

fun main() {
    fun repo(vararg indices: String) = indices.map { HubFile("big-$it", 100, null) }
    val broken = variantsOf(repo("00001-of-00002.gguf", "00003-of-00002.gguf"))
    val duplicate = variantsOf(repo("00001-of-00002.gguf", "00001-of-00002.GGUF"))
    val good = variantsOf(repo("00002-of-00002.GGUF", "00001-of-00002.GGUF"))
    val sibling = GgufSplitPart.parse("big-00002-OF-00003.GGUF")?.fileName(1)
    println("outOfRange=${broken.size} duplicate=${duplicate.size} complete=${good.size} sibling=$sibling")
    check(broken.isEmpty() && duplicate.isEmpty() && good.size == 1 && sibling == "big-00001-OF-00003.GGUF")
}
