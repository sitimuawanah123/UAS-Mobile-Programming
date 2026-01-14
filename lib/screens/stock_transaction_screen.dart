import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/item_model.dart';
import '../providers/stock_provider.dart';

class StockTransactionScreen extends StatefulWidget {
  final String type; // 'IN' atau 'OUT'
  const StockTransactionScreen({super.key, required this.type});

  @override
  State<StockTransactionScreen> createState() => _StockTransactionScreenState();
}

class _StockTransactionScreenState extends State<StockTransactionScreen> {
  ItemModel? selectedItem;
  final _qtyController = TextEditingController();
  final _partnerController = TextEditingController();
  final _notesController = TextEditingController();

  bool _loadingItems = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // ✅ Pastikan data barang diload ketika layar transaksi dibuka
    Future.microtask(_ensureItemsLoaded);
  }

  Future<void> _ensureItemsLoaded() async {
    try {
      final provider = context.read<StockProvider>();

      // load ulang untuk memastikan dropdown terisi
      await provider.fetchItems();
    } finally {
      if (mounted) setState(() => _loadingItems = false);
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _partnerController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  int _parseQty(String text) {
    final clean = text.replaceAll('.', '').replaceAll(',', '').trim();
    return int.tryParse(clean) ?? 0;
  }

  Future<void> _submit() async {
    if (_saving) return;

    if (selectedItem == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Pilih barang terlebih dahulu")),
      );
      return;
    }

    final qty = _parseQty(_qtyController.text);
    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Jumlah harus lebih dari 0")),
      );
      return;
    }

    setState(() => _saving = true);

    try {
      await context.read<StockProvider>().updateStock(
            selectedItem!.id!,
            qty,
            widget.type,
            partner: _partnerController.text.trim().isEmpty ? null : _partnerController.text.trim(),
            notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
          );

      if (!mounted) return;

      // ✅ Kembalikan true agar TransactionMenu refresh riwayat
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal menyimpan: $e")),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<StockProvider>().items;

    const Color cardBorder = Color(0xFFE3E7F1);
    const Color accentBlue = Color(0xFF1D4ED8);
    const Color accentPurple = Color(0xFF6D28D9);

    final InputBorder inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: Color(0xFFE3E7F1)),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          widget.type == 'IN' ? "Barang Masuk" : "Barang Keluar",
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
            ),
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: Colors.white24),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF3F7FF), Color(0xFFEEE9FF)],
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder),
              boxShadow: const [
                BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 6))
              ],
            ),
            child: Column(
              children: [
                // ✅ Loading barang
                if (_loadingItems)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: CircularProgressIndicator(),
                  ),

                if (!_loadingItems && items.isEmpty)
                  Column(
                    children: [
                      const Icon(Icons.inventory_2_outlined, size: 50, color: Colors.grey),
                      const SizedBox(height: 8),
                      const Text("Data barang masih kosong",
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      const Text("Tambahkan barang dulu di menu Barang",
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: _ensureItemsLoaded,
                        child: const Text("Muat Ulang"),
                      ),
                    ],
                  ),

                if (!_loadingItems && items.isNotEmpty) ...[
                  DropdownButtonFormField<ItemModel>(
                    value: selectedItem,
                    hint: const Text("Pilih Barang"),
                    isExpanded: true,
                    items: items
                        .map((i) => DropdownMenuItem(
                              value: i,
                              child: Text("${i.name} (Stok: ${i.stock})"),
                            ))
                        .toList(),
                    onChanged: (val) => setState(() => selectedItem = val),
                    decoration: InputDecoration(
                      border: inputBorder,
                      enabledBorder: inputBorder,
                      focusedBorder: inputBorder.copyWith(
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _qtyController,
                    decoration: InputDecoration(
                      labelText: "Jumlah",
                      border: inputBorder,
                      enabledBorder: inputBorder,
                      focusedBorder: inputBorder.copyWith(
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _partnerController,
                    decoration: InputDecoration(
                      labelText: widget.type == 'IN' ? "Supplier (opsional)" : "Penerima (opsional)",
                      border: inputBorder,
                      enabledBorder: inputBorder,
                      focusedBorder: inputBorder.copyWith(
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _notesController,
                    decoration: InputDecoration(
                      labelText: "Catatan (opsional)",
                      border: inputBorder,
                      enabledBorder: inputBorder,
                      focusedBorder: inputBorder.copyWith(
                        borderSide: const BorderSide(color: Color(0xFF2563EB)),
                      ),
                      filled: true,
                      fillColor: const Color(0xFFF9FAFB),
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.type == 'IN' ? accentBlue : accentPurple,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Text("Simpan Transaksi"),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
