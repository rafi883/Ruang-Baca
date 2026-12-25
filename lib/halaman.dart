import 'dart:convert';
import 'package:flutter/material.dart';
import 'form_buku.dart';
import 'data.dart';
import 'login.dart';
import 'riwayat.dart';

Widget sampul(Buku b, double lebar) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: gambarSampul(b.gambar, lebar));

Widget gambarSampul(String g, double lebar) => g.startsWith('data:')
    ? Image.memory(base64Decode(g.substring(5)), width: lebar, height: lebar * 1.5, fit: BoxFit.cover, gaplessPlayback: true)
    : Image.asset('assets/images/$g.png', width: lebar, height: lebar * 1.5, fit: BoxFit.cover);

String infoPinjam(Pinjam x) =>
    'Batas kembali ${tanggal(x.batas)}${denda(x.batas) > 0 ? ', denda Rp${denda(x.batas)}' : ''}';

class Beranda extends StatefulWidget {
  const Beranda({super.key});
  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  int tab = 0;
  String cari = '', kategori = 'Semua';

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: perpus,
        builder: (context, _) {
          final daftar = perpus.buku.where((b) => tab == 1
              ? (admin ? b.pinjaman.isNotEmpty : b.milik(pengguna) != null)
              : (kategori == 'Semua' || b.kategori == kategori) &&
                  '${b.judul} ${b.penulis}'.toLowerCase().contains(cari.toLowerCase())).toList();
          if (!perpus.buku.any((b) => b.kategori == kategori)) kategori = 'Semua';
          return Scaffold(
            appBar: AppBar(
              title: Row(children: [
                Image.asset('assets/images/logo.png', width: 32),
                const SizedBox(width: 12),
                Text(tab == 0 ? (admin ? 'Admin Ruang Baca' : 'Ruang Baca') : (admin ? 'Data peminjaman' : 'Pinjaman saya')),
              ]),
              actions: [
                if (admin)
                  IconButton(
                    tooltip: 'Riwayat peminjaman',
                    icon: const Icon(Icons.history),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Riwayat())),
                  ),
                IconButton(tooltip: 'Keluar', icon: const Icon(Icons.logout), onPressed: () => keluar(context)),
              ],
            ),
            body: Column(children: [
              if (tab == 0) ...[
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: TextField(
                    onChanged: (v) => setState(() => cari = v),
                    controller: null,
                    decoration: const InputDecoration(
                        hintText: 'Cari judul atau penulis',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder()),
                  ),
                ),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(children: [
                    for (final k in {'Semua', ...perpus.buku.map((b) => b.kategori)})
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                            label: Text(k),
                            selected: kategori == k,
                            onSelected: (_) => setState(() => kategori = k)),
                      ),
                  ]),
                ),
              ],
              Expanded(
                child: daftar.isEmpty
                    ? Center(child: Text(tab == 0 ? 'Buku tidak ditemukan' : admin ? 'Belum ada anggota yang meminjam' : 'Belum ada pinjaman. Pilih buku di Beranda.'))
                    : ListView.builder(
                        itemCount: daftar.length,
                        itemBuilder: (context, i) {
                          final b = daftar[i];
                          final x = b.milik(pengguna);
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            leading: sampul(b, 36),
                            title: Text(b.judul),
                            subtitle: Text('${b.penulis}\n${x != null ? infoPinjam(x) : admin && tab == 1 ? 'Dipinjam ${b.pinjaman.length} dari ${b.stok}' : b.tersedia > 0 ? 'Tersedia ${b.tersedia} dari ${b.stok}' : 'Stok habis'}'),
                            isThreeLine: true,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(b))),
                          );
                        }),
              ),
            ]),
            floatingActionButton: tab == 0 && admin
                ? FloatingActionButton.extended(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FormBuku())),
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah buku'))
                : null,
            bottomNavigationBar: NavigationBar(
              selectedIndex: tab,
              onDestinationSelected: (i) => setState(() {
                tab = i;
                cari = '';
              }),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
                NavigationDestination(icon: Icon(Icons.bookmark), label: 'Pinjaman'),
              ],
            ),
          );
        },
      );
}

class Detail extends StatelessWidget {
  const Detail(this.b, {super.key});
  final Buku b;

  Future<bool> tanya(BuildContext context, String judul, String aksi) async =>
      await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(title: Text(judul), actions: [
                TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                TextButton(onPressed: () => Navigator.pop(c, true), child: Text(aksi)),
              ])) ??
      false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: perpus,
        builder: (context, _) {
          final x = b.milik(pengguna);
          return Scaffold(
            appBar: AppBar(actions: [
              if (admin)
                IconButton(
                  tooltip: 'Edit buku',
                  icon: const Icon(Icons.edit),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FormBuku(buku: b))),
                ),
              if (admin && b.pinjaman.isEmpty)
                IconButton(
                  tooltip: 'Hapus buku',
                  icon: const Icon(Icons.delete),
                  onPressed: () async {
                    if (await tanya(context, 'Hapus ${b.judul}?', 'Hapus') && context.mounted) {
                      Navigator.pop(context);
                      perpus.hapus(b);
                    }
                  },
                ),
            ]),
            body: ListView(padding: const EdgeInsets.all(24), children: [
              Center(child: sampul(b, 180)),
              const SizedBox(height: 20),
              Text(b.judul, style: Theme.of(context).textTheme.headlineSmall),
              Text('${b.penulis}, ${b.kategori}'),
              Text('Tersedia ${b.tersedia} dari ${b.stok} eksemplar'),
              const SizedBox(height: 12),
              Text(b.sinopsis),
              const SizedBox(height: 24),
              if (admin)
                for (final p in b.pinjaman)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(p.peminjam),
                    subtitle: Text(infoPinjam(p)),
                    trailing: FilledButton(
                      onPressed: () async {
                        final aksi = denda(p.batas) > 0 ? 'Terima denda dan buku' : 'Terima';
                        if (await tanya(context, 'Terima pengembalian dari ${p.peminjam}?', aksi)) {
                          perpus.kembalikan(b, p);
                        }
                      },
                      child: const Text('Kembali'),
                    ),
                  )
              else ...[
                if (x != null) Text(infoPinjam(x)),
                FilledButton(
                  onPressed: x == null && b.tersedia > 0 ? () => perpus.pinjam(b) : null,
                  child: Text(x != null
                      ? 'Kembalikan lewat admin'
                      : b.tersedia > 0 ? 'Pinjam 7 hari' : 'Stok habis'),
                ),
              ],
            ]),
          );
        },
      );
}