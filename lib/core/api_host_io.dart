import 'dart:io';

/// Android Emulator memetakan komputer host ke 10.0.2.2. Platform lain yang
/// dijalankan secara lokal dapat mengakses Laravel melalui localhost.
String get defaultApiHost =>
    Platform.isAndroid ? 'http://10.0.2.2:8000' : 'http://127.0.0.1:8000';
