/// Kinds of failures the user can understand and act on (NFR-11).
enum AppErrorKind {
  invalidUrl(
    'Link không hợp lệ. Chỉ nhận link bắt đầu bằng http:// hoặc https://. Dữ liệu của bạn không bị ảnh hưởng.',
  ),
  imageUnreadable(
    'Không đọc được ảnh này. Dữ liệu hiện tại vẫn an toàn, hãy thử chọn ảnh khác.',
  ),
  storageFull(
    'Bộ nhớ điện thoại đã đầy nên chưa lưu được. Dữ liệu cũ vẫn an toàn, hãy giải phóng dung lượng rồi thử lại.',
  ),
  permissionDenied(
    'Ứng dụng chưa có quyền truy cập tệp này. Dữ liệu hiện tại vẫn an toàn, hãy chọn lại tệp để cấp quyền.',
  ),
  unknown(
    'Có lỗi xảy ra. Dữ liệu hiện tại của bạn vẫn an toàn, hãy thử lại sau.',
  );

  const AppErrorKind(this.message);
  final String message;
}

class AppException implements Exception {
  const AppException(this.kind);
  final AppErrorKind kind;

  String get userMessage => kind.message;

  @override
  String toString() => 'AppException(${kind.name})';
}

/// Message safe to show to the end user; never leaks technical details.
String userMessageFor(Object error) =>
    error is AppException ? error.userMessage : AppErrorKind.unknown.message;
