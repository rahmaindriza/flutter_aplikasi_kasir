class Product {
  final int id;
  final String namaProduk;
  final int harga;
  final int stok;
  final int categoryId;       // ini wajib
  final String? categoryName; // optional, untuk tampilkan nama kategori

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
      categoryId: int.parse(json['category_id'].toString()),
      categoryName: json['nama_kategori']?.toString(),
    );
  }
}
