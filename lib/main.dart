import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login.dart';
import 'data.dart';
import 'halaman.dart';
import 'tema.dart';
import 'animasi.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await perpus.muat();
  await muatTema();
  final p = await SharedPreferences.getInstance();
  pengguna = p.getString('sesi') ?? '';
  runApp(MyApp(sudahMasuk: pengguna.isNotEmpty));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, this.sudahMasuk = false});
  final bool sudahMasuk;
  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
        valueListenable: tema,
        builder: (context, mode, _) => MaterialApp(
          title: 'Ruang Baca',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
              colorSchemeSeed: const Color(0xFF14532D),
              useMaterial3: true,
              textTheme: GoogleFonts.poppinsTextTheme(),
              pageTransitionsTheme: transisiHalaman),
          darkTheme: ThemeData(
              colorSchemeSeed: const Color(0xFF14532D), brightness: Brightness.dark,
              textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme),
              useMaterial3: true,
              pageTransitionsTheme: transisiHalaman),
          themeMode: mode,
          home: sudahMasuk ? const Beranda() : const Login(),
        ),
      );
}