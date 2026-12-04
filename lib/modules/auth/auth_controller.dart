import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/app_theme.dart';
import '../../data/models/user_model.dart';
import '../../data/services/api_service.dart';

class AuthController extends GetxController {
  final ApiService _api = Get.find<ApiService>();
  final _box = GetStorage();

  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  final isLoading = false.obs;
  final obscurePass = true.obs;

  UserModel? get currentUser {
    final raw = _box.read('user');
    return raw != null
        ? UserModel.fromJson(Map<String, dynamic>.from(raw))
        : null;
  }

  void _showError(String message) {
    final context = Get.context;
    if (context != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> login() async {
    if (emailC.text.trim().isEmpty || passwordC.text.isEmpty) {
      _showError('Email dan password wajib diisi');
      return;
    }

    try {
      isLoading.value = true;
      final res = await _api.post('/login', {
        'email': emailC.text.trim(),
        'password': passwordC.text,
      });

      await _box.write('token', res['access_token']);
      await _box.write('user', res['user']);

      Get.offAllNamed('/home');
    } catch (e) {
      _showError(e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    emailC.dispose();
    passwordC.dispose();
    super.onClose();
  }
}
