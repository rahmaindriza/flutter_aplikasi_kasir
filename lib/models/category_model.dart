class Category {
  final int id;
  final String namaKategori;

  Category({
    required this.id,
    required this.namaKategori,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.parse(json['id'].toString()),
      namaKategori: json['nama_kategori'].toString(),
    );
  }
}

class Product {
  final int id;
  final String namaProduk;
  final int harga;
  final int stok;
  final int categoryId; // tambah ini
  final String? categoryName; // optional, bisa null

  Product({
    required this.id,
    required this.namaProduk,
    required this.harga,
    required this.stok,
    required this.categoryId,
    this.categoryName,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: int.parse(json['id'].toString()),
      namaProduk: json['nama_produk'].toString(),
      harga: int.parse(json['harga'].toString()),
      stok: int.parse(json['stok'].toString()),
      categoryId: int.parse(json['category_id'].toString()), // parse category_id
      categoryName: json['nama_kategori']?.toString(), // optional
    );
  }
}
