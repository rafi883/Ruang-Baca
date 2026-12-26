import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final tema = ValueNotifier(ThemeMode.light);

Future<void> muatTema() async {
  final p = await SharedPreferences.getInstance();
  tema.value = p.getBool('gelap') == true ? ThemeMode.dark : ThemeMode.light;
}

Future<void> aturGelap(bool gelap) async {
  tema.value = gelap ? ThemeMode.dark : ThemeMode.light;
  final p = await SharedPreferences.getInstance();
  await p.setBool('gelap', gelap);
}