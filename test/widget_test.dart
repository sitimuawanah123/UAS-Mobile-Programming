import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
// import 'package:materialkita/main.dart';
import 'package:materialkita/providers/stock_provider.dart';
import 'package:materialkita/providers/auth_provider.dart'; // 1. WAJIB IMPORT INI

void main() {
  testWidgets('Cek tampilan dashboard sistem stok', (WidgetTester tester) async {
    // 2. Buat instance provider secara manual
    final authProvider = AuthProvider();
    final stockProvider = StockProvider();

    // 3. Simulasikan status sudah login (Authenticated)
    // Jika tidak, test akan tertahan di halaman Login dan gagal menemukan teks Dashboard
    await authProvider.login('admin', 'admin123'); 

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          // 4. Masukkan kedua provider ke dalam test
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider),
          ChangeNotifierProvider<StockProvider>.value(value: stockProvider),
        ],
        child: const MaterialApp(),
      ),
    );

    // 5. Gunakan pumpAndSettle untuk menunggu animasi transisi halaman selesai
    await tester.pumpAndSettle(); 

    // 6. Verifikasi teks harus sama persis (Case Sensitive) dengan UI terbaru Anda
    // Di dashboard_screen.dart judulnya adalah "TB BERKAH JAYA"
    expect(find.text('TB BERKAH JAYA'), findsOneWidget);

    // Di dashboard_screen.dart teksnya adalah "Estimasi Nilai Stok"
    expect(find.text('Estimasi Nilai Stok'), findsOneWidget);

    // Verifikasi tombol transaksi
    expect(find.text('Barang Masuk'), findsOneWidget);
    expect(find.text('Barang Keluar'), findsOneWidget);
  });
}