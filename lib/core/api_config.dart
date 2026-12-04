import 'api_host_stub.dart' if (dart.library.io) 'api_host_io.dart';

class ApiConfig {
  /// URL Laravel tanpa akhiran `/api`.
  ///
  /// Gunakan `--dart-define=API_HOST=http://IP_KOMPUTER:8000` untuk perangkat
  /// fisik atau server yang bukan lokal.
  static const String _configuredHost = String.fromEnvironment('API_HOST');

  static String get hostUrl {
    final host = _configuredHost.isNotEmpty ? _configuredHost : defaultApiHost;
    return host.endsWith('/') ? host.substring(0, host.length - 1) : host;
  }

  static String get baseUrl => '$hostUrl/api';

  static String resolveImageUrl(String? fotoUrl, String? rawPath) {
    String path = '';

    if (rawPath != null && rawPath.isNotEmpty) {
      path = rawPath;
    } else if (fotoUrl != null && fotoUrl.isNotEmpty) {
      final uri = Uri.tryParse(fotoUrl);
      if (uri == null) return '';

      final isLocalHost = uri.host == '127.0.0.1' ||
          uri.host == 'localhost' ||
          uri.host == '10.0.2.2' ||
          fotoUrl.startsWith(hostUrl);

      if (uri.hasScheme && !isLocalHost) {
        return fotoUrl;
      }

      path = uri.path;
    }

    if (path.isEmpty) return '';

    path = path.replaceFirst(RegExp(r'^/?storage/'), '');
    if (path.startsWith('/')) {
      path = path.substring(1);
    }

    return '$baseUrl/media/$path';
  }
}