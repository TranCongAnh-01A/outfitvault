package io.github.tranconganh01a.outfitvault

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import androidx.core.content.FileProvider
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * Share sheet for a backup ZIP (channel `outfitvault/backup_share`, Phiên D).
 *
 * Only files inside `<filesDir>/export_tmp/share/` can be shared, through a
 * FileProvider that exposes that single folder with a temporary read grant.
 * The share sheet gives no delivery signal, so Dart never treats a successful
 * call as "backed up".
 *
 * Methods: shareFile {path, mimeType} -> null; errors: ERR_BAD_PATH,
 * ERR_NOT_FOUND, ERR_PROVIDER (no app can handle the share).
 */
class BackupShareBridge(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "outfitvault/backup_share"
    }

    private val channel = MethodChannel(messenger, CHANNEL)

    init {
        channel.setMethodCallHandler(this)
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method != "shareFile") {
            result.notImplemented()
            return
        }
        val path = call.argument<String>("path")
        val mime = call.argument<String>("mimeType") ?: "application/zip"
        if (path.isNullOrEmpty()) {
            result.error("ERR_BAD_PATH", "Missing path", null)
            return
        }
        val shareRoot = File(activity.filesDir, "export_tmp/share").canonicalFile
        val file = File(path).canonicalFile
        if (!file.path.startsWith(shareRoot.path + File.separator)) {
            result.error("ERR_BAD_PATH", "Path is outside the share folder", null)
            return
        }
        if (!file.isFile) {
            result.error("ERR_NOT_FOUND", "File missing", null)
            return
        }
        try {
            val uri = FileProvider.getUriForFile(
                activity,
                "${activity.packageName}.backupshare",
                file,
            )
            val send = Intent(Intent.ACTION_SEND).apply {
                type = mime
                putExtra(Intent.EXTRA_STREAM, uri)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
            }
            activity.startActivity(Intent.createChooser(send, "Chia sẻ file sao lưu"))
            result.success(null)
        } catch (e: ActivityNotFoundException) {
            result.error("ERR_PROVIDER", "No app can share this file", null)
        } catch (e: IllegalArgumentException) {
            result.error("ERR_BAD_PATH", "Path is not shareable", null)
        }
    }
}
