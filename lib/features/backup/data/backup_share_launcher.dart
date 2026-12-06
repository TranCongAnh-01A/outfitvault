import 'package:flutter/services.dart';

/// Opens the Android share sheet for a file the app created.
///
/// Implemented natively by `BackupShareBridge.kt` through a FileProvider that
/// only exposes `export_tmp/share/`. It gives no delivery signal, so callers
/// must never treat a returned call as "backed up".
abstract class BackupShareLauncher {
  Future<void> shareFile(String path, String mimeType);
}

class MethodChannelShareLauncher implements BackupShareLauncher {
  MethodChannelShareLauncher({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel(channelName);

  static const channelName = 'outfitvault/backup_share';

  final MethodChannel _channel;

  @override
  Future<void> shareFile(String path, String mimeType) async {
    await _channel.invokeMethod<void>('shareFile', {
      'path': path,
      'mimeType': mimeType,
    });
  }
}
