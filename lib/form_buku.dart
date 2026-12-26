import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'data.dart';
import 'halaman.dart';
import 'umpan.dart';

class FormBuku extends StatefulWidget {
  const FormBuku({super.key, this.buku});
  final Buku? buku; // null = tambah buku baru
  @override
  State<FormBuku> createState() => _FormBukuState();
}

class _FormBukuState extends State<FormBuku> {
  final form = GlobalKey<FormState>();
  late final isian = [
    widget.buku?.judul ?? '',
    widget.buku?.penulis ?? '',
    widget.buku?.kategori ?? '',
    widget.buku?.sinopsis ?? '',
    '${widget.buku?.stok ?? 1}',
  ].map((t) => TextEditingController(text: t)).toList();
  late String gambar = widget.buku?.gambar ?? 'logo';

  @override
  void dispose() {
    for (final c in isian) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> pilih() async {
    // diperkecil agar muat di penyimpanan perangkat
    final f = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 400, maxHeight: 600, imageQuality: 75);
    if (f == null) return;
    final isi = await f.readAsBytes();
    if (mounted) setState(() => gambar = 'data:${base64Encode(isi)}');
  }

  String? cek(int i, String label, String v) {
    if (v.trim().isEmpty) return '$label wajib diisi';
    if (i != 4) return null;
    final n = int.tryParse(v.trim());
    final minimal = widget.buku?.pinjaman.length ?? 0;
    if (n == null || n < 1) return 'Isi angka minimal 1';
    if (n < minimal) return 'Sedang dipinjam $minimal eksemplar';
    return null;
  }

  void simpan() {
    if (!form.currentState!.validate()) return;
    final t = isian.map((c) => c.text.trim()).toList();
    final b = widget.buku;
    if (b == null) {
      perpus.tambah(Buku(t[0], t[1], t[2], t[3], gambar,
          stok: int.parse(t[4]), id: '${DateTime.now().microsecondsSinceEpoch}'));
    } else {
      b
        ..judul = t[0]
        ..penulis = t[1]
        ..kategori = t[2]
        ..sinopsis = t[3]
        ..stok = int.parse(t[4])
        ..gambar = gambar;
      perpus.ubah();
    }
    notif(context, 'Buku disimpan');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(widget.buku == null ? 'Tambah buku' : 'Edit buku')),
        body: Form(
          key: form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              gambarSampul(gambar, 120),
              TextButton.icon(onPressed: pilih, icon: const Icon(Icons.image), label: const Text('Pilih sampul')),
              for (final (i, label) in ['Judul', 'Penulis', 'Kategori', 'Sinopsis', 'Stok'].indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: isian[i],
                    keyboardType: i == 4 ? TextInputType.number : null,
                    decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
                    validator: (v) => cek(i, label, v ?? ''),
                  ),
                ),
              FilledButton(onPressed: simpan, child: const Text('Simpan buku')),
            ]),
          ),
        ),
      );
}