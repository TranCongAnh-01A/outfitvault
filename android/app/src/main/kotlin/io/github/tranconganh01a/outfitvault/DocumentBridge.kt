package io.github.tranconganh01a.outfitvault

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileInputStream
import java.io.FileOutputStream
import java.io.IOException
import java.io.InterruptedIOException
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Storage Access Framework bridge (channel `outfitvault/document`).
 *
 * It only copies bytes between an app-private file and a content URI the user
 * picked, and shows the system pickers. It never keeps URIs and never asks for
 * persistable permissions (MVP, spec section 10).
 *
 * Methods (all errors are PlatformException with one of the ERR_* codes):
 *  - pickCreateDocument {suggestedName, mimeType} -> String? (null = cancelled)
 *  - pickOpenDocument {mimeTypes: List<String>}   -> String? (null = cancelled)
 *  - copyFileToUri {sourcePath, uri, operationId?} -> Long (bytes)
 *  - copyUriToFile {uri, destPath, maxBytes?, operationId?} -> Long (bytes)
 *  - cancel {operationId} -> null
 */
class DocumentBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "outfitvault/document"
        private const val REQUEST_CREATE = 0x4F01
        private const val REQUEST_OPEN = 0x4F02
        private const val BUFFER_SIZE = 64 * 1024
    }

    private val channel = MethodChannel(messenger, CHANNEL)
    private val io = Executors.newCachedThreadPool()
    private val main = Handler(Looper.getMainLooper())
    private val cancels = ConcurrentHashMap<String, AtomicBoolean>()
    private var pendingPicker: MethodChannel.Result? = null

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        io.shutdownNow()
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pickCreateDocument" -> {
                val name = call.argument<String>("suggestedName") ?: "backup.zip"
                val mime = call.argument<String>("mimeType") ?: "application/zip"
                launchPicker(
                    Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = mime
                        putExtra(Intent.EXTRA_TITLE, name)
                    },
                    REQUEST_CREATE,
                    result,
                )
            }
            "pickOpenDocument" -> {
                val mimes = call.argument<List<String>>("mimeTypes") ?: emptyList()
                launchPicker(
                    Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "*/*"
                        if (mimes.isNotEmpty()) {
                            putExtra(Intent.EXTRA_MIME_TYPES, mimes.toTypedArray())
                        }
                    },
                    REQUEST_OPEN,
                    result,
                )
            }
            "copyFileToUri" -> runCopy(call, result, toUri = true)
            "copyUriToFile" -> runCopy(call, result, toUri = false)
            "cancel" -> {
                cancels[call.argument<String>("operationId")]?.set(true)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    // ---- pickers ----------------------------------------------------------

    private fun launchPicker(intent: Intent, code: Int, result: MethodChannel.Result) {
        if (pendingPicker != null) {
            result.error("ERR_BUSY", "A picker is already open", null)
            return
        }
        pendingPicker = result
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, code)
        } catch (e: ActivityNotFoundException) {
            pendingPicker = null
            result.error("ERR_PROVIDER", "No document picker available", null)
        }
    }

    /** Forward from `MainActivity.onActivityResult`. Returns true when handled. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CREATE && requestCode != REQUEST_OPEN) return false
        val result = pendingPicker ?: return true
        pendingPicker = null
        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null) // cancelled or null URI
        } else {
            result.success(uri.toString())
        }
        return true
    }

    // ---- copying ----------------------------------------------------------

    private fun runCopy(call: MethodCall, result: MethodChannel.Result, toUri: Boolean) {
        val uriString = call.argument<String>("uri")
        val path = call.argument<String>(if (toUri) "sourcePath" else "destPath")
        val maxBytes = call.argument<Number>("maxBytes")?.toLong()
        val opId = call.argument<String>("operationId")
        if (uriString.isNullOrEmpty() || path.isNullOrEmpty()) {
            result.error("ERR_NULL_URI", "Missing uri or path", null)
            return
        }
        val uri = Uri.parse(uriString)
        if (uri.scheme != "content") {
            // Never follow file:, intent: etc. (LOCAL_RULE C).
            result.error("ERR_BAD_URI", "Only content URIs are accepted", null)
            return
        }
        val file = File(path)
        if (!isInsideAppStorage(file)) {
            result.error("ERR_BAD_PATH", "Path is outside app storage", null)
            return
        }
        val cancelled = AtomicBoolean(false)
        if (opId != null) cancels[opId] = cancelled

        io.execute {
            var outcome: Result<Long>
            try {
                val bytes = if (toUri) copyFileToUri(file, uri, cancelled)
                else copyUriToFile(uri, file, maxBytes, cancelled)
                outcome = Result.success(bytes)
            } catch (e: BridgeError) {
                outcome = Result.failure(e)
            } catch (e: SecurityException) {
                outcome = Result.failure(BridgeError("ERR_PERMISSION", "Permission denied"))
            } catch (e: java.io.FileNotFoundException) {
                outcome = Result.failure(BridgeError("ERR_NOT_FOUND", "File or document not found"))
            } catch (e: InterruptedIOException) {
                outcome = Result.failure(BridgeError("ERR_CANCELLED", "Cancelled"))
            } catch (e: IOException) {
                val full = e.message?.contains("ENOSPC") == true ||
                    e.message?.contains("No space left", ignoreCase = true) == true
                outcome = Result.failure(
                    BridgeError(if (full) "ERR_NO_SPACE" else "ERR_IO", e.javaClass.simpleName),
                )
            } catch (e: Exception) {
                outcome = Result.failure(BridgeError("ERR_IO", e.javaClass.simpleName))
            } finally {
                if (opId != null) cancels.remove(opId)
            }
            main.post {
                outcome.fold(
                    onSuccess = { result.success(it) },
                    onFailure = {
                        val err = it as? BridgeError
                        result.error(err?.code ?: "ERR_IO", err?.message, null)
                    },
                )
            }
        }
    }

    /** Streams [src] into the document; deletes the partial document on failure. */
    private fun copyFileToUri(src: File, uri: Uri, cancelled: AtomicBoolean): Long {
        if (!src.isFile) throw BridgeError("ERR_NOT_FOUND", "Source file missing")
        val out = activity.contentResolver.openOutputStream(uri, "w")
            ?: throw BridgeError("ERR_PROVIDER", "Provider returned no stream")
        var total = 0L
        var ok = false
        try {
            out.use { o ->
                FileInputStream(src).use { input ->
                    val buf = ByteArray(BUFFER_SIZE)
                    while (true) {
                        if (cancelled.get()) throw BridgeError("ERR_CANCELLED", "Cancelled")
                        val n = input.read(buf)
                        if (n < 0) break
                        o.write(buf, 0, n)
                        total += n
                    }
                    o.flush()
                }
            }
            ok = true
        } finally {
            if (!ok) {
                // Best effort: some providers cannot delete; the user may have to.
                try {
                    DocumentsContract.deleteDocument(activity.contentResolver, uri)
                } catch (_: Exception) {
                }
            }
        }
        return total
    }

    /** Streams the document into [dest]; removes [dest] on failure or cancel. */
    private fun copyUriToFile(
        uri: Uri,
        dest: File,
        maxBytes: Long?,
        cancelled: AtomicBoolean,
    ): Long {
        val input = activity.contentResolver.openInputStream(uri)
            ?: throw BridgeError("ERR_PROVIDER", "Provider returned no stream")
        var total = 0L
        var ok = false
        try {
            dest.parentFile?.mkdirs()
            input.use { i ->
                FileOutputStream(dest).use { o ->
                    val buf = ByteArray(BUFFER_SIZE)
                    while (true) {
                        if (cancelled.get()) throw BridgeError("ERR_CANCELLED", "Cancelled")
                        val n = i.read(buf)
                        if (n < 0) break
                        total += n
                        if (maxBytes != null && total > maxBytes) {
                            throw BridgeError("ERR_TOO_LARGE", "Document exceeds the size limit")
                        }
                        o.write(buf, 0, n)
                    }
                    o.flush()
                    o.fd.sync()
                }
            }
            ok = true
        } finally {
            if (!ok) dest.delete()
        }
        return total
    }

    private fun isInsideAppStorage(file: File): Boolean {
        val root = activity.applicationContext.dataDir.canonicalFile
        val target = file.canonicalFile
        return target.path.startsWith(root.path + File.separator)
    }

    private class BridgeError(val code: String, message: String) : Exception(message)
}
