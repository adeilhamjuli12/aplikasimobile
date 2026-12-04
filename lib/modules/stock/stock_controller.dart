import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../core/app_theme.dart';
import '../../data/models/product_model.dart';
import '../../data/services/api_service.dart';
import '../auth/auth_controller.dart';
import '../dashboard/dashboard_controller.dart';
import '../products/product_controller.dart';

class StockController extends GetxController {
  final ApiService _api = Get.find<ApiService>();
  final _box = GetStorage();

  final products = <ProductModel>[].obs;
  final localLogs = [].obs;
  final isLoading = true.obs;
  final isSubmitting = false.obs;

  final selectedTipe = 'masuk'.obs;
  final jumlahC = TextEditingController();
  final keteranganC = TextEditingController();

  @override
  void onInit() {
    super.onInit();
    loadLocalLogs();
    fetchStocks();
  }

  void loadLocalLogs() {
    final saved = _box.read<List>('local_stock_logs') ?? [];
    localLogs.value = saved.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  Future<void> fetchStocks() async {
    try {
      isLoading.value = true;
      final res = await _api.get('/products');
      final list = (res['data'] as List? ?? [])
          .map((e) => ProductModel.fromJson(e))
          .toList();
      list.sort((a, b) => a.stok.compareTo(b.stok));
      products.value = list;
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> submitAdjustment(ProductModel product) async {
    final qty = int.tryParse(jumlahC.text.trim()) ?? 0;
    if (qty <= 0) {
      Get.snackbar(
        'Validasi',
        'Jumlah stok minimal 1 pcs',
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
      );
      return;
    }

    if (selectedTipe.value == 'keluar' && product.stok < qty) {
      Get.snackbar(
        'Stok Kurang',
        'Sisa stok saat ini hanya ${product.stok} pcs.',
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
      );
      return;
    }

    final stokSebelum = product.stok;
    final stokSesudah = selectedTipe.value == 'masuk'
        ? stokSebelum + qty
        : stokSebelum - qty;

    try {
      isSubmitting.value = true;

      await _api.multipartPost(
        endpoint: '/products/${product.id}',
        fields: {
          '_method': 'PUT',
          'kode_produk': product.kodeProduk,
          'nama_produk': product.namaProduk,
          'kategori': product.kategori,
          'ukuran': product.ukuran,
          'warna': product.warna,
          'bahan': product.bahan ?? '',
          'harga': product.harga.toString(),
          'stok': stokSesudah.toString(),
          'status': product.status,
          'deskripsi': product.deskripsi ?? '',
        },
      );

      final userName = Get.find<AuthController>().currentUser?.name ?? 'Admin';
      final newLog = {
        'kode_produk': product.kodeProduk,
        'nama_produk': product.namaProduk,
        'tipe': selectedTipe.value,
        'jumlah': qty,
        'stok_sebelum': stokSebelum,
        'stok_sesudah': stokSesudah,
        'keterangan': keteranganC.text.trim().isNotEmpty
            ? keteranganC.text.trim()
            : (selectedTipe.value == 'masuk'
                  ? 'Restock barang'
                  : 'Barang keluar / terjual'),
        'user_name': userName,
      };

      localLogs.insert(0, newLog);
      await _box.write('local_stock_logs', localLogs.toList());

      jumlahC.clear();
      keteranganC.clear();
      Get.back();

      await fetchStocks();
      if (Get.isRegistered<DashboardController>()) {
        Get.find<DashboardController>().fetchDashboard();
      }
      if (Get.isRegistered<ProductController>()) {
        Get.find<ProductController>().fetchProducts();
      }

      Get.snackbar(
        'Stok Diperbarui',
        'Stok ${product.namaProduk} menjadi $stokSesudah pcs.',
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
      isSubmitting.value = false;
    }
  }

  @override
  void onClose() {
    jumlahC.dispose();
    keteranganC.dispose();
    super.onClose();
  }
}
