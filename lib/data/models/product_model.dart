import '../../core/api_config.dart';

class ProductModel {
  final int id;
  final String kodeProduk;
  final String namaProduk;
  final String kategori;
  final String ukuran;
  final String warna;
  final String? bahan;
  final double harga;
  final int stok;
  final String status;
  final String? deskripsi;
  final String? foto;
  final String? fotoUrl;

  ProductModel({
    required this.id,
    required this.kodeProduk,
    required this.namaProduk,
    required this.kategori,
    required this.ukuran,
    required this.warna,
    this.bahan,
    required this.harga,
    required this.stok,
    required this.status,
    this.deskripsi,
    this.foto,
    this.fotoUrl,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final rawFoto =
        (json['foto'] ?? json['gambar'] ?? json['image'])?.toString();
    final rawFotoUrl =
        (json['foto_url'] ?? json['gambar_url'] ?? json['image_url'])
            ?.toString();

    return ProductModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      kodeProduk: json['kode_produk']?.toString() ?? '',
      namaProduk: json['nama_produk']?.toString() ?? '',
      kategori: json['kategori']?.toString() ?? '',
      ukuran: json['ukuran']?.toString() ?? '',
      warna: json['warna']?.toString() ?? '',
      bahan: json['bahan']?.toString(),
      harga: double.tryParse(json['harga'].toString()) ?? 0,
      stok: int.tryParse(json['stok'].toString()) ?? 0,
      status: json['status']?.toString() ?? 'aktif',
      deskripsi: json['deskripsi']?.toString(),
      foto: rawFoto,
      fotoUrl: ApiConfig.resolveImageUrl(rawFotoUrl, rawFoto),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'kode_produk': kodeProduk,
        'nama_produk': namaProduk,
        'kategori': kategori,
        'ukuran': ukuran,
        'warna': warna,
        'bahan': bahan,
        'harga': harga,
        'stok': stok,
        'status': status,
        'deskripsi': deskripsi,
        'foto': foto,
        'foto_url': fotoUrl,
      };
}