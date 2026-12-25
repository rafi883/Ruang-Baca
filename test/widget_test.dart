import 'package:flutter_test/flutter_test.dart';
import 'package:perpustakaan/main.dart';

void main() {
  testWidgets('halaman masuk tampil', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.text('Masuk ke Ruang Baca'), findsOneWidget);
  });
}
