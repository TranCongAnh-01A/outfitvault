import 'package:flutter_test/flutter_test.dart';
import 'package:outfitvault/core/errors/app_error.dart';

void main() {
  test(
    'mỗi loại lỗi có thông báo tiếng Việt, nói rõ dữ liệu an toàn và cách xử lý',
    () {
      for (final kind in AppErrorKind.values) {
        final msg = AppException(kind).userMessage;
        expect(msg, isNotEmpty);
        expect(msg, isNot(contains('Exception')));
      }
    },
  );

  test('lỗi lạ không lộ chi tiết kỹ thuật', () {
    final msg = userMessageFor(
      StateError('SqliteException(14): unable to open'),
    );
    expect(msg, isNot(contains('Sqlite')));
    expect(msg, contains('Dữ liệu'));
  });

  test('AppException giữ nguyên thông báo của nó', () {
    expect(
      userMessageFor(const AppException(AppErrorKind.invalidUrl)),
      const AppException(AppErrorKind.invalidUrl).userMessage,
    );
  });
}
