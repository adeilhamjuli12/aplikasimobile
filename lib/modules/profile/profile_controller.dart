import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/app_theme.dart';
import '../../data/models/user_model.dart';
import '../../data/services/api_service.dart';

class ProfileController extends GetxController {
  final ApiService _api = Get.find<ApiService>();
  final _box = GetStorage();

  final user = Rxn<UserModel>();
  final isLoading = false.obs;

  final nameC = TextEditingController();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final cached = _box.read('user');
    if (cached != null) {
      user.value = UserModel.fromJson(Map<String, dynamic>.from(cached));
      nameC.text = user.value!.name;
      emailC.text = user.value!.email;
    }

    try {
      final res = await _api.get('/user');
      if (res['user'] != null) {
        user.value = UserModel.fromJson(res['user']);
        await _box.write('user', res['user']);
        nameC.text = user.value!.name;
        emailC.text = user.value!.email;
      }
    } catch (_) {}
  }

  Future<void> updateProfile() async {
    try {
      isLoading.value = true;
      final res = await _api.put('/profile', {
        'name': nameC.text.trim(),
        'email': emailC.text.trim(),
        if (passwordC.text.isNotEmpty) 'password': passwordC.text,
      });

      user.value = UserModel.fromJson(res['user']);
      await _box.write('user', res['user']);
      passwordC.clear();

      Get.snackbar(
        'Sukses',
        'Profil berhasil diperbarui',
        backgroundColor: AppTheme.success,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        'Gagal',
        e.toString().replaceFirst('Exception: ', ''),
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _api.post('/logout', {});
    } catch (_) {}
    await _box.remove('token');
    await _box.remove('user');
    Get.offAllNamed('/login');
  }

  @override
  void onClose() {
    nameC.dispose();
    emailC.dispose();
    passwordC.dispose();
    super.onClose();
  }
}
