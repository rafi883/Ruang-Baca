import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'data.dart';
import 'halaman.dart';

const _awalan = 'ruangbaca:';

void tampilkanQr(BuildContext context, Buku b) => showDialog(
    context: context,
    builder: (c) => AlertDialog(
          title: Text(b.judul),
          content: SizedBox(
              width: 220,
              height: 220,
              child: QrImageView(data: '$_awalan${b.id}', backgroundColor: Colors.white)),
          actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Tutup'))],
        ));

Future<void> pindai(BuildContext context) async {
  final kode = await Navigator.push<String>(context, MaterialPageRoute(builder: (_) => const Pemindai()));
  if (kode == null || !context.mounted) return;
  for (final b in perpus.buku) {
    if (kode == '$_awalan${b.id}') {
      Navigator.push(context, MaterialPageRoute(builder: (_) => Detail(b)));
      return;
    }
  }
  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('QR tidak dikenali')));
}

class Pemindai extends StatefulWidget {
  const Pemindai({super.key});
  @override
  State<Pemindai> createState() => _PemindaiState();
}

class _PemindaiState extends State<Pemindai> {
  bool selesai = false; // cegah halaman tertutup dua kali

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Scan QR buku')),
        body: MobileScanner(onDetect: (hasil) {
          final kode = hasil.barcodes.isEmpty ? null : hasil.barcodes.first.rawValue;
          if (selesai || kode == null) return;
          selesai = true;
          Navigator.pop(context, kode);
        }),
      );
}

/// Pengingat H-1, keterlambatan, dan giliran antrean.
class Pengingat extends StatelessWidget {
  const Pengingat({super.key});

  @override
  Widget build(BuildContext context) {
    DateTime hari(DateTime d) => DateTime.utc(d.year, d.month, d.day);
    final pesan = <String>[];
    for (final b in perpus.buku) {
      final x = b.milik(pengguna);
      if (x != null) {
        final sisa = hari(x.batas).difference(hari(DateTime.now())).inDays;
        if (sisa < 0) pesan.add('${b.judul} terlambat, denda Rp${denda(x.batas)}');
        if (sisa == 0) pesan.add('${b.judul} harus kembali hari ini');
        if (sisa == 1) pesan.add('${b.judul} harus kembali besok');
      } else if (b.antrean.contains(pengguna) && b.bisaPinjam(pengguna)) {
        pesan.add('Giliran Anda: ${b.judul} sudah bisa dipinjam');
      }
    }
    if (pesan.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: ListTile(leading: const Icon(Icons.notifications_active), title: Text(pesan.join('\n'))),
    );
  }
}