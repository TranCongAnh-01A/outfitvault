import 'package:flutter/services.dart';

/// One share event: text received through `ACTION_SEND text/plain`.
/// [draftId] identifies this event (spec 4.6) and is the idempotency key.
class SharePayload {
  const SharePayload({required this.draftId, required this.text});

  final String draftId;
  final String text;
}

/// Dart side of the share bridge (channel `outfitvault/share`, implemented by
/// `ShareIntentBridge.kt`). The text is untrusted input; this class only
/// transports it. Nothing is stored here.
class ShareBridge {
  ShareBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'outfitvault/share';

  final MethodChannel _channel;

  /// The share waiting to be handled (cold start or a warm one that arrived
  /// while nobody listened), or null. Returned once: asking again gives null.
  Future<SharePayload?> takePending() async {
    try {
      final raw = await _channel.invokeMapMethod<String, String>('takePending');
      if (raw == null) return null;
      final id = raw['draftId'];
      final text = raw['text'];
      if (id == null || id.isEmpty || text == null) return null;
      return SharePayload(draftId: id, text: text);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Calls [onShare] whenever native has a new share (warm start). Pass null
  /// to stop listening. The caller then calls [takePending].
  void listen(void Function()? onShare) {
    if (onShare == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onShare') onShare();
      return null;
    });
  }
}
