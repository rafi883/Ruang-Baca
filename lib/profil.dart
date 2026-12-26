import 'package:flutter/material.dart';
import 'data.dart';
import 'login.dart';
import 'tema.dart';

class Profil extends StatelessWidget {
  const Profil({super.key});

  Widget angka(String label, int n) => ListTile(title: Text(label), trailing: Text('$n'));

  @override
  Widget build(BuildContext context) {
    final aktif = [
      for (final b in perpus.buku)
        for (final x in b.pinjaman)
          if (admin || x.peminjam == pengguna) x
    ];
    final selesai = perpus.riwayat.where((r) => admin || r['peminjam'] == pengguna).length;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(children: [
        const SizedBox(height: 24),
        const Center(child: CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40))),
        const SizedBox(height: 12),
        Center(child: Text(pengguna, style: Theme.of(context).textTheme.headlineSmall)),
        Center(child: Text(admin ? 'Administrator' : 'Anggota')),
        const Divider(height: 32),
        if (admin) angka('Judul buku', perpus.buku.length),
        angka('Sedang dipinjam', aktif.length),
        angka('Sudah dikembalikan', selesai),
        ValueListenableBuilder(
          valueListenable: tema,
          builder: (context, mode, _) => SwitchListTile(
              title: const Text('Mode gelap'), value: mode == ThemeMode.dark, onChanged: aturGelap),
        ),
        ListTile(leading: const Icon(Icons.logout), title: const Text('Keluar'), onTap: () => keluar(context)),
      ]),
    );
  }
}