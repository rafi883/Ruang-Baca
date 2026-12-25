import 'package:flutter/material.dart';
import 'data.dart';
import 'login.dart';
import 'riwayat.dart';

Widget sampul(Buku b, double lebar) => ClipRRect(
    borderRadius: BorderRadius.circular(6),
    child: Image.asset('assets/images/${b.gambar}.png', width: lebar, height: lebar * 1.5, fit: BoxFit.cover));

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
              ? b.batas != null && (admin || b.peminjam == pengguna)
              : (kategori == 'Semua' || b.kategori == kategori) &&
                  '${b.judul} ${b.penulis}'.toLowerCase().contains(cari.toLowerCase())).toList();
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
                          return ListTile(
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            leading: sampul(b, 36),
                            title: Text(b.judul),
                            subtitle: Text('${admin && b.batas != null ? 'Peminjam: ${b.peminjam ?? '-'}' : b.penulis}\n${b.batas == null ? 'Tersedia' : (admin || b.peminjam == pengguna) ? 'Batas kembali ${tanggal(b.batas!)}${denda(b.batas!) > 0 ? ', denda Rp${denda(b.batas!)}' : ''}' : 'Sedang dipinjam'}'),
                            isThreeLine: true,
                            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(b))),
                          );
                        }),
              ),
            ]),
            floatingActionButton: tab == 0 && admin
                ? FloatingActionButton.extended(
                    onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahBuku())),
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
  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: perpus,
        builder: (context, _) => Scaffold(
          appBar: AppBar(actions: [
            if (admin && b.batas == null)
              IconButton(
                tooltip: 'Hapus buku',
                icon: const Icon(Icons.delete),
                onPressed: () async {
                  final ya = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(title: Text('Hapus ${b.judul}?'), actions: [
                            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
                            TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
                          ]));
                  if (ya == true && context.mounted) {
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
            const SizedBox(height: 12),
            Text(b.sinopsis),
            if (b.batas != null && (admin || b.peminjam == pengguna) && denda(b.batas!) > 0)
              Text('Terlambat. Denda Rp${denda(b.batas!)}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            if (admin && b.batas != null)
              Text('Peminjam: ${b.peminjam ?? '-'}, batas ${tanggal(b.batas!)}'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: admin
                  ? (b.batas == null ? null : () => perpus.kembalikan(b))
                  : (b.batas == null ? () => perpus.pinjam(b) : null),
              child: Text(b.batas == null
                  ? (admin ? 'Tersedia' : 'Pinjam 7 hari')
                  : admin
                      ? (denda(b.batas!) > 0 ? 'Terima denda dan buku' : 'Terima pengembalian')
                      : b.peminjam == pengguna
                          ? 'Kembalikan lewat admin'
                          : 'Sedang dipinjam'),
            ),
          ]),
        ),
      );
}

class TambahBuku extends StatefulWidget {
  const TambahBuku({super.key});
  @override
  State<TambahBuku> createState() => _TambahBukuState();
}

class _TambahBukuState extends State<TambahBuku> {
  final form = GlobalKey<FormState>();
  final isian = List.generate(4, (_) => TextEditingController());
  @override
  void dispose() {
    for (final c in isian) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Tambah buku')),
        body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            for (final (i, label) in ['Judul', 'Penulis', 'Kategori', 'Sinopsis'].indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: isian[i],
                  decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
                  validator: (v) => (v ?? '').trim().isEmpty ? '$label wajib diisi' : null,
                ),
              ),
            FilledButton(
              onPressed: () {
                if (!form.currentState!.validate()) return;
                final t = isian.map((c) => c.text.trim()).toList();
                perpus.tambah(Buku(t[0], t[1], t[2], t[3], 'logo'));
                Navigator.pop(context);
              },
              child: const Text('Simpan buku'),
            ),
          ]),
        ),
      );
}
