import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data.dart';
import 'halaman.dart';

String _acak(String s) => sha256.convert(utf8.encode(s)).toString();

Future<void> keluar(BuildContext context) async {
  final p = await SharedPreferences.getInstance();
  await p.remove('sesi');
  if (!context.mounted) return;
  Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const Login()), (_) => false);
}

class Login extends StatefulWidget {
  const Login({super.key});
  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final form = GlobalKey<FormState>();
  final nama = TextEditingController();
  final sandi = TextEditingController();
  bool daftar = false, tersembunyi = true;

  @override
  void dispose() {
    nama.dispose();
    sandi.dispose();
    super.dispose();
  }

  Future<void> kirim() async {
    if (!form.currentState!.validate()) return;
    final p = await SharedPreferences.getInstance();
    final user = nama.text.trim().toLowerCase();
    // Akun admin bawaan: admin / admin123
    final tersimpan = user == 'admin' ? _acak('admin123') : p.getString('akun_$user');
    final hash = _acak(sandi.text);
    if (!mounted) return;
    String? galat;
    if (daftar && tersimpan != null) galat = 'Nama pengguna sudah dipakai';
    if (!daftar && tersimpan != hash) galat = 'Nama pengguna atau kata sandi salah';
    if (galat != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(galat)));
      return;
    }
    if (daftar) await p.setString('akun_$user', hash);
    await p.setString('sesi', user);
    pengguna = user;
    if (!mounted) return;
    Navigator.pushReplacement(
        context, MaterialPageRoute(builder: (_) => const Beranda()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
              gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFF14532D), Color(0xFF4D9A6A)])),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Image.asset('assets/images/logo.png', width: 130),
                    ),
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: form,
                          child: Column(children: [
                  Text(daftar ? 'Daftar akun' : 'Masuk ke Ruang Baca',
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: nama,
                    decoration: const InputDecoration(
                        labelText: 'Nama pengguna', border: OutlineInputBorder()),
                    validator: (v) => (v ?? '').trim().length < 3 ? 'Minimal 3 karakter' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: sandi,
                    obscureText: tersembunyi,
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(tersembunyi ? Icons.visibility : Icons.visibility_off),
                        onPressed: () => setState(() => tersembunyi = !tersembunyi),
                      ),
                    ),
                    validator: (v) => (v ?? '').length < 6 ? 'Minimal 6 karakter' : null,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(onPressed: kirim, child: Text(daftar ? 'Daftar' : 'Masuk')),
                  ),
                  TextButton(
                    onPressed: () => setState(() => daftar = !daftar),
                    child: Text(daftar ? 'Sudah punya akun? Masuk' : 'Belum punya akun? Daftar'),
                  ),
                          ]),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      );
}