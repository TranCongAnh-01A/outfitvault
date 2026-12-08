package io.github.tranconganh01a.outfitvault

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.widget.Toast
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.util.UUID

/**
 * Receives `ACTION_SEND text/plain` (channel `outfitvault/share`, Phiên C).
 *
 * Registered as a Flutter plugin so it can follow the activity (new intents,
 * saved state) without extra code in MainActivity.
 *
 * Rules (spec 4.6):
 *  - An accepted Intent gets a fresh `draftId` (UUID) and is consumed at once:
 *    `setIntent(Intent())` plus a flag in the saved state, so a re-created
 *    activity never reads the same share again.
 *  - An Intent with FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY (reopened from Recents)
 *    is ignored: Android hands the old share back and it is not a new event.
 *  - Nothing is created or opened here; Dart only gets the text and the id.
 *
 * Methods: takePending -> {draftId, text, subject?} or null;
 * returnToSource {message?} -> null (PH-03: shows [message] as a toast and
 * moves the task behind the app that shared, so the user lands back there).
 * Native -> Dart hint: onShare (no payload; Dart then calls takePending).
 * `subject` is EXTRA_SUBJECT or EXTRA_TITLE (Chrome puts the page title
 * there, PH-05).
 * The text is untrusted: MIME and length are checked, nothing else is read.
 */
class ShareIntentBridge :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.NewIntentListener,
    ActivityPluginBinding.OnSaveInstanceStateListener {

    companion object {
        const val CHANNEL = "outfitvault/share"
        private const val KEY_CONSUMED = "outfitvault.share.consumed"
        private const val KEY_DRAFT_ID = "outfitvault.share.draftId"
        private const val KEY_TEXT = "outfitvault.share.text"
        private const val KEY_SUBJECT = "outfitvault.share.subject"
        private const val MAX_TEXT = 20_000
        private const val MAX_SUBJECT = 500
    }

    private var channel: MethodChannel? = null
    private var binding: ActivityPluginBinding? = null
    private var activity: Activity? = null

    // True once the launch Intent was looked at (and consumed). Survives
    // activity re-creation through the saved state.
    private var launchIntentHandled = false
    private var pending: Map<String, String>? = null

    override fun onAttachedToEngine(b: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(b.binaryMessenger, CHANNEL).also {
            it.setMethodCallHandler(this)
        }
    }

    override fun onDetachedFromEngine(b: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onAttachedToActivity(b: ActivityPluginBinding) {
        binding = b
        activity = b.activity
        b.addOnNewIntentListener(this)
        b.addOnSaveStateListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() = detach()
    override fun onReattachedToActivityForConfigChanges(b: ActivityPluginBinding) =
        onAttachedToActivity(b)

    override fun onDetachedFromActivity() = detach()

    private fun detach() {
        binding?.removeOnNewIntentListener(this)
        binding?.removeOnSaveStateListener(this)
        binding = null
        activity = null
    }

    // ---- saved state ----------------------------------------------------

    override fun onSaveInstanceState(bundle: Bundle) {
        bundle.putBoolean(KEY_CONSUMED, launchIntentHandled)
        pending?.let {
            bundle.putString(KEY_DRAFT_ID, it["draftId"])
            bundle.putString(KEY_TEXT, it["text"])
            bundle.putString(KEY_SUBJECT, it["subject"])
        }
    }

    override fun onRestoreInstanceState(bundle: Bundle?) {
        if (bundle == null) return
        if (bundle.getBoolean(KEY_CONSUMED, false)) launchIntentHandled = true
        val id = bundle.getString(KEY_DRAFT_ID)
        val text = bundle.getString(KEY_TEXT)
        val subject = bundle.getString(KEY_SUBJECT)
        if (id != null && text != null && pending == null) {
            pending = payload(id, text, subject)
        }
    }

    // ---- intents --------------------------------------------------------

    override fun onNewIntent(intent: Intent): Boolean {
        val accepted = accept(intent)
        activity?.intent = Intent() // consumed either way
        if (accepted) channel?.invokeMethod("onShare", null)
        return accepted
    }

    /** Reads the launch Intent once; later calls see the consumed flag. */
    private fun handleLaunchIntent() {
        if (launchIntentHandled) return
        launchIntentHandled = true
        val a = activity ?: return
        val intent = a.intent
        accept(intent)
        a.intent = Intent()
    }

    /** Validates [intent]; on success stores a new pending share. */
    private fun accept(intent: Intent?): Boolean {
        if (intent == null) return false
        if (intent.action != Intent.ACTION_SEND) return false
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return false
        val type = intent.type ?: return false
        if (!type.equals("text/plain", ignoreCase = true)) return false
        val text = intent.getStringExtra(Intent.EXTRA_TEXT) ?: return false
        if (text.isBlank() || text.length > MAX_TEXT) return false
        pending = payload(UUID.randomUUID().toString(), text, subjectOf(intent))
        return true
    }

    private fun payload(id: String, text: String, subject: String?): Map<String, String> =
        if (subject == null) {
            mapOf("draftId" to id, "text" to text)
        } else {
            mapOf("draftId" to id, "text" to text, "subject" to subject)
        }

    /** Page title sent along with the text, if any (untrusted, length-capped). */
    private fun subjectOf(intent: Intent): String? {
        for (key in arrayOf(Intent.EXTRA_SUBJECT, Intent.EXTRA_TITLE)) {
            val v = intent.getCharSequenceExtra(key)?.toString()?.trim()
            if (!v.isNullOrEmpty() && v.length <= MAX_SUBJECT) return v
        }
        return null
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "takePending" -> {
                handleLaunchIntent()
                val p = pending
                pending = null
                result.success(p)
            }
            "returnToSource" -> {
                val a = activity
                if (a != null) {
                    val message = call.argument<String>("message")
                    if (!message.isNullOrBlank()) {
                        Toast.makeText(a.applicationContext, message, Toast.LENGTH_SHORT).show()
                    }
                    a.moveTaskToBack(true)
                }
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }
}
