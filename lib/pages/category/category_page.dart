import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/category_model.dart';
import '../../services/category_service.dart';

class CategoryPage extends StatefulWidget {
  const CategoryPage({super.key});

  @override
  State<CategoryPage> createState() => _CategoryPageState();
}

class _CategoryPageState extends State<CategoryPage> {
  final CategoryService service = CategoryService();
  final TextEditingController nameCtrl = TextEditingController();
  late Future<List<Category>> futureCategory;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  // ================= LOAD DATA =================
  void loadCategories() {
    futureCategory = service.getCategories().catchError((e) async {
      // Jika token invalid / session habis
      if (e.toString().toLowerCase().contains('login')) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.clear();

        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      }
      throw e;
    });
  }

  // ================= ADD =================
  Future<void> addCategory() async {
    if (nameCtrl.text.isEmpty) return;

    try {
      await service.createCategory(nameCtrl.text);

      if (!mounted) return;
      Navigator.pop(context); // tutup dialog dulu

      nameCtrl.clear();
      setState(() {
        loadCategories();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori berhasil ditambahkan')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().contains('login')
                ? 'Sesi habis, silakan login ulang'
                : 'Gagal menambahkan kategori',
          ),
        ),
      );
    }
  }

  // ================= EDIT =================
  Future<void> editCategory(Category category) async {
    nameCtrl.text = category.namaKategori;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Kategori'),
        content: TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(labelText: 'Nama Kategori'),
        ),
        actions: [
          TextButton(
            onPressed: () {
              nameCtrl.clear();
              Navigator.pop(context);
            },
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;

              try {
                await service.updateCategory(category.id, nameCtrl.text);

                if (!mounted) return;
                Navigator.pop(context);

                nameCtrl.clear();
                setState(() {
                  loadCategories();
                });

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kategori berhasil diupdate')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      e.toString().contains('login')
                          ? 'Sesi habis, silakan login ulang'
                          : 'Gagal update kategori',
                    ),
                  ),
                );
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ================= DELETE =================
  Future<void> deleteCategory(int id, String namaKategori) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Kategori'),
        content: Text('Apakah yakin ingin menghapus "$namaKategori"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await service.deleteCategory(id);

      setState(() {
        loadCategories();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kategori berhasil dihapus')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().contains('login')
                ? 'Sesi habis, silakan login ulang'
                : 'Gagal menghapus kategori',
          ),
        ),
      );
    }
  }

  // ================= DISPOSE =================
  @override
  void dispose() {
    nameCtrl.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kategori')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          nameCtrl.clear();
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Tambah Kategori'),
              content: TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Nama Kategori'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: addCategory,
                  child: const Text('Simpan'),
                ),
              ],
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: FutureBuilder<List<Category>>(
        future: futureCategory,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text(
                snapshot.error.toString().contains('login')
                    ? 'Sesi habis, silakan login ulang'
                    : 'Gagal memuat kategori',
              ),
            );
          }

          final data = snapshot.data ?? [];
          if (data.isEmpty) {
            return const Center(child: Text('Belum ada kategori'));
          }

          return ListView.builder(
            itemCount: data.length,
            itemBuilder: (context, i) {
              final c = data[i];
              return ListTile(
                title: Text(c.namaKategori),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.blue),
                      onPressed: () => editCategory(c),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => deleteCategory(c.id, c.namaKategori),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
