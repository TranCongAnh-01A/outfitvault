import 'dart:convert';
import 'dart:io';

import '../../../core/storage/dataset_paths.dart';

/// `datasets/<id>/export_marker.json` (spec 7.6): the revision of the snapshot
/// that was last written successfully to a destination.
class ExportMarker {
  const ExportMarker({
    required this.revision,
    required this.exportedAt,
    required this.filename,
  });

  final int revision;
  final DateTime exportedAt;
  final String filename;

  Map<String, Object?> toJson() => {
    'version': 1,
    'revision': revision,
    'exportedAt': exportedAt.toUtc().toIso8601String(),
    'filename': filename,
  };
}

/// What the Backup screen says about the current dataset.
enum BackupState {
  /// No marker: `Chưa tạo bản sao lưu cho dữ liệu hiện tại`.
  neverBackedUp,

  /// Marker revision equals the current revision.
  upToDate,

  /// Marker revision differs: there are changes not in the last backup.
  changedSinceBackup,

  /// PH-07: no marker, but the data was restored from a backup file and
  /// nothing changed since, so that file still holds all of it.
  restoredUnchanged,
}

/// PH-07: the backup a restored dataset came from (`restore_info.json`,
/// written by restore). Not a marker: it says nothing about this device
/// having exported anything (spec 7.6: a restored dataset has no marker).
class RestoreOrigin {
  const RestoreOrigin({required this.revision, required this.backupCreatedAt});

  /// `data_revision` of the backup's snapshot.
  final int revision;
  final DateTime backupCreatedAt;
}

class BackupStatus {
  const BackupStatus({required this.state, this.marker, this.restoredFrom});
  final BackupState state;
  final ExportMarker? marker;

  /// Set for [BackupState.restoredUnchanged].
  final RestoreOrigin? restoredFrom;

  static BackupStatus evaluate({
    required ExportMarker? marker,
    required int currentRevision,
    RestoreOrigin? restoredFrom,
  }) {
    if (marker == null) {
      if (restoredFrom != null && restoredFrom.revision == currentRevision) {
        return BackupStatus(
          state: BackupState.restoredUnchanged,
          restoredFrom: restoredFrom,
        );
      }
      return const BackupStatus(state: BackupState.neverBackedUp);
    }
    return BackupStatus(
      state: marker.revision == currentRevision
          ? BackupState.upToDate
          : BackupState.changedSinceBackup,
      marker: marker,
    );
  }
}

/// Reads/writes the marker. Writing is atomic (temp file + rename) and never
/// touches the database, so it cannot change `data_revision`.
class ExportMarkerStore {
  ExportMarkerStore(this.paths);

  final DatasetPaths paths;

  /// Null when there is no marker or it is unreadable: an untrustworthy marker
  /// must read as "never backed up", never as "up to date".
  Future<ExportMarker?> read(String datasetId) async {
    final file = File(paths.exportMarkerFile(datasetId));
    try {
      if (!await file.exists()) return null;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map<String, Object?>) return null;
      final revision = json['revision'];
      final at = DateTime.tryParse('${json['exportedAt']}');
      final name = json['filename'];
      if (revision is! int || revision < 0 || at == null || name is! String) {
        return null;
      }
      return ExportMarker(
        revision: revision,
        exportedAt: at.toUtc(),
        filename: name,
      );
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  Future<void> write(String datasetId, ExportMarker marker) async {
    final target = paths.exportMarkerFile(datasetId);
    await Directory(paths.datasetDir(datasetId)).create(recursive: true);
    final tmp = File('$target.tmp');
    final raf = await tmp.open(mode: FileMode.write);
    try {
      await raf.writeString(jsonEncode(marker.toJson()));
      await raf.flush();
    } finally {
      await raf.close();
    }
    await tmp.rename(target);
  }
}

/// PH-07: reads `restore_info.json` of [datasetId]. Null when the dataset was
/// not restored or the file is unreadable (then the usual "never backed up"
/// applies, which is the safe side).
Future<RestoreOrigin?> readRestoreOrigin(
  DatasetPaths paths,
  String datasetId,
) async {
  final file = File(paths.restoreInfoFile(datasetId));
  try {
    if (!await file.exists()) return null;
    final json = jsonDecode(await file.readAsString());
    if (json is! Map<String, Object?>) return null;
    final revision = json['backupDataRevision'];
    final at = DateTime.tryParse('${json['backupCreatedAtUtc']}');
    if (revision is! int || revision < 0 || at == null) return null;
    return RestoreOrigin(revision: revision, backupCreatedAt: at.toUtc());
  } on FormatException {
    return null;
  } on FileSystemException {
    return null;
  }
}
