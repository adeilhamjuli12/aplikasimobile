import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/app_theme.dart';
import '../../data/models/product_model.dart';
import '../../data/services/api_service.dart';
import '../dashboard/dashboard_controller.dart';
import '../stock/stock_controller.dart';

class ProductController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final products = <ProductModel>[].obs;
  final isLoading = true.obs;
  final isSaving = false.obs;

  final searchQuery = ''.obs;
  final selectedCategory = 'Semua'.obs;
  final categories = ['Semua', 'Kemeja', 'Kaos', 'Celana', 'Jaket', 'Dress'];
  final formCategoryOptions = ['Kemeja', 'Kaos', 'Celana', 'Jaket', 'Dress'];
  final formSizeOptions = ['S', 'M', 'L', 'XL', 'XXL', 'All Size'];

  final kodeC = TextEditingController();
  final namaC = TextEditingController();
  final warnaC = TextEditingController();
  final bahanC = TextEditingController();
  final hargaC = TextEditingController();
  final stokC = TextEditingController();
  final deskripsiC = TextEditingController();

  final formKategori = 'Kemeja'.obs;
  final formUkuran = 'M'.obs;
  final formStatus = 'aktif'.obs;
  final pickedImage = Rxn<XFile>();
  final pickedImageBytes = Rxn<Uint8List>();

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    try {
      isLoading.value = true;
      final res = await _api.get(
        '/products',
        query: {
          if (searchQuery.value.isNotEmpty) 'search': searchQuery.value,
          if (selectedCategory.value != 'Semua')
            'kategori': selectedCategory.value,
        },
      );
      products.value = (res['data'] as List? ?? [])
          .map((e) => ProductModel.fromJson(e))
          .toList();
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }

  void prepareForm([ProductModel? product]) {
    pickedImage.value = null;
    pickedImageBytes.value = null;
    if (product != null) {
      kodeC.text = product.kodeProduk;
      namaC.text = product.namaProduk;
      formKategori.value = formCategoryOptions.contains(product.kategori)
          ? product.kategori
          : 'Kemeja';
      formUkuran.value = formSizeOptions.contains(product.ukuran)
          ? product.ukuran
          : 'M';
      warnaC.text = product.warna;
      bahanC.text = product.bahan ?? '';
      hargaC.text = product.harga.toString();
      stokC.text = product.stok.toString();
      formStatus.value = product.status == 'nonaktif' ? 'nonaktif' : 'aktif';
      deskripsiC.text = product.deskripsi ?? '';
    } else {
      kodeC.clear();
      namaC.clear();
      formKategori.value = 'Kemeja';
      formUkuran.value = 'M';
      warnaC.clear();
      bahanC.clear();
      hargaC.clear();
      stokC.clear();
      formStatus.value = 'aktif';
      deskripsiC.clear();
    }
  }

  Future<void> pickImage() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (file != null) {
      try {
        pickedImageBytes.value = await file.readAsBytes();
        pickedImage.value = file;
      } catch (_) {
        Get.snackbar(
          'Gagal memilih gambar',
          'Gambar tidak dapat dibaca. Silakan pilih file lain.',
          backgroundColor: AppTheme.danger,
          colorText: Colors.white,
        );
      }
    }
  }

  Future<void> saveProduct([ProductModel? existing]) async {
    if (kodeC.text.isEmpty ||
        namaC.text.isEmpty ||
        warnaC.text.isEmpty ||
        hargaC.text.isEmpty ||
        stokC.text.isEmpty) {
      Get.snackbar(
        'Validasi',
        'Harap lengkapi semua kolom wajib (*).',
        backgroundColor: AppTheme.danger,
        colorText: Colors.white,
      );
      return;
    }

    try {
      isSaving.value = true;
      final fields = {
        if (existing != null) '_method': 'PUT',
        'kode_produk': kodeC.text.trim(),
        'nama_produk': namaC.text.trim(),
        'kategori': formKategori.value,
        'ukuran': formUkuran.value,
        'warna': warnaC.text.trim(),
        'bahan': bahanC.text.trim(),
        'harga': hargaC.text.trim(),
        'stok': stokC.text.trim(),
        'status': formStatus.value,
        'deskripsi': deskripsiC.text.trim(),
      };

      await _api.multipartPost(
        endpoint: existing == null ? '/products' : '/products/${existing.id}',
        fields: fields,
        file: pickedImage.value,
      );

      await fetchProducts();
      _refreshRelatedControllers();
      Get.back();
      Get.snackbar(
        'Berhasil',
        existing == null
            ? 'Produk pakaian berhasil ditambahkan'
            : 'Produk pakaian berhasil diperbarui',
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
      isSaving.value = false;
    }
  }

  Future<void> deleteProduct(int id) async {
    try {
      await _api.delete('/products/$id');
      await fetchProducts();
      _refreshRelatedControllers();
      Get.snackbar(
        'Dihapus',
        'Produk berhasil dihapus',
        backgroundColor: AppTheme.primary,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar('Gagal', e.toString().replaceFirst('Exception: ', ''));
    }
  }

  void _refreshRelatedControllers() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().fetchDashboard();
    }
    if (Get.isRegistered<StockController>()) {
      Get.find<StockController>().fetchStocks();
    }
  }

  @override
  void onClose() {
    kodeC.dispose();
    namaC.dispose();
    warnaC.dispose();
    bahanC.dispose();
    hargaC.dispose();
    stokC.dispose();
    deskripsiC.dispose();
    super.onClose();
  }
}
