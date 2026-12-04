import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../../data/models/product_model.dart';
import 'product_controller.dart';

class ProductFormView extends StatelessWidget {
  final ProductModel? existingProduct;
  const ProductFormView({super.key, this.existingProduct});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();
    final isEdit = existingProduct != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Pakaian' : 'Tambah Pakaian')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GestureDetector(
            onTap: controller.pickImage,
            child: Obx(() {
              final imageBytes = controller.pickedImageBytes.value;
              final netUrl = existingProduct?.fotoUrl;

              return Container(
                height: 190,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.border, width: 1.5),
                ),
                child: imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.memory(imageBytes, fit: BoxFit.cover),
                      )
                    : (netUrl != null && netUrl.isNotEmpty)
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: Image.network(
                          netUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _uploadHint(),
                        ),
                      )
                    : _uploadHint(),
              );
            }),
          ),
          const SizedBox(height: 20),
          _label('Kode Produk (SKU) *'),
          TextField(
            controller: controller.kodeC,
            decoration: const InputDecoration(hintText: 'SBR-KMJ-001'),
          ),
          const SizedBox(height: 14),
          _label('Nama Pakaian *'),
          TextField(
            controller: controller.namaC,
            decoration: const InputDecoration(
              hintText: 'Kemeja Flanel Premium',
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Kategori *'),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        initialValue: controller.formKategori.value,
                        items: controller.formCategoryOptions
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) => controller.formKategori.value = v!,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Ukuran *'),
                    Obx(
                      () => DropdownButtonFormField<String>(
                        initialValue: controller.formUkuran.value,
                        items: controller.formSizeOptions
                            .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)),
                            )
                            .toList(),
                        onChanged: (v) => controller.formUkuran.value = v!,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Warna *'),
                    TextField(
                      controller: controller.warnaC,
                      decoration: const InputDecoration(hintText: 'Hitam'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Bahan Kain'),
                    TextField(
                      controller: controller.bahanC,
                      decoration: const InputDecoration(hintText: 'Cotton 30s'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Harga Jual (Rp) *'),
                    TextField(
                      controller: controller.hargaC,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '150000'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _label('Stok (Pcs) *'),
                    TextField(
                      controller: controller.stokC,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '20'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _label('Status Katalog'),
          Obx(
            () => DropdownButtonFormField<String>(
              initialValue: controller.formStatus.value,
              items: const [
                DropdownMenuItem(value: 'aktif', child: Text('Aktif (Dijual)')),
                DropdownMenuItem(
                  value: 'nonaktif',
                  child: Text('Nonaktif (Arsip)'),
                ),
              ],
              onChanged: (v) => controller.formStatus.value = v!,
            ),
          ),
          const SizedBox(height: 14),
          _label('Deskripsi & Size Chart'),
          TextField(
            controller: controller.deskripsiC,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Detail ukuran LD, panjang, cara perawatan...',
            ),
          ),
          const SizedBox(height: 24),
          Obx(
            () => SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: controller.isSaving.value
                    ? null
                    : () => controller.saveProduct(existingProduct),
                child: controller.isSaving.value
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEdit ? 'Simpan Perubahan' : 'Simpan Produk'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadHint() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.add_a_photo_outlined, size: 36, color: AppTheme.accent),
        SizedBox(height: 8),
        Text(
          'Ketuk untuk Upload Foto Pakaian',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        Text(
          'JPG, PNG, WEBP (Maks 4MB)',
          style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      text,
      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
    ),
  );
}
