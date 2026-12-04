import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../core/app_theme.dart';
import '../../data/models/product_model.dart';
import 'product_controller.dart';
import 'product_form_view.dart';

class ProductDetailView extends StatelessWidget {
  final ProductModel product;
  const ProductDetailView({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();
    final rupiah = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pakaian'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppTheme.warning),
            onPressed: () {
              controller.prepareForm(product);
              Get.off(() => ProductFormView(existingProduct: product));
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppTheme.danger),
            onPressed: () {
              Get.defaultDialog(
                title: 'Hapus Produk',
                middleText: 'Yakin ingin menghapus ${product.namaProduk}?',
                textConfirm: 'Hapus',
                textCancel: 'Batal',
                confirmTextColor: Colors.white,
                buttonColor: AppTheme.danger,
                onConfirm: () {
                  Get.back();
                  Get.back();
                  controller.deleteProduct(product.id);
                },
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: (product.fotoUrl != null && product.fotoUrl!.isNotEmpty)
                ? Image.network(
                    product.fotoUrl!,
                    height: 280,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => _fallbackBanner(),
                  )
                : _fallbackBanner(),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      product.kodeProduk,
                      style: const TextStyle(
                        color: AppTheme.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: product.status == 'aktif'
                            ? AppTheme.success
                            : Colors.grey,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.status.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  product.namaProduk,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  rupiah.format(product.harga),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.accent,
                  ),
                ),
                const Divider(height: 28),
                _specRow('Kategori', product.kategori),
                _specRow('Ukuran', product.ukuran),
                _specRow('Warna', product.warna),
                _specRow('Bahan Kain', product.bahan ?? '-'),
                _specRow('Stok Tersedia', '${product.stok} pcs'),
                const Divider(height: 28),
                const Text(
                  'Deskripsi & Size Chart',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                ),
                const SizedBox(height: 6),
                Text(
                  product.deskripsi ?? 'Tidak ada deskripsi tambahan.',
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackBanner() {
    return Container(
      height: 220,
      color: const Color(0xFFE2E8F0),
      child: const Icon(Icons.checkroom_rounded, size: 64, color: Colors.grey),
    );
  }

  Widget _specRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textSecondary)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
