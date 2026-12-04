import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../core/api_config.dart';

class ApiService extends GetxService {
  final _box = GetStorage();

  String? get token => _box.read<String>('token');

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  dynamic get(String endpoint, {Map<String, String>? query}) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint')
        .replace(queryParameters: query);
    final res = await http.get(uri, headers: _headers);
    return _handleResponse(res);
  }

  dynamic post(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    final res = await http.post(uri, headers: _headers, body: jsonEncode(body));
    return _handleResponse(res);
  }

  dynamic put(String endpoint, Map<String, dynamic> body) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    final res = await http.put(uri, headers: _headers, body: jsonEncode(body));
    return _handleResponse(res);
  }

  dynamic delete(String endpoint) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    final res = await http.delete(uri, headers: _headers);
    return _handleResponse(res);
  }

  dynamic multipartPost({
    required String endpoint,
    required Map<String, String> fields,
    XFile? file,
    String fileField = 'foto',
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
    final request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });

    request.fields.addAll(fields);

    if (file != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          await file.readAsBytes(),
          filename: file.name,
        ),
      );
    }

    final streamedRes = await request.send();
    final res = await http.Response.fromStream(streamedRes);
    return _handleResponse(res);
  }

  dynamic _handleResponse(http.Response res) {
    dynamic decoded;
    try {
      decoded = res.body.isNotEmpty
          ? jsonDecode(res.body)
          : <String, dynamic>{};
    } on FormatException {
      throw Exception(
        'Server mengirim respons yang tidak valid. Periksa URL API Laravel.',
      );
    }
    final data = decoded is Map
        ? Map<String, dynamic>.from(decoded)
        : <String, dynamic>{'data': decoded};

    if (res.statusCode == 401 && token != null) {
      _box.remove('token');
      _box.remove('user');
      Get.offAllNamed('/login');
      throw Exception('Sesi berakhir, silakan login kembali.');
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      return data;
    } else {
      String message =
          data['message']?.toString() ??
          'Terjadi kesalahan pada server (HTTP ${res.statusCode}).';
      if (data['errors'] != null && data['errors'] is Map) {
        final firstError = (data['errors'] as Map).values.first;
        if (firstError is List && firstError.isNotEmpty) {
          message = firstError.first.toString();
        }
      }
      throw Exception(message);
    }
  }
}
