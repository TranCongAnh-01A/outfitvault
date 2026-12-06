# OutfitVault — hướng dẫn cho bạn bè

OutfitVault là app lưu **bộ phối đồ** và **link mua** ngay trên điện thoại. Không cần tài khoản, không cần mạng để dùng; dữ liệu của bạn chỉ nằm trên máy bạn.

## 1. Cài đặt
1. Tải file `OutfitVault-<số phiên bản>.apk` mà mình gửi cho bạn.
2. (Nên làm) Kiểm tra file không bị sửa: so SHA-256 của file với chuỗi mình gửi kèm.
   - Máy tính Windows: mở PowerShell, gõ `Get-FileHash <đường dẫn file> -Algorithm SHA256`.
   - Android: dùng app tính hash bất kỳ trên Play Store, hoặc nhờ mình kiểm tra.
   - Hai chuỗi phải giống hệt nhau. Khác thì **đừng cài**.
3. Mở file APK trên điện thoại. Android sẽ hỏi cho phép "Cài đặt ứng dụng không rõ nguồn gốc" cho app bạn đang dùng để mở file (Chrome, Zalo, Files...): bật cho đúng app đó, rồi cài.
4. Nếu **Google Play Protect** hiện cảnh báo "Ứng dụng chưa được quét / không rõ nhà phát triển": đây là bình thường vì app không có trên Play Store. Chọn "Thêm chi tiết" rồi "Vẫn cài đặt". Chỉ làm nếu SHA-256 đã khớp và file đến từ mình.
5. Muốn cập nhật bản mới: cứ mở APK mới và cài đè, **dữ liệu được giữ nguyên**. Đừng gỡ app trước, gỡ app là mất dữ liệu.

## 2. Dùng cơ bản
- Tab **Bộ đồ**: nút `+` để thêm bộ đồ (chọn ảnh là lưu được, tên không bắt buộc) hoặc thêm món đồ.
- Mở một bộ, thêm **Slot** (áo, quần, giày...) rồi gắn món. Chạm vào món để mở link mua.
- Tab **Muốn mua** và **Đã có**: món bạn muốn mua và món bạn đã có. Đánh dấu "đã có" thì mọi bộ chứa món đó cập nhật theo.
- **Lưu nhanh từ link:** trong Chrome hay app mua sắm, bấm Chia sẻ rồi chọn OutfitVault; form lưu món sẽ mở sẵn link.
- Nút kính lúp: tìm có hoặc không dấu.

## 3. Sao lưu — quan trọng
Dữ liệu chỉ nằm trên máy. **Mất máy, đổi máy, hay gỡ app là mất hết nếu chưa sao lưu.**
1. Vào **Cài đặt → Sao lưu & khôi phục → Tạo & lưu file sao lưu**.
2. Chọn nơi lưu. Nếu thấy **Google Drive** thì chọn Drive; nếu không thấy, lưu vào **Tải xuống** rồi tự tải file lên Drive.
3. Màn hình sẽ báo "Đã sao lưu" hoặc "Có thay đổi chưa sao lưu". Nên sao lưu sau mỗi lần thêm nhiều thứ.
4. File sao lưu chứa ảnh, link, ghi chú và giá của bạn: **giữ trong Drive riêng tư, đừng chia sẻ công khai.**

## 4. Chuyển sang máy mới
1. Máy cũ: sao lưu như mục 3, rồi chắc chắn file ZIP đã nằm trên Drive hoặc đã chép ra máy tính.
2. Máy mới: cài OutfitVault (mục 1), tải file ZIP về máy.
3. Mở app → **Cài đặt → Sao lưu & khôi phục → Khôi phục từ file**, chọn file ZIP. App kiểm tra file, cho bạn xem trước số bộ đồ, món và ảnh, rồi bạn bấm **Thay thế** để khôi phục.
4. Nếu file hỏng hoặc không đúng, app báo và **dữ liệu hiện tại không bị đổi**.

## 5. Gặp sự cố
- App báo "Chưa mở được dữ liệu" hoặc "Cần kiểm tra dữ liệu": dữ liệu của bạn vẫn còn. Đóng hẳn app (vuốt khỏi danh sách ứng dụng gần đây) rồi mở lại. Nếu vẫn thế, **đừng gỡ app**, nhắn mình.
- Máy báo hết dung lượng khi sao lưu hoặc khôi phục: giải phóng bớt bộ nhớ rồi thử lại.
- Dùng app khác hãng điện thoại, thấy Drive không hiện trong danh sách chọn nơi lưu: dùng cách lưu vào Tải xuống rồi tự tải lên Drive; và nhắn mình biết máy nào để mình ghi nhận.
- App không có quyền mạng nên **không gửi dữ liệu đi đâu**; chỉ khi bạn bấm vào link mua thì trình duyệt/app mua sắm mới mở.
