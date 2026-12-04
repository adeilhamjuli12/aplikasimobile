import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../data/services/api_service.dart';

class DashboardController extends GetxController {
  final ApiService _api = Get.find<ApiService>();

  final isLoading = true.obs;
  final stats = <String, dynamic>{}.obs;
  final recentProducts = <ProductModel>[].obs;
  final lowStockProducts = <ProductModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  Future<void> fetchDashboard() async {
    try {
      isLoading.value = true;
      final res = await _api.get('/dashboard');
      stats.value = res['stats'] ?? {};
      recentProducts.value = (res['recent_products'] as List? ?? [])
          .map((e) => ProductModel.fromJson(e))
          .toList();
      lowStockProducts.value = (res['low_stock'] as List? ?? [])
          .map((e) => ProductModel.fromJson(e))
          .toList();
    } catch (e) {
      Get.snackbar('Error', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isLoading.value = false;
    }
  }
}
