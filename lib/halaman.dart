import 'dart:convert';
import 'package:flutter/material.dart';
import 'form_buku.dart';
import 'data.dart';
import 'riwayat.dart';
import 'qr.dart';
import 'profil.dart';
import 'animasi.dart';
import 'umpan.dart';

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
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(tab == 0 ? (admin ? 'Admin Ruang Baca' : 'Ruang Baca') : (admin ? 'Data peminjaman' : 'Pinjaman saya')),
                  ),
                ),
              ]),
              actions: [
                IconButton(
                  tooltip: 'Scan QR buku',
                  icon: const Icon(Icons.qr_code_scanner),
                  onPressed: () => pindai(context),
                ),
                if (admin)
                  IconButton(
                    tooltip: 'Riwayat peminjaman',
                    icon: const Icon(Icons.history),
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Riwayat())),
                  ),
                IconButton(
                  tooltip: 'Profil',
                  icon: const Icon(Icons.account_circle),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const Profil())),
                ),
              ],
            ),
            body: Column(children: [
              if (!admin) const Pengingat(),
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
                    ? Kosong(tab == 0 ? Icons.search_off : Icons.menu_book,
                        tab == 0 ? 'Buku tidak ditemukan' : admin ? 'Belum ada anggota yang meminjam' : 'Belum ada pinjaman. Pilih buku di Beranda.')
                    : GridView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 190, mainAxisExtent: 320, mainAxisSpacing: 8, crossAxisSpacing: 8),
                        itemCount: daftar.length,
                        itemBuilder: (context, i) =>
                            Muncul(key: ObjectKey(daftar[i]), urutan: i, child: KartuBuku(daftar[i])),
                      ),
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

class KartuBuku extends StatelessWidget {
  const KartuBuku(this.b, {super.key});
  final Buku b;

  @override
  Widget build(BuildContext context) {
    final x = b.milik(pengguna);
    final ada = b.tersedia > 0;
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(b))),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(children: [
            Hero(tag: b, child: sampul(b, 120)),
            const SizedBox(height: 6),
            Text(b.judul, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
            Text(b.penulis, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                  color: ada ? Colors.green.shade700 : Colors.red.shade700,
                  borderRadius: BorderRadius.circular(12)),
              child: Text(ada ? 'Tersedia ${b.tersedia}/${b.stok}' : 'Dipinjam',
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
            if (x != null)
              Flexible(
                  child: Text(infoPinjam(x),
                      maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11))),
          ]),
        ),
      ),
    );
  }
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
                  tooltip: 'Tampilkan QR',
                  icon: const Icon(Icons.qr_code),
                  onPressed: () => tampilkanQr(context, b),
                ),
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
            body: ListView(padding: const EdgeInsets.only(bottom: 24), children: [
              Container(
                color: Theme.of(context).colorScheme.primaryContainer,
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: Center(child: Hero(tag: b, child: sampul(b, 220))),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Text(b.judul, style: Theme.of(context).textTheme.headlineSmall),
                  Text(b.penulis, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, runSpacing: 8, children: [
                    Chip(avatar: const Icon(Icons.category, size: 18), label: Text(b.kategori)),
                    Chip(
                        avatar: const Icon(Icons.inventory_2, size: 18),
                        label: Text('Tersedia ${b.tersedia} dari ${b.stok}')),
                    if (b.antrean.isNotEmpty)
                      Chip(avatar: const Icon(Icons.people, size: 18), label: Text('${b.antrean.length} mengantre')),
                  ]),
                  if (admin && b.antrean.isNotEmpty) Text('Antrean: ${b.antrean.join(', ')}'),
                  const SizedBox(height: 16),
                  Text(b.sinopsis),
                  const SizedBox(height: 16),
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
                          if (context.mounted) notif(context, 'Pengembalian diterima');
                        }
                      },
                      child: const Text('Kembali'),
                    ),
                  )
                ]),
              ),
            ]),
            bottomNavigationBar: admin
                ? null
                : SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        if (x != null) Text(infoPinjam(x), textAlign: TextAlign.center),
                if (x != null)
                  const FilledButton(onPressed: null, child: Text('Kembalikan lewat admin'))
                else if (b.bisaPinjam(pengguna))
                  FilledButton(onPressed: () {
                    notif(context, perpus.pinjam(b) ?? 'Buku dipinjam, kembalikan dalam 7 hari');
                  }, child: const Text('Pinjam 7 hari'))
                else if (b.antrean.contains(pengguna)) ...[
                  Text('Anda antrean ke-${b.antrean.indexOf(pengguna) + 1}'),
                  OutlinedButton(onPressed: () {
                    perpus.batalAntre(b);
                    notif(context, 'Antrean dibatalkan');
                  }, child: const Text('Batal antre')),
                ] else
                  FilledButton(onPressed: () {
                    perpus.antre(b);
                    notif(context, 'Anda masuk antrean');
                  }, child: const Text('Masuk antrean')),
                      ]),
                    ),
                  ),
          );
        },
      );
}