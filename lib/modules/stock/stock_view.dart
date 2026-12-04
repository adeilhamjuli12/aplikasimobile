import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../data/models/product_model.dart';
import 'stock_controller.dart';

class StockView extends StatelessWidget {
  const StockView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(StockController());

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Manajemen Stok'),
          bottom: const TabBar(
            labelColor: AppTheme.accent,
            unselectedLabelColor: AppTheme.textSecondary,
            indicatorColor: AppTheme.accent,
            tabs: [
              Tab(text: 'Stok Pakaian'),
              Tab(text: 'Riwayat Mutasi'),
            ],
          ),
        ),
        body: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          return TabBarView(
            children: [
              RefreshIndicator(
                onRefresh: controller.fetchStocks,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: controller.products.length,
                  itemBuilder: (context, index) {
                    final item = controller.products[index];
                    final low = item.stok <= 5;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: low
                              ? const Color(0xFFFCA5A5)
                              : AppTheme.border,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.kodeProduk,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.accent,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.namaProduk,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${item.ukuran} • ${item.warna}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${item.stok} pcs',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: low
                                      ? AppTheme.danger
                                      : AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 32,
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    side: const BorderSide(
                                      color: AppTheme.accent,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  onPressed: () =>
                                      _showAdjustSheet(controller, item),
                                  icon: const Icon(
                                    Icons.swap_vert_rounded,
                                    size: 16,
                                    color: AppTheme.accent,
                                  ),
                                  label: const Text(
                                    'Atur Stok',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.accent,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              controller.localLogs.isEmpty
                  ? const Center(
                      child: Text(
                        'Belum ada riwayat mutasi stok.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: controller.localLogs.length,
                      itemBuilder: (context, index) {
                        final log = controller.localLogs[index];
                        final isIn = log['tipe'] == 'masuk';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppTheme.border),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: isIn
                                    ? const Color(0xFFD1FAE5)
                                    : const Color(0xFFFFE4E6),
                                child: Icon(
                                  isIn
                                      ? Icons.arrow_downward_rounded
                                      : Icons.arrow_upward_rounded,
                                  color: isIn
                                      ? AppTheme.success
                                      : AppTheme.danger,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      log['nama_produk'] ?? '-',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${log['keterangan']} • Oleh ${log['user_name']}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppTheme.textSecondary,
                                      ),
                                    ),
                                    Text(
                                      'Stok: ${log['stok_sebelum']} → ${log['stok_sesudah']} pcs',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${isIn ? '+' : '-'}${log['jumlah']}',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: isIn
                                      ? AppTheme.success
                                      : AppTheme.danger,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ],
          );
        }),
      ),
    );
  }

  void _showAdjustSheet(StockController controller, ProductModel product) {
    controller.selectedTipe.value = 'masuk';
    controller.jumlahC.clear();
    controller.keteranganC.clear();

    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Update Stok: ${product.namaProduk}',
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                'Sisa stok saat ini: ${product.stok} pcs',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppTheme.textSecondary,
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Stok Masuk (+)')),
                        selected: controller.selectedTipe.value == 'masuk',
                        onSelected: (_) =>
                            controller.selectedTipe.value = 'masuk',
                        selectedColor: const Color(0xFFD1FAE5),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Center(child: Text('Stok Keluar (-)')),
                        selected: controller.selectedTipe.value == 'keluar',
                        onSelected: (_) =>
                            controller.selectedTipe.value = 'keluar',
                        selectedColor: const Color(0xFFFFE4E6),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller.jumlahC,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Jumlah (Pcs)',
                  hintText: 'Contoh: 10',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller.keteranganC,
                decoration: const InputDecoration(
                  labelText: 'Keterangan',
                  hintText: 'Contoh: Restock supplier / Terjual offline',
                ),
              ),
              const SizedBox(height: 20),
              Obx(
                () => SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: controller.isSubmitting.value
                        ? null
                        : () => controller.submitAdjustment(product),
                    child: controller.isSubmitting.value
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text('Simpan Mutasi Stok'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
