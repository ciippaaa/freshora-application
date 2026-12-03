# Cara pakai

1. `flutter create fresh_umkm`  (di folder kosong), lalu timpa `lib/` dan `pubspec.yaml` dengan isi folder ini.
2. `flutter pub get`
3. Android: di `android/app/src/main/AndroidManifest.xml`
   - sebelum `<application`: `<uses-permission android:name="android.permission.INTERNET"/>`
   - di tag `<application`: tambahkan `android:usesCleartextTraffic="true"`
4. iOS (opsional): `NSPhotoLibraryUsageDescription` di Info.plist untuk image_picker.
5. Jalankan:
   - Emulator Android: `flutter run` (otomatis pakai http://10.0.2.2:8000)
   - HP asli: `flutter run --dart-define=API_HOST=http://IP_LAPTOP:8000`
6. Kalau endpoint/field backend beda -> edit `lib/core/config.dart` dan `lib/models/models.dart`.
