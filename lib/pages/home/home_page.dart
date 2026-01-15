import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Kasir'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [

            _menuCard(
              context,
              icon: Icons.category,
              label: 'Kategori',
              route: '/category',
            ),

            _menuCard(
              context,
              icon: Icons.inventory,
              label: 'Produk',
              route: '/product',
            ),

            _menuCard(
              context,
              icon: Icons.shopping_cart,
              label: 'Order',
              route: '/order',
            ),

            _menuCard(
              context,
              icon: Icons.logout,
              label: 'Logout',
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.clear();
                Navigator.pushReplacementNamed(context, '/login');
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuCard(
      BuildContext context, {
        required IconData icon,
        required String label,
        String? route,
        VoidCallback? onTap,
      }) {
    return InkWell(
      onTap: onTap ?? () => Navigator.pushNamed(context, route!),
      borderRadius: BorderRadius.circular(12),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40),
            const SizedBox(height: 8),
            Text(label, style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
