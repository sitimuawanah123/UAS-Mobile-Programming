import 'package:flutter/material.dart';
import '../data/database/db_helper.dart';
import '../widgets/gradient_app_bar.dart';

class TransactionMenuScreen extends StatefulWidget {
  const TransactionMenuScreen({super.key});

  @override
  State<TransactionMenuScreen> createState() => _TransactionMenuScreenState();
}

class _TransactionMenuScreenState extends State<TransactionMenuScreen> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = _getRecentTransactions();
  }

  Future<void> _reload() async {
    setState(() {
      _future = _getRecentTransactions();
    });
  }

  Future<List<Map<String, dynamic>>> _getRecentTransactions() async {
    final db = await DBHelper.instance.database;
    return db.rawQuery('''
      SELECT m.*, i.name as item_name
      FROM stock_movements m
      JOIN items i ON m.item_id = i.id
      ORDER BY m.id DESC
      LIMIT 10
    ''');
  }

  Future<void> _goTo(String route) async {
    final result = await Navigator.pushNamed(context, route);
    if (result == true) {
      await _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const GradientAppBar(title: "Transaksi Stok"),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                _buildActionCard(
                  label: "Masuk",
                  icon: Icons.add_chart,
                  color: Colors.green,
                  onTap: () => _goTo('/stock-in'),
                ),
                const SizedBox(width: 16),
                _buildActionCard(
                  label: "Keluar",
                  icon: Icons.auto_graph,
                  color: Colors.red,
                  onTap: () => _goTo('/stock-out'),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Riwayat Transaksi Terakhir",
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _future,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final data = snapshot.data!;
                if (data.isEmpty) {
                  return const Center(child: Text("Belum ada transaksi"));
                }

                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final row = data[index];
                    final bool isIn = row['type'] == 'IN';
                    final String name = (row['item_name'] ?? '-').toString();
                    final String date = (row['date'] ?? '').toString().split('T').first;
                    final qty = row['qty'] ?? 0;

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: (isIn ? Colors.green : Colors.red).withValues(alpha: 0.12),
                        child: Icon(
                          isIn ? Icons.arrow_downward : Icons.arrow_upward,
                          color: isIn ? Colors.green : Colors.red,
                        ),
                      ),
                      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(date),
                      trailing: Text(
                        "${isIn ? '+' : '-'}$qty",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: isIn ? Colors.green : Colors.red,
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCard({
    required String label,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Column(
            children: [
              Icon(icon, color: color, size: 34),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      ),
    );
  }
}
