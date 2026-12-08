import '../data/export_marker.dart';

/// How long "Để sau" hides the Home reminder, and how old a backup must be
/// before changes since it are worth a reminder.
const backupReminderSnooze = Duration(days: 7);
const backupReminderStaleAfter = Duration(days: 7);

/// Fewest outfits + products before a never-backed-up dataset is worth a
/// reminder (a brand-new install should not nag).
const backupReminderMinItems = 5;

/// Whether Home shows the light backup reminder (UX-17; spec: "nhắc nhẹ", bỏ qua được):
/// based only on the export marker vs `data_revision`, dismissible, and quiet
/// while the data is small or recently backed up.
bool shouldRemindBackup({
  required BackupStatus status,
  required int itemCount,
  required DateTime now,
  DateTime? snoozedUntil,
}) {
  if (itemCount == 0) return false;
  if (snoozedUntil != null && now.isBefore(snoozedUntil)) return false;
  switch (status.state) {
    case BackupState.upToDate:
    case BackupState.restoredUnchanged:
      return false;
    case BackupState.neverBackedUp:
      return itemCount >= backupReminderMinItems;
    case BackupState.changedSinceBackup:
      final last = status.marker!.exportedAt;
      return now.difference(last) >= backupReminderStaleAfter;
  }
}
