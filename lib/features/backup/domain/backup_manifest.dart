import 'dart:convert';

/// Why a manifest (or an archive entry name) was refused.
class BackupManifestException implements Exception {
  const BackupManifestException(this.reason);
  final String reason;

  @override
  String toString() => 'BackupManifestException($reason)';
}

/// Path rules for payload files inside a backup ZIP (spec 9.6).
///
/// Only `database/outfitvault.sqlite` and `media/<safe name>.<jpg|png>` are
/// accepted. Everything else (including `manifest.json`, which is not a payload)
/// is rejected, as are traversal, absolute and backslash paths.
class BackupPaths {
  const BackupPaths._();

  static const manifestName = 'manifest.json';
  static const databasePath = 'database/outfitvault.sqlite';

  static final _media = RegExp(r'^media/[A-Za-z0-9_-]{1,80}\.(jpg|png)$');

  static bool isMedia(String path) => _media.hasMatch(path);

  static bool isPayloadPath(String path) =>
      path == databasePath || isMedia(path);
}

/// One payload file listed in the manifest.
class BackupFileEntry {
  const BackupFileEntry({
    required this.path,
    required this.bytes,
    required this.sha256,
  });

  final String path;
  final int bytes;
  final String sha256;

  Map<String, Object?> toJson() => {
    'path': path,
    'bytes': bytes,
    'sha256': sha256,
  };
}

class BackupCounts {
  const BackupCounts({
    required this.outfits,
    required this.products,
    required this.media,
  });

  final int outfits;
  final int products;
  final int media;

  Map<String, Object?> toJson() => {
    'outfits': outfits,
    'products': products,
    'media': media,
  };
}

/// `manifest.json` of a backup ZIP, format version 1 (spec 9.3).
///
/// [parse] is strict: a backup is untrusted input (LOCAL_RULE C), so unknown
/// shapes are refused rather than guessed.
class BackupManifest {
  const BackupManifest({
    required this.formatVersion,
    required this.databaseSchemaVersion,
    required this.appVersion,
    required this.minAppVersion,
    required this.sourceDatasetId,
    required this.dataRevision,
    required this.backupId,
    required this.createdAtUtc,
    required this.counts,
    required this.files,
  });

  static const formatName = 'outfitvault.backup';
  static const currentFormatVersion = 1;

  final int formatVersion;
  final int databaseSchemaVersion;
  final String appVersion;
  final String minAppVersion;
  final String sourceDatasetId;
  final int dataRevision;
  final String backupId;
  final DateTime createdAtUtc;
  final BackupCounts counts;
  final List<BackupFileEntry> files;

  Map<String, Object?> toJson() => {
    'format': formatName,
    'formatVersion': formatVersion,
    'databaseSchemaVersion': databaseSchemaVersion,
    'appVersion': appVersion,
    'minAppVersion': minAppVersion,
    'sourceDatasetId': sourceDatasetId,
    'dataRevision': dataRevision,
    'backupId': backupId,
    'createdAtUtc': createdAtUtc.toUtc().toIso8601String(),
    'counts': counts.toJson(),
    'files': [for (final f in files) f.toJson()],
  };

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  static final _sha = RegExp(r'^[0-9a-f]{64}$');
  static final _version = RegExp(r'^\d{1,4}\.\d{1,4}\.\d{1,4}$');
  static final _id = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  /// Parses and validates [text]. Throws [BackupManifestException].
  static BackupManifest parse(String text) {
    final Object? json;
    try {
      json = jsonDecode(text);
    } on FormatException {
      throw const BackupManifestException('manifest is not valid JSON');
    }
    if (json is! Map<String, Object?>) {
      throw const BackupManifestException('manifest root is not an object');
    }
    final root = json;

    T need<T>(String key) {
      final v = root[key];
      if (v is! T) {
        throw BackupManifestException('field "$key" missing/invalid');
      }
      return v;
    }

    if (need<String>('format') != formatName) {
      throw const BackupManifestException('unknown format');
    }
    final formatVersion = need<int>('formatVersion');
    final schema = need<int>('databaseSchemaVersion');
    final revision = need<int>('dataRevision');
    if (formatVersion < 1 || schema < 1 || revision < 0) {
      throw const BackupManifestException('version out of range');
    }
    final appVersion = need<String>('appVersion');
    final minApp = need<String>('minAppVersion');
    if (!_version.hasMatch(appVersion) || !_version.hasMatch(minApp)) {
      throw const BackupManifestException('bad app version');
    }
    final sourceId = need<String>('sourceDatasetId');
    final backupId = need<String>('backupId');
    if (!_id.hasMatch(sourceId) || !_id.hasMatch(backupId)) {
      throw const BackupManifestException('bad id');
    }
    final created = DateTime.tryParse(need<String>('createdAtUtc'));
    if (created == null) {
      throw const BackupManifestException('bad createdAtUtc');
    }

    final countsJson = need<Map<String, Object?>>('counts');
    int count(String key) {
      final v = countsJson[key];
      if (v is! int || v < 0) {
        throw BackupManifestException('counts.$key invalid');
      }
      return v;
    }

    final counts = BackupCounts(
      outfits: count('outfits'),
      products: count('products'),
      media: count('media'),
    );

    final seen = <String>{};
    final files = <BackupFileEntry>[];
    for (final raw in need<List<Object?>>('files')) {
      if (raw is! Map<String, Object?>) {
        throw const BackupManifestException('file entry is not an object');
      }
      final path = raw['path'];
      final bytes = raw['bytes'];
      final sha = raw['sha256'];
      if (path is! String || !BackupPaths.isPayloadPath(path)) {
        throw const BackupManifestException('file path not allowed');
      }
      if (bytes is! int || bytes < 0) {
        throw const BackupManifestException('file size invalid');
      }
      if (sha is! String || !_sha.hasMatch(sha)) {
        throw const BackupManifestException('file hash invalid');
      }
      if (!seen.add(path.toLowerCase())) {
        throw const BackupManifestException('duplicate file path');
      }
      files.add(BackupFileEntry(path: path, bytes: bytes, sha256: sha));
    }
    if (!seen.contains(BackupPaths.databasePath)) {
      throw const BackupManifestException('database file not listed');
    }

    return BackupManifest(
      formatVersion: formatVersion,
      databaseSchemaVersion: schema,
      appVersion: appVersion,
      minAppVersion: minApp,
      sourceDatasetId: sourceId,
      dataRevision: revision,
      backupId: backupId,
      createdAtUtc: created.toUtc(),
      counts: counts,
      files: files,
    );
  }
}
