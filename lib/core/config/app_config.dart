import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;

/// SEMUA pengaturan koneksi ke backend ada di sini.
/// Kalau endpoint backend kamu beda, cukup ubah file ini.
class AppConfig {
  // Bisa di-override: flutter run --dart-define=API_HOST=http://192.168.1.10:8000
  static const String _override = String.fromEnvironment('API_HOST');

  static String get host {
    if (_override.isNotEmpty) return _override;
    // Emulator Android tidak bisa akses "localhost" laptop -> pakai 10.0.2.2
    if (!kIsWeb && Platform.isAndroid) return 'http://10.79.167.10:8000';
    return 'http://localhost:8000';
  }

  static String get apiBase => '$host/api';

  // Endpoint
  static const String loginPath = '/auth/login';
  static const String registerPath = '/auth/register';
  static const String productsPath = '/products';
  static const String categoriesPath = '/categories';

  // Nama field file pada multipart upload (multer: upload.single('image'))
  static const String imageField = 'image';

  // Role yang boleh CRUD
  static const List<String> adminRoles = ['admin', 'owner', 'seller'];

  // Batas upload (samakan dengan validasi di backend)
  static const int maxImageBytes = 2 * 1024 * 1024; // 2 MB
  static const List<String> allowedExt = ['jpg', 'jpeg', 'png', 'webp'];

  /// Ubah path gambar dari DB (mis. "/uploads/a.jpg" atau "a.jpg") jadi URL penuh.
  static String? imageUrl(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    if (raw.startsWith('http')) return raw;
    if (raw.startsWith('/')) return '$host$raw';
    return '$host/uploads/$raw';
  }
}
