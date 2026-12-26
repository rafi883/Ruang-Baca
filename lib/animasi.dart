import 'package:flutter/material.dart';

/// Transisi antarhalaman: memudar sambil bergeser halus.
class TransisiHalus extends PageTransitionsBuilder {
  const TransisiHalus();
  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final gerak = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: gerak,
      child: SlideTransition(
          position: Tween(begin: const Offset(0.08, 0), end: Offset.zero).animate(gerak), child: child),
    );
  }
}

final transisiHalaman = PageTransitionsTheme(
    builders: {for (final p in TargetPlatform.values) p: const TransisiHalus()});

/// Membuat kartu muncul satu per satu sesuai urutannya.
class Muncul extends StatelessWidget {
  const Muncul({super.key, required this.urutan, required this.child});
  final int urutan;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final jeda = 60 * (urutan < 8 ? urutan : 8);
    final total = 350 + jeda;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: total),
      curve: Interval(jeda / total, 1, curve: Curves.easeOut),
      child: child,
      builder: (context, t, anak) => Opacity(
          opacity: t, child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: anak)),
    );
  }
}