import 'package:flutter/material.dart';
import 'package:flutter_aplikasi_kasir/pages/product/add_product_page.dart';
import 'pages/user/splash_page.dart';
import 'pages/user/login_page.dart';
import 'pages/user/register_page.dart';
import 'pages/home/home_page.dart';
import 'pages/category/category_page.dart';
import 'pages/product/product_page.dart';


void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashPage(),
        '/login': (context) => const LoginPage(),
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),

        // 🔥 TAMBAHAN INI
        '/category': (context) => const CategoryPage(),
        '/product': (context) => const ProductPage(),
        '/product/add': (context) => const AddProductPage(),

        // '/order': (context) => const OrderPage(),
      },
    );
  }
}
