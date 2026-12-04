# SIBRAND Mobile

Aplikasi Flutter untuk katalog produk dan manajemen stok yang terhubung ke
Laravel.

## Menjalankan aplikasi

1. Jalankan Laravel terlebih dahulu, misalnya `php artisan serve --host=0.0.0.0`.
2. Ambil dependensi Flutter dengan `flutter pub get`.
3. Jalankan aplikasi sesuai target:

   - Android Emulator: `flutter run` (secara bawaan memakai `10.0.2.2:8000`).
   - Web/Windows: `flutter run` (secara bawaan memakai `127.0.0.1:8000`).
   - Perangkat Android fisik: `flutter run --dart-define=API_HOST=http://IP_KOMPUTER:8000`.

`IP_KOMPUTER` adalah alamat IPv4 komputer yang menjalankan Laravel dalam
jaringan Wi-Fi yang sama, misalnya `192.168.1.10`. URL API akan menjadi
`http://IP_KOMPUTER:8000/api`.

Pastikan `APP_URL` Laravel dan konfigurasi CORS mengizinkan alamat aplikasi
yang digunakan. Android sudah diberi izin internet dan cleartext HTTP untuk
pengembangan lokal.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
