import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/stock_provider.dart';
import '../data/models/item_model.dart';
import '../widgets/gradient_app_bar.dart';
import 'item_detail_screen.dart';

class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StockProvider>();

    final items = provider.items.where((i) {
      final q = searchQuery.toLowerCase();
      return i.name.toLowerCase().contains(q) || i.code.toLowerCase().contains(q);
    }).toList();

    const Color cardBorder = Color(0xFFE3E7F1);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: const GradientAppBar(title: "Daftar Barang"),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // pastikan route ini ada di main.dart
          final result = await Navigator.pushNamed(context, '/item-form');
          if (result == true) {
            await context.read<StockProvider>().fetchItems();
          }
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              onChanged: (v) => setState(() => searchQuery = v),
              decoration: InputDecoration(
                hintText: "Cari barang (nama/kode)...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF1F5F9),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: cardBorder),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: cardBorder),
                ),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(child: Text("Barang tidak ditemukan"))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final ItemModel item = items[index];
                      final isLow = item.stock <= item.minStock;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: cardBorder),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: (isLow ? Colors.red : Colors.blue).withValues(alpha: 0.12),
                            child: Icon(Icons.inventory_2_rounded,
                                color: isLow ? Colors.red : Colors.blue),
                          ),
                          title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                          subtitle: Text("Kode: ${item.code}  •  Stok: ${item.stock} ${item.unit}"),
                          trailing: isLow
                              ? const Icon(Icons.warning_rounded, color: Colors.red)
                              : const Icon(Icons.chevron_right),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ItemDetailScreen(item: item)),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
