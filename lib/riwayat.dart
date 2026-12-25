import 'package:flutter/material.dart';
import 'data.dart';

class Riwayat extends StatelessWidget {
  const Riwayat({super.key});

  @override
  Widget build(BuildContext context) {
    String tgl(String s) => tanggal(DateTime.parse(s));
    final dipinjam = perpus.buku.where((b) => b.batas != null).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat peminjaman')),
      body: dipinjam.isEmpty && perpus.riwayat.isEmpty
          ? const Center(child: Text('Belum ada riwayat peminjaman'))
          : ListView(children: [
              for (final b in dipinjam)
                ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(b.judul),
                  subtitle: Text('Peminjam: ${b.peminjam ?? '-'}\n'
                      'Dipinjam ${tanggal(b.batas!.subtract(const Duration(days: 7)))}, belum kembali'
                      '${denda(b.batas!) > 0 ? ', denda Rp${denda(b.batas!)}' : ''}'),
                ),
              for (final r in perpus.riwayat)
                ListTile(
                  leading: const Icon(Icons.check_circle),
                  title: Text(r['judul']),
                  subtitle: Text('Peminjam: ${r['peminjam']}\n'
                      'Dipinjam ${tgl(r['pinjam'])}, kembali ${tgl(r['kembali'])}'
                      '${(r['denda'] ?? 0) > 0 ? ', denda Rp${r['denda']}' : ''}'),
                ),
            ]),
    );
  }
}
