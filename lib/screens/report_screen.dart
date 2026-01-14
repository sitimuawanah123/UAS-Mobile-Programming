import 'package:flutter/material.dart';
import '../data/database/db_helper.dart';
import '../utils/formatters.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => ReportScreenState();
}

class ReportScreenState extends State<ReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;
  bool _loading = true;

  Map<String, dynamic> _daily = {};
  Map<String, dynamic> _monthly = {};
  List<Map<String, dynamic>> _bestSellers = [];

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  // ✅ Dipanggil dari MainNav saat tab laporan dipilih
  Future<void> refresh() async {
    await _loadAll();
  }

  DateTime _startOfDay(DateTime d) => DateTime(d.year, d.month, d.day);
  DateTime _startOfMonth(DateTime d) => DateTime(d.year, d.month, 1);

  Future<void> _loadAll() async {
    if (mounted) setState(() => _loading = true);

    final now = DateTime.now();
    final dayStart = _startOfDay(now);
    final dayEnd = dayStart.add(const Duration(days: 1));
    final monthStart = _startOfMonth(now);
    final nextMonth = DateTime(now.year, now.month + 1, 1);

    final db = await DBHelper.instance.database;

    final inToday = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(qty),0) as total_in
      FROM stock_movements
      WHERE type='IN' AND date >= ? AND date < ?
    ''',
      [dayStart.toIso8601String(), dayEnd.toIso8601String()],
    );

    final outToday = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(qty),0) as total_out
      FROM stock_movements
      WHERE type='OUT' AND date >= ? AND date < ?
    ''',
      [dayStart.toIso8601String(), dayEnd.toIso8601String()],
    );

    final moneyToday = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(m.qty * i.selling_price),0) AS revenue,
        COALESCE(SUM(m.qty * i.purchase_price),0) AS cogs
      FROM stock_movements m
      JOIN items i ON i.id = m.item_id
      WHERE m.type='OUT' AND m.date >= ? AND m.date < ?
    ''',
      [dayStart.toIso8601String(), dayEnd.toIso8601String()],
    );

    final outMonth = await db.rawQuery(
      '''
      SELECT COALESCE(SUM(qty),0) as total_out
      FROM stock_movements
      WHERE type='OUT' AND date >= ? AND date < ?
    ''',
      [monthStart.toIso8601String(), nextMonth.toIso8601String()],
    );

    final moneyMonth = await db.rawQuery(
      '''
      SELECT
        COALESCE(SUM(m.qty * i.selling_price),0) AS revenue,
        COALESCE(SUM(m.qty * i.purchase_price),0) AS cogs
      FROM stock_movements m
      JOIN items i ON i.id = m.item_id
      WHERE m.type='OUT' AND m.date >= ? AND m.date < ?
    ''',
      [monthStart.toIso8601String(), nextMonth.toIso8601String()],
    );

    final best = await db.rawQuery('''
      SELECT
        i.id as item_id,
        i.name as item_name,
        COALESCE(SUM(m.qty),0) AS sold_qty
      FROM stock_movements m
      JOIN items i ON i.id = m.item_id
      WHERE m.type='OUT'
      GROUP BY i.id, i.name
      ORDER BY sold_qty DESC
      LIMIT 5
    ''');

    final dailyRevenue = (moneyToday.first['revenue'] as int?) ?? 0;
    final dailyCogs = (moneyToday.first['cogs'] as int?) ?? 0;

    final monthRevenue = (moneyMonth.first['revenue'] as int?) ?? 0;
    final monthCogs = (moneyMonth.first['cogs'] as int?) ?? 0;

    if (!mounted) return;

    setState(() {
      _daily = {
        'total_in': (inToday.first['total_in'] as int?) ?? 0,
        'total_out': (outToday.first['total_out'] as int?) ?? 0,
        'revenue': dailyRevenue,
        'cogs': dailyCogs,
        'profit': dailyRevenue - dailyCogs,
      };

      _monthly = {
        'total_out': (outMonth.first['total_out'] as int?) ?? 0,
        'revenue': monthRevenue,
        'cogs': monthCogs,
        'profit': monthRevenue - monthCogs,
      };

      _bestSellers = best;
      _loading = false;
    });
  }

  PreferredSizeWidget _topAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      title: const Text(
        'Laporan',
        style: TextStyle(fontWeight: FontWeight.w800),
      ),
      flexibleSpace: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
          ),
        ),
      ),
      bottom: TabBar(
        controller: _tab,
        indicatorColor: Colors.white,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        tabs: const [
          Tab(text: 'Harian'),
          Tab(text: 'Bulanan'),
          Tab(text: 'Terlaris'),
        ],
      ),
    );
  }

  Widget _summaryTile(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3E7F1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF2563EB).withValues(alpha: 0.12),
            child: Icon(icon, color: const Color(0xFF2563EB)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Color(0xFF6B7280), fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pageDaily() {
    final totalIn = _daily['total_in'] ?? 0;
    final totalOut = _daily['total_out'] ?? 0;
    final revenue = _daily['revenue'] ?? 0;
    final cogs = _daily['cogs'] ?? 0;
    final profit = _daily['profit'] ?? 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _summaryTile("Barang Masuk Hari Ini", "$totalIn", Icons.arrow_downward),
        const SizedBox(height: 12),
        _summaryTile("Produk Terjual Hari Ini", "$totalOut", Icons.arrow_upward),
        const SizedBox(height: 12),
        _summaryTile("Pendapatan Hari Ini", formatRupiah(revenue), Icons.payments_outlined),
        const SizedBox(height: 12),
        _summaryTile("Modal Terjual (COGS)", formatRupiah(cogs), Icons.shopping_cart_outlined),
        const SizedBox(height: 12),
        _summaryTile("Laba Hari Ini", formatRupiah(profit), Icons.trending_up),
        const SizedBox(height: 16),
        const Text("Catatan", style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const SizedBox(height: 6),
        const Text(
          "Perhitungan keuangan diambil dari transaksi OUT: qty × harga jual (pendapatan) dan qty × harga beli (modal).",
          style: TextStyle(color: Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _pageMonthly() {
    final totalOut = _monthly['total_out'] ?? 0;
    final revenue = _monthly['revenue'] ?? 0;
    final cogs = _monthly['cogs'] ?? 0;
    final profit = _monthly['profit'] ?? 0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _summaryTile("Produk Terjual Bulan Ini", "$totalOut", Icons.inventory_2_outlined),
        const SizedBox(height: 12),
        _summaryTile("Pendapatan Bulan Ini", formatRupiah(revenue), Icons.payments_outlined),
        const SizedBox(height: 12),
        _summaryTile("Modal Terjual (COGS)", formatRupiah(cogs), Icons.shopping_cart_outlined),
        const SizedBox(height: 12),
        _summaryTile("Laba Bulan Ini", formatRupiah(profit), Icons.trending_up),
      ],
    );
  }

  Widget _pageBestSellers() {
    if (_bestSellers.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          SizedBox(height: 100),
          Icon(Icons.leaderboard_outlined, size: 56, color: Color(0xFF9CA3AF)),
          SizedBox(height: 12),
          Center(child: Text("Belum ada transaksi OUT", style: TextStyle(fontWeight: FontWeight.bold))),
          SizedBox(height: 4),
          Center(child: Text("Terlaris dihitung dari transaksi barang keluar", style: TextStyle(color: Color(0xFF9CA3AF)))),
        ],
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _bestSellers.length,
      itemBuilder: (context, index) {
        final row = _bestSellers[index];
        final name = (row['item_name'] ?? '-').toString();
        final sold = (row['sold_qty'] ?? 0).toString();

        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE3E7F1)),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                child: Text("${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF7C3AED).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  "Terjual: $sold",
                  style: const TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF6D28D9)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _topAppBar(),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF3F7FF), Color(0xFFEEE9FF)],
          ),
        ),
        child: RefreshIndicator(
          onRefresh: _loadAll,
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : TabBarView(
                  controller: _tab,
                  children: [_pageDaily(), _pageMonthly(), _pageBestSellers()],
                ),
        ),
      ),
    );
  }
}
