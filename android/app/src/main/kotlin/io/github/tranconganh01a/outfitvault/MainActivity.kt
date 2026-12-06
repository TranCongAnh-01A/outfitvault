package io.github.tranconganh01a.outfitvault

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    // channels: document (Phiên A)
    private var documentBridge: DocumentBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        documentBridge = DocumentBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        // channels: share (Phiên C) is registered below this line.
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        documentBridge?.dispose()
        documentBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    @Deprecated("Forwarded to the document picker bridge")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (documentBridge?.onActivityResult(requestCode, resultCode, data) == true) return
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }
}
