import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/item_model.dart';
import '../providers/stock_provider.dart';

class ItemFormScreen extends StatefulWidget {
  final ItemModel? item; // null = tambah, ada = edit
  const ItemFormScreen({super.key, this.item});

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _codeC;
  late final TextEditingController _nameC;
  late final TextEditingController _categoryC;
  late final TextEditingController _unitC;
  late final TextEditingController _stockC;
  late final TextEditingController _minStockC;
  late final TextEditingController _purchasePriceC;
  late final TextEditingController _sellingPriceC;
  late final TextEditingController _locationC;
  late final TextEditingController _notesC;

  bool _saving = false;

  bool get isEdit => widget.item != null;

  @override
  void initState() {
    super.initState();
    final it = widget.item;

    _codeC = TextEditingController(text: it?.code ?? '');
    _nameC = TextEditingController(text: it?.name ?? '');
    _categoryC = TextEditingController(text: it?.category ?? '');
    _unitC = TextEditingController(text: it?.unit ?? '');

    _stockC = TextEditingController(text: (it?.stock ?? 0).toString());
    _minStockC = TextEditingController(text: (it?.minStock ?? 0).toString());
    _purchasePriceC = TextEditingController(text: (it?.purchasePrice ?? 0).toString());
    _sellingPriceC = TextEditingController(text: (it?.sellingPrice ?? 0).toString());

    _locationC = TextEditingController(text: it?.location ?? '');
    _notesC = TextEditingController(text: it?.notes ?? '');
  }

  @override
  void dispose() {
    _codeC.dispose();
    _nameC.dispose();
    _categoryC.dispose();
    _unitC.dispose();
    _stockC.dispose();
    _minStockC.dispose();
    _purchasePriceC.dispose();
    _sellingPriceC.dispose();
    _locationC.dispose();
    _notesC.dispose();
    super.dispose();
  }

  int _parseInt(String text) {
    final clean = text.replaceAll('.', '').replaceAll(',', '').trim();
    return int.tryParse(clean) ?? 0;
  }

  String? _requiredValidator(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label wajib diisi';
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final now = DateTime.now();

      final newItem = ItemModel(
        id: widget.item?.id,
        code: _codeC.text.trim(),
        name: _nameC.text.trim(),
        category: _categoryC.text.trim(),
        unit: _unitC.text.trim(),
        stock: _parseInt(_stockC.text),
        minStock: _parseInt(_minStockC.text),
        purchasePrice: _parseInt(_purchasePriceC.text),
        sellingPrice: _parseInt(_sellingPriceC.text),
        location: _locationC.text.trim().isEmpty ? null : _locationC.text.trim(),
        notes: _notesC.text.trim().isEmpty ? null : _notesC.text.trim(),
        createdAt: widget.item?.createdAt ?? now,
        updatedAt: now,
      );

      final provider = context.read<StockProvider>();

      if (isEdit) {
        await provider.updateItem(newItem);
      } else {
        await provider.addItem(newItem);
      }

      if (!mounted) return;

      // ✅ KEMBALIKAN TRUE agar ItemList bisa refresh
      Navigator.pop(context, true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(isEdit ? 'Barang berhasil diperbarui' : 'Barang berhasil ditambahkan')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color cardBorder = Color(0xFFE3E7F1);

    final inputBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: cardBorder),
    );

    InputDecoration deco(String label, {IconData? icon}) => InputDecoration(
          labelText: label,
          prefixIcon: icon != null ? Icon(icon) : null,
          border: inputBorder,
          enabledBorder: inputBorder,
          focusedBorder: inputBorder.copyWith(
            borderSide: const BorderSide(color: Color(0xFF2563EB)),
          ),
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Barang' : 'Tambah Barang'),
        foregroundColor: Colors.white,
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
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
            colors: [Color(0xFFF3F7FF), Color(0xFFEEE9FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: cardBorder),
                boxShadow: const [
                  BoxShadow(color: Color(0x0F000000), blurRadius: 12, offset: Offset(0, 6)),
                ],
              ),
              child: Column(
                children: [
                  TextFormField(
                    controller: _codeC,
                    decoration: deco('Kode Barang', icon: Icons.qr_code_2),
                    validator: (v) => _requiredValidator(v, 'Kode'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _nameC,
                    decoration: deco('Nama Barang', icon: Icons.inventory_2_outlined),
                    validator: (v) => _requiredValidator(v, 'Nama'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _categoryC,
                    decoration: deco('Kategori', icon: Icons.category_outlined),
                    validator: (v) => _requiredValidator(v, 'Kategori'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _unitC,
                    decoration: deco('Satuan (pcs/sak/dus)', icon: Icons.straighten),
                    validator: (v) => _requiredValidator(v, 'Satuan'),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _stockC,
                          decoration: deco('Stok Awal', icon: Icons.numbers),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _minStockC,
                          decoration: deco('Stok Minimum', icon: Icons.warning_amber),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _purchasePriceC,
                          decoration: deco('Harga Beli', icon: Icons.shopping_cart_outlined),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _sellingPriceC,
                          decoration: deco('Harga Jual', icon: Icons.sell_outlined),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _locationC,
                    decoration: deco('Lokasi Rak (opsional)', icon: Icons.location_on_outlined),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesC,
                    decoration: deco('Catatan (opsional)', icon: Icons.notes_outlined),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _save,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: _saving
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(isEdit ? 'Simpan Perubahan' : 'Tambah Barang'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
