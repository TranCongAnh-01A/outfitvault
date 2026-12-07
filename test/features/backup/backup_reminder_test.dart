import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/features/backup/data/export_marker.dart';
import 'package:outfitvault/features/backup/domain/backup_reminder.dart';

void main() {
  final now = DateTime.utc(2026, 12, 20);
  BackupStatus changed(DateTime at) => BackupStatus(
    state: BackupState.changedSinceBackup,
    marker: ExportMarker(revision: 1, exportedAt: at, filename: 'x.zip'),
  );
  const never = BackupStatus(state: BackupState.neverBackedUp);

  test('UX-17: không nhắc khi chưa có dữ liệu hoặc mới vài món', () {
    expect(shouldRemindBackup(status: never, itemCount: 0, now: now), isFalse);
    expect(shouldRemindBackup(status: never, itemCount: 4, now: now), isFalse);
    expect(shouldRemindBackup(status: never, itemCount: 5, now: now), isTrue);
  });

  test('UX-17: có thay đổi sau lần sao lưu đã quá 7 ngày thì nhắc', () {
    expect(
      shouldRemindBackup(
        status: changed(now.subtract(const Duration(days: 2))),
        itemCount: 50,
        now: now,
      ),
      isFalse,
    );
    expect(
      shouldRemindBackup(
        status: changed(now.subtract(const Duration(days: 8))),
        itemCount: 50,
        now: now,
      ),
      isTrue,
    );
  });

  test('UX-17: đã sao lưu mới nhất hoặc đang "Để sau" thì không nhắc', () {
    final upToDate = BackupStatus(
      state: BackupState.upToDate,
      marker: ExportMarker(revision: 1, exportedAt: now, filename: 'x'),
    );
    expect(
      shouldRemindBackup(status: upToDate, itemCount: 50, now: now),
      isFalse,
    );
    expect(
      shouldRemindBackup(
        status: never,
        itemCount: 50,
        now: now,
        snoozedUntil: now.add(const Duration(days: 1)),
      ),
      isFalse,
    );
  });
}
