import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';
import 'data.dart';
import 'halaman.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await perpus.muat();
  final p = await SharedPreferences.getInstance();
  pengguna = p.getString('sesi') ?? '';
  runApp(MyApp(sudahMasuk: pengguna.isNotEmpty));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.sudahMasuk = false});
  final bool sudahMasuk;
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Ruang Baca',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF14532D), useMaterial3: true),
        home: sudahMasuk ? const Beranda() : const Login(),
      );
}
