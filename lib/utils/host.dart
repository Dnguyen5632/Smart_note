import 'dart:io' show Platform;

/// Trả về địa chỉ host cố định phù hợp với môi trường chạy:
/// - Android emulator: 10.0.2.2
/// - iOS simulator / desktop / web: 127.0.0.1
String getLocalHostAddress() {
  try {
    if (Platform.isAndroid) return '10.0.2.2';
    return '127.0.0.1';
  } catch (e) {
    // Nếu không xác định nền tảng (ví dụ web), dùng localhost
    return '127.0.0.1';
  }
}

/// Trả về URL base với port (mặc định 8080)
String getLocalHostUrl([int port = 8080]) {
  final host = getLocalHostAddress();
  return 'http://$host:$port';
}
