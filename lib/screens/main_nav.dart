import 'package:flutter/material.dart';
import 'package:materialkita/screens/dashboard_screen.dart';
import 'package:materialkita/screens/item_list_screen.dart';
import 'package:materialkita/screens/transaction_menu_screen.dart';
import 'package:materialkita/screens/report_screen.dart';

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _selectedIndex = 0;

  final GlobalKey<ReportScreenState> _reportKey = GlobalKey<ReportScreenState>();

  late final List<Widget> _pages = [
    const DashboardScreen(),
    const ItemListScreen(),
    const TransactionMenuScreen(),
    ReportScreen(key: _reportKey),
  ];

  @override
  Widget build(BuildContext context) {
    const Color primaryBlue = Color(0xFF2563EB);

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: NavigationBarTheme(
        data: const NavigationBarThemeData(
          labelTextStyle: WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          indicatorColor: primaryBlue.withValues(alpha: 0.12),
          onDestinationSelected: (index) async {
            setState(() => _selectedIndex = index);

            // ✅ masuk tab laporan -> refresh otomatis
            if (index == 3) {
              await _reportKey.currentState?.refresh();
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: primaryBlue),
              label: 'Dashboard',
            ),
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2, color: primaryBlue),
              label: 'Barang',
            ),
            NavigationDestination(
              icon: Icon(Icons.swap_horiz_outlined),
              selectedIcon: Icon(Icons.swap_horiz, color: primaryBlue),
              label: 'Transaksi',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined),
              selectedIcon: Icon(Icons.analytics, color: primaryBlue),
              label: 'Laporan',
            ),
          ],
        ),
      ),
    );
  }
}
