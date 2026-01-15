import 'package:flutter/material.dart';
import '../../models/product_model.dart';
import '../../models/category_model.dart' hide Product;
import '../../services/product_service.dart';
import '../../services/category_service.dart';

class EditProductPage extends StatefulWidget {
  final Product product;
  const EditProductPage({super.key, required this.product});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController namaCtrl;
  late TextEditingController hargaCtrl;
  late TextEditingController stokCtrl;

  bool loading = false;

  List<Category> categories = [];
  int? selectedCategory; // 🔹 bisa null dulu

  @override
  void initState() {
    super.initState();
    namaCtrl = TextEditingController(text: widget.product.namaProduk);
    hargaCtrl = TextEditingController(text: widget.product.harga.toString());
    stokCtrl = TextEditingController(text: widget.product.stok.toString());

    loadCategories();
  }

  void loadCategories() async {
    final data = await CategoryService().getCategories();

    setState(() {
      categories = data;

      // ✅ Set category lama jika masih ada di list
      if (widget.product.categoryId != null &&
          data.any((c) => c.id == widget.product.categoryId)) {
        selectedCategory = widget.product.categoryId;
      } else {
        selectedCategory = null; // tidak ada category lama
      }
    });
  }

  void submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedCategory == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih kategori dulu')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final success = await ProductService().updateProduct(widget.product.id, {
        'nama_produk': namaCtrl.text,
        'harga': int.parse(hargaCtrl.text),
        'stok': int.parse(stokCtrl.text),
        'category_id': selectedCategory, // wajib dikirim
      });

      setState(() => loading = false);

      if (!mounted) return;

      if (success) {
        Navigator.pop(context, true); // reload ProductPage
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal mengupdate produk')),
        );
      }
    } catch (e) {
      setState(() => loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Terjadi error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Produk')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<int>(
                value: selectedCategory,
                hint: const Text('Pilih Kategori'),
                items: categories.map((c) {
                  return DropdownMenuItem<int>(
                    value: c.id,
                    child: Text(c.namaKategori),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => selectedCategory = val);
                },
                validator: (v) => v == null ? 'Pilih kategori dulu' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Produk'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: hargaCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Harga'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: stokCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Stok'),
                validator: (v) => v!.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: loading ? null : submit,
                child: loading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Update'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
