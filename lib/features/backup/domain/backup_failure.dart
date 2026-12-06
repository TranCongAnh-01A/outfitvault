/// Reasons a backup operation stops. Messages follow NFR-11: what happened,
/// whether the data is safe, what to do next.
enum BackupFailure {
  busy(
    'Đang có một thao tác sao lưu hoặc khôi phục khác. Dữ liệu của bạn không bị ảnh hưởng, hãy đợi nó xong rồi thử lại.',
  ),
  snapshotFailed(
    'Chưa tạo được bản sao lưu vì dữ liệu hiện tại không đọc được trọn vẹn. Dữ liệu của bạn không bị thay đổi, hãy thử lại sau.',
  ),
  missingMedia(
    'Chưa tạo được bản sao lưu vì thiếu hoặc hỏng một số ảnh trên máy. Dữ liệu của bạn không bị thay đổi.',
  ),
  noSpace(
    'Bộ nhớ không đủ chỗ để lưu file sao lưu. Dữ liệu của bạn vẫn an toàn, hãy giải phóng dung lượng rồi thử lại.',
  ),
  writeFailed(
    'Chưa ghi được file sao lưu vào nơi bạn chọn. Dữ liệu của bạn vẫn an toàn và chưa được tính là đã sao lưu, hãy thử lại hoặc chọn nơi khác.',
  ),
  permissionDenied(
    'Ứng dụng không có quyền ghi vào nơi bạn chọn. Dữ liệu của bạn vẫn an toàn, hãy chọn một thư mục khác.',
  ),
  shareUnavailable(
    'Không mở được bảng chia sẻ. Dữ liệu của bạn vẫn an toàn, hãy dùng "Tạo & lưu file sao lưu" rồi tự tải lên Drive.',
  ),
  unknown(
    'Có lỗi xảy ra khi sao lưu. Dữ liệu của bạn vẫn an toàn và chưa được tính là đã sao lưu, hãy thử lại.',
  );

  const BackupFailure(this.message);
  final String message;
}

class BackupException implements Exception {
  const BackupException(this.failure, [this.detail = '']);
  final BackupFailure failure;

  /// Technical detail for debugging; never shown, never contains user content.
  final String detail;

  String get userMessage => failure.message;

  @override
  String toString() => 'BackupException(${failure.name}) $detail';
}
