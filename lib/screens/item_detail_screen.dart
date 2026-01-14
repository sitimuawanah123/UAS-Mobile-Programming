import 'package:flutter/material.dart';
import '../data/models/item_model.dart';
import '../utils/formatters.dart';

class ItemDetailScreen extends StatelessWidget {
  final ItemModel item;
  const ItemDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final Color background = const Color(0xFFF6F7FB);
    final Color cardBorder = const Color(0xFFE6E8EF);
    final Color textMuted = const Color(0xFF6B7280);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w600)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: cardBorder),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
              boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 6))],
            ),
            child: Column(
              children: [
                _infoTile("Kode Barang", item.code, textMuted),
                _infoTile("Kategori", item.category, textMuted),
                _infoTile("Stok Saat Ini", "${item.stock} ${item.unit}", textMuted),
                _infoTile("Stok Minimum", "${item.minStock} ${item.unit}", textMuted),
                _infoTile("Harga Beli", formatRupiah(item.purchasePrice), textMuted),
                _infoTile("Harga Jual", formatRupiah(item.sellingPrice), textMuted),
                _infoTile("Lokasi Rak", item.location ?? "-", textMuted),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
              boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Catatan", style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(item.notes ?? "Tidak ada catatan.", style: TextStyle(color: textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoTile(String label, String value, Color textMuted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: textMuted)),
          Flexible(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
  }
}
