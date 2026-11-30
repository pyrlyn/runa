package runa.platform

import okio.BufferedSink
import okio.FileMetadata
import okio.FileSystem
import okio.IOException
import okio.Path
import kotlin.random.Random

/**
 * Writes [path] through a temporary sibling and a rename, so a crash or a concurrent reader never
 * sees half a file. Creates the parent directories.
 *
 * @throws okio.IOException when the file cannot be written.
 */
public fun FileSystem.writeAtomically(
    path: Path,
    write: BufferedSink.() -> Unit,
) {
    val parent = checkNotNull(path.parent) { "$path has no parent directory" }
    // A name of its own per writer: two writers sharing one temporary file would mix their bytes,
    // and the second rename would find nothing to move.
    val temporary = parent / "${path.name}.${Random.nextLong().toULong().toString(radix = 36)}.tmp"
    createDirectories(parent)
    try {
        write(temporary, writerAction = write)
        atomicMove(temporary, path)
    } catch (e: Throwable) {
        delete(temporary, mustExist = false)
        throw e
    }
}

/**
 * Makes [link] a second name for the file [target]; both must be on the same volume. Okio has no
 * call for this, so it goes to the operating system directly.
 *
 * @throws okio.IOException when the link cannot be created.
 */
public expect fun createHardLink(
    target: Path,
    link: Path,
)

/**
 * The metadata of what [path] names, following a symbolic link: a linked model is as large as its
 * target, not as the link. Null when nothing is there or the link leads nowhere.
 */
public fun FileSystem.resolvedMetadataOrNull(path: Path): FileMetadata? =
    try {
        val metadata = metadataOrNull(path)
        if (metadata?.symlinkTarget == null) metadata else metadataOrNull(canonicalize(path))
    } catch (_: IOException) {
        null
    }
