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
      {this.stok = 1, List<Pinjam>? pinjaman, String? id, List<String>? antrean})
      : pinjaman = pinjaman ?? [],
        antrean = antrean ?? [],
        id = id ?? judul;
  final String id; // dipakai pada kode QR
  final List<String> antrean;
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

  // eksemplar yang tersedia diutamakan untuk antrean terdepan
  bool bisaPinjam(String nama) {
    if (milik(nama) != null) return false;
    final posisi = antrean.indexOf(nama);
    return posisi < 0 ? tersedia > antrean.length : posisi < tersedia;
  }

  Map<String, dynamic> toJson() => {
        'i': id, 'a': antrean,
        'j': judul, 'p': penulis, 'k': kategori, 's': sinopsis, 'g': gambar, 'n': stok,
        'l': [for (final x in pinjaman) {'m': x.peminjam, 'b': x.batas.toIso8601String()}],
      };
  factory Buku.fromJson(Map<String, dynamic> m) => Buku(
          m['j'], m['p'], m['k'], m['s'], m['g'], stok: m['n'] ?? 1, id: m['i'], antrean: List<String>.from(m['a'] ?? []), pinjaman: [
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

  static const maksPinjam = 3;

  /// Mengembalikan alasan jika ditolak, atau null jika berhasil.
  String? pinjam(Buku b) {
    if (admin || !b.bisaPinjam(pengguna)) return 'Buku tidak bisa dipinjam';
    final milikSaya = [for (final k in buku) if (k.milik(pengguna) != null) k.milik(pengguna)!];
    if (milikSaya.any((x) => denda(x.batas) > 0)) {
      return 'Kembalikan dulu buku yang terlambat';
    }
    if (milikSaya.length >= maksPinjam) return 'Maksimal $maksPinjam buku sekaligus';
    b.antrean.remove(pengguna);
    b.pinjaman.add(Pinjam(pengguna, DateTime.now().add(const Duration(days: 7))));
    _simpan();
    return null;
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

  void antre(Buku b) {
    if (admin || b.milik(pengguna) != null || b.antrean.contains(pengguna)) return;
    b.antrean.add(pengguna);
    _simpan();
  }

  void batalAntre(Buku b) { if (b.antrean.remove(pengguna)) _simpan(); }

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