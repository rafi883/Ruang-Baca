import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Pinjam {
  Pinjam(this.peminjam, this.batas);
  final String peminjam;
  final DateTime batas;
}

class Buku {
  Buku(this.judul, this.penulis, this.kategori, this.sinopsis, this.gambar,
      {this.stok = 1, List<Pinjam>? pinjaman})
      : pinjaman = pinjaman ?? [];
  String judul, penulis, kategori, sinopsis;
  String gambar; // nama aset, atau 'data:<base64>' untuk sampul unggahan
  int stok; // jumlah seluruh eksemplar
  final List<Pinjam> pinjaman;

  int get tersedia => stok - pinjaman.length;
  Pinjam? milik(String nama) {
    for (final x in pinjaman) {
      if (x.peminjam == nama) return x;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'j': judul, 'p': penulis, 'k': kategori, 's': sinopsis, 'g': gambar, 'n': stok,
        'l': [for (final x in pinjaman) {'m': x.peminjam, 'b': x.batas.toIso8601String()}],
      };
  factory Buku.fromJson(Map<String, dynamic> m) => Buku(
          m['j'], m['p'], m['k'], m['s'], m['g'], stok: m['n'] ?? 1, pinjaman: [
        for (final x in (m['l'] ?? []) as List) Pinjam(x['m'], DateTime.parse(x['b'])),
        // data versi lama: satu peminjam per buku
        if (m['l'] == null && m['b'] != null) Pinjam(m['m'] ?? '-', DateTime.parse(m['b'])),
      ]);
}

class Perpustakaan extends ChangeNotifier {
  List<Map<String, dynamic>> riwayat = [];

  List<Buku> buku = [
    Buku('Laskar Pelangi', 'Andrea Hirata', 'Novel', 'Kisah anak-anak Belitung yang berjuang untuk tetap bersekolah.', 'buku1'),
    Buku('Bumi Manusia', 'Pramoedya Ananta Toer', 'Novel', 'Perjalanan Minke di masa kolonial Hindia Belanda.', 'buku2'),
    Buku('Negeri 5 Menara', 'Ahmad Fuadi', 'Novel', 'Persahabatan dan cita-cita para santri.', 'buku3'),
    Buku('Filosofi Teras', 'Henry Manampiring', 'Pengembangan Diri', 'Pengantar filsafat Stoa untuk kehidupan sehari-hari.', 'buku4'),
    Buku('Atomic Habits', 'James Clear', 'Pengembangan Diri', 'Cara membangun kebiasaan baik lewat perubahan kecil.', 'buku5'),
    Buku('Clean Code', 'Robert C. Martin', 'Teknologi', 'Panduan menulis kode yang rapi dan mudah dirawat.', 'buku6'),
  ];

  Future<void> muat() async {
    final p = await SharedPreferences.getInstance();
    riwayat = (jsonDecode(p.getString('riwayat') ?? '[]') as List)
        .cast<Map<String, dynamic>>();
    final s = p.getString('buku');
    if (s != null) {
      buku = (jsonDecode(s) as List).map((e) => Buku.fromJson(e)).toList();
      notifyListeners();
    }
  }

  Future<void> _simpan() async {
    notifyListeners();
    final p = await SharedPreferences.getInstance();
    await p.setString('riwayat', jsonEncode(riwayat));
    await p.setString('buku', jsonEncode(buku.map((b) => b.toJson()).toList()));
  }

  void pinjam(Buku b) {
    if (admin || b.tersedia <= 0 || b.milik(pengguna) != null) return;
    b.pinjaman.add(Pinjam(pengguna, DateTime.now().add(const Duration(days: 7))));
    _simpan();
  }

  void kembalikan(Buku b, Pinjam x) {
    if (!admin || !b.pinjaman.remove(x)) return;
    riwayat.insert(0, {
      'judul': b.judul,
      'peminjam': x.peminjam,
      'pinjam': x.batas.subtract(const Duration(days: 7)).toIso8601String(),
      'kembali': DateTime.now().toIso8601String(),
      'terlambat': denda(x.batas) > 0,
      'denda': denda(x.batas),
    });
    _simpan();
  }

  void tambah(Buku b) { buku.add(b); _simpan(); }
  void ubah() { _simpan(); }
  void hapus(Buku b) { buku.remove(b); _simpan(); }
}

final perpus = Perpustakaan();

const dendaPerHari = 1000; // ubah nominal denda di sini

int denda(DateTime batas) {
  DateTime hari(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final telat = hari(DateTime.now()).difference(hari(batas)).inDays;
  return telat > 0 ? telat * dendaPerHari : 0;
}
String pengguna = '';
bool get admin => pengguna == 'admin';
String tanggal(DateTime d) => '${d.day}/${d.month}/${d.year}';