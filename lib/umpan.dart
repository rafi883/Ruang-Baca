import 'package:flutter/material.dart';

void notif(BuildContext context, String pesan) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(SnackBar(content: Text(pesan), behavior: SnackBarBehavior.floating));

/// Tampilan saat daftar kosong.
class Kosong extends StatelessWidget {
  const Kosong(this.ikon, this.pesan, {super.key});
  final IconData ikon;
  final String pesan;

  @override
  Widget build(BuildContext context) => Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(children: [
            Icon(ikon, size: 72, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
          ]),
        ),
      );
}