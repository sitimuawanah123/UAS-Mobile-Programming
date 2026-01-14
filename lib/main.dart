import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/stock_provider.dart';
import 'providers/auth_provider.dart';

import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/main_nav.dart';
import 'screens/stock_transaction_screen.dart';
import 'screens/item_form_screen.dart'; // ✅ tambahkan

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MaterialKitaApp());
}

class MaterialKitaApp extends StatelessWidget {
  const MaterialKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StockProvider()..fetchItems()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Material Kita',
        theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
        home: const SplashScreen(),

        // ✅ ROUTES
        routes: {
          '/main': (_) => const MainNav(),
          '/login': (_) => const LoginScreen(),
          '/stock-in': (_) => const StockTransactionScreen(type: 'IN'),
          '/stock-out': (_) => const StockTransactionScreen(type: 'OUT'),

          // ✅ INI YANG MEMPERBAIKI ERROR FAB
          '/item-form': (_) => const ItemFormScreen(),
        },
      ),
    );
  }
}
