import 'package:flutter/services.dart';

/// Why a document operation failed. The UI message is chosen by the caller.
enum DocumentFailure {
  /// URI missing/null, or not a `content:` URI.
  badUri,

  /// Path outside the app's private storage.
  badPath,
  permissionDenied,
  notFound,

  /// The provider (e.g. Drive) returned no stream or no picker exists.
  provider,
  noSpace,
  io,
  cancelled,
  tooLarge,

  /// Another picker is already open.
  busy,
  unknown,
}

class DocumentBridgeException implements Exception {
  const DocumentBridgeException(this.failure, [this.detail = '']);
  final DocumentFailure failure;
  final String detail;

  @override
  String toString() => 'DocumentBridgeException(${failure.name}) $detail';
}

/// Dart side of the SAF bridge (channel `outfitvault/document`, implemented by
/// `DocumentBridge.kt`). It copies bytes between app-private files and content
/// URIs the user picked; it never stores URIs.
///
/// Phiên D codes against this class; tests can subclass it or supply a mock
/// [MethodChannel].
class DocumentBridge {
  DocumentBridge({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'outfitvault/document';

  /// MIME types offered when picking a backup to restore. Providers label ZIPs
  /// inconsistently, so several are listed.
  static const zipMimeTypes = [
    'application/zip',
    'application/x-zip-compressed',
    'application/octet-stream',
  ];

  final MethodChannel _channel;

  /// Shows `ACTION_CREATE_DOCUMENT`. Returns the new document's URI, or null
  /// when the user cancelled.
  Future<String?> pickCreateDocument({
    required String suggestedName,
    String mimeType = 'application/zip',
  }) {
    return _invoke<String>('pickCreateDocument', {
      'suggestedName': suggestedName,
      'mimeType': mimeType,
    });
  }

  /// Shows `ACTION_OPEN_DOCUMENT`. Returns the chosen URI, or null when the
  /// user cancelled.
  Future<String?> pickOpenDocument({List<String> mimeTypes = zipMimeTypes}) {
    return _invoke<String>('pickOpenDocument', {'mimeTypes': mimeTypes});
  }

  /// Streams [sourcePath] into the document at [uri]. Returns the byte count.
  /// Pass an [operationId] to be able to [cancel]. On failure the partial
  /// document is deleted when the provider allows it.
  Future<int> copyFileToUri({
    required String sourcePath,
    required String uri,
    String? operationId,
  }) async {
    final bytes = await _invoke<int>('copyFileToUri', {
      'sourcePath': sourcePath,
      'uri': uri,
      'operationId': operationId,
    });
    return bytes ?? 0;
  }

  /// Streams the document at [uri] into [destPath]. Returns the byte count.
  /// [maxBytes] aborts with [DocumentFailure.tooLarge] instead of filling the
  /// disk. [destPath] is removed on failure or cancel.
  Future<int> copyUriToFile({
    required String uri,
    required String destPath,
    int? maxBytes,
    String? operationId,
  }) async {
    final bytes = await _invoke<int>('copyUriToFile', {
      'uri': uri,
      'destPath': destPath,
      'maxBytes': maxBytes,
      'operationId': operationId,
    });
    return bytes ?? 0;
  }

  /// Asks a running copy to stop; it then fails with
  /// [DocumentFailure.cancelled].
  Future<void> cancel(String operationId) async {
    await _invoke<Object>('cancel', {'operationId': operationId});
  }

  Future<T?> _invoke<T>(String method, Map<String, Object?> args) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on PlatformException catch (e) {
      throw DocumentBridgeException(_map(e.code), e.message ?? '');
    } on MissingPluginException {
      throw const DocumentBridgeException(
        DocumentFailure.provider,
        'bridge not available on this platform',
      );
    }
  }

  static DocumentFailure _map(String code) => switch (code) {
    'ERR_NULL_URI' || 'ERR_BAD_URI' => DocumentFailure.badUri,
    'ERR_BAD_PATH' => DocumentFailure.badPath,
    'ERR_PERMISSION' => DocumentFailure.permissionDenied,
    'ERR_NOT_FOUND' => DocumentFailure.notFound,
    'ERR_PROVIDER' => DocumentFailure.provider,
    'ERR_NO_SPACE' => DocumentFailure.noSpace,
    'ERR_IO' => DocumentFailure.io,
    'ERR_CANCELLED' => DocumentFailure.cancelled,
    'ERR_TOO_LARGE' => DocumentFailure.tooLarge,
    'ERR_BUSY' => DocumentFailure.busy,
    _ => DocumentFailure.unknown,
  };
}
