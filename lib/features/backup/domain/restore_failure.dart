/// Reasons a restore stops. Every message says what happened, that the current
/// data is untouched (or restored), and what to do next (NFR-11).
enum RestoreFailure {
  busy(
    'Đang có một thao tác sao lưu hoặc khôi phục khác. Dữ liệu hiện tại không bị ảnh hưởng, hãy đợi nó xong rồi thử lại.',
  ),
  notABackup(
    'File này không phải bản sao lưu của OutfitVault hoặc đã bị hỏng. Dữ liệu hiện tại không bị thay đổi, hãy chọn file khác.',
  ),
  corrupt(
    'File sao lưu bị lỗi hoặc thiếu dữ liệu nên không dùng được. Dữ liệu hiện tại không bị thay đổi, hãy thử tải lại file hoặc dùng bản sao lưu khác.',
  ),
  unsafe(
    'Không đọc được file này (có thể bị hỏng hoặc không phải bản sao lưu của OutfitVault). Dữ liệu của bạn vẫn nguyên vẹn, hãy chọn file khác.',
  ),
  tooLarge(
    'File sao lưu quá lớn so với giới hạn của ứng dụng. Dữ liệu hiện tại không bị thay đổi.',
  ),
  needsAppUpdate(
    'Bản sao lưu này được tạo bởi phiên bản OutfitVault mới hơn. Hãy cập nhật ứng dụng rồi thử lại. Dữ liệu hiện tại không bị thay đổi.',
  ),
  unsupportedVersion(
    'Phiên bản dữ liệu của bản sao lưu này không còn được hỗ trợ. Dữ liệu hiện tại không bị thay đổi.',
  ),
  noSpace(
    'Bộ nhớ không đủ chỗ để khôi phục. Dữ liệu hiện tại không bị thay đổi, hãy giải phóng dung lượng rồi thử lại.',
  ),
  readFailed(
    'Không đọc được file sao lưu (có thể do mất mạng khi đọc từ Google Drive). Dữ liệu hiện tại không bị thay đổi, hãy thử lại.',
  ),
  permissionDenied(
    'Ứng dụng không có quyền đọc file này. Dữ liệu hiện tại không bị thay đổi, hãy chọn lại file.',
  ),
  sessionExpired(
    'Phiên khôi phục đã hết hạn hoặc đã bị hủy. Dữ liệu hiện tại không bị thay đổi, hãy chọn lại file.',
  ),
  activationFailed(
    'Không mở được dữ liệu khôi phục nên ứng dụng đã quay về dữ liệu cũ. Dữ liệu của bạn vẫn nguyên vẹn, hãy thử lại hoặc dùng bản sao lưu khác.',
  ),
  unknown(
    'Có lỗi xảy ra khi khôi phục. Dữ liệu hiện tại của bạn vẫn an toàn, hãy thử lại.',
  );

  const RestoreFailure(this.message);
  final String message;
}

class RestoreException implements Exception {
  const RestoreException(this.failure, [this.detail = '']);
  final RestoreFailure failure;

  /// Technical detail; never shown, never contains user content.
  final String detail;

  String get userMessage => failure.message;

  @override
  String toString() => 'RestoreException(${failure.name}) $detail';
}
