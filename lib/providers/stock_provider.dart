import 'package:flutter/material.dart';
import '../data/database/db_helper.dart';
import '../data/models/item_model.dart';

class StockProvider extends ChangeNotifier {
  List<ItemModel> _items = [];

  List<ItemModel> get items => _items;

  List<ItemModel> get lowStockItems =>
      _items.where((i) => i.stock <= i.minStock).toList();

  int get totalStockValue {
    int total = 0;
    for (final i in _items) {
      total += (i.purchasePrice * i.stock);
    }
    return total;
  }

  Future<void> fetchItems() async {
    final db = await DBHelper.instance.database;
    final result = await db.query('items', orderBy: 'name ASC');
    _items = result.map((e) => ItemModel.fromMap(e)).toList();
    notifyListeners();
  }

  Future<void> addItem(ItemModel item) async {
    final db = await DBHelper.instance.database;

    final now = DateTime.now().toIso8601String();
    await db.insert('items', item.toMap()
      ..['created_at'] = now
      ..['updated_at'] = now);

    await fetchItems();
  }

  Future<void> updateItem(ItemModel item) async {
    final db = await DBHelper.instance.database;

    final now = DateTime.now().toIso8601String();
    await db.update(
      'items',
      item.toMap()..['updated_at'] = now,
      where: 'id = ?',
      whereArgs: [item.id],
    );

    await fetchItems();
  }

  Future<void> deleteItem(int id) async {
    final db = await DBHelper.instance.database;
    await db.delete('items', where: 'id = ?', whereArgs: [id]);
    await fetchItems();
  }

  Future<void> updateStock(
    int itemId,
    int qty,
    String type, {
    String? partner,
    String? notes,
  }) async {
    if (qty <= 0) return;

    final db = await DBHelper.instance.database;

    await db.transaction((txn) async {
      // ambil stok item saat ini
      final itemRes =
          await txn.query('items', where: 'id = ?', whereArgs: [itemId], limit: 1);
      if (itemRes.isEmpty) return;

      final currentStock = (itemRes.first['stock'] as int?) ?? 0;

      // validasi stok keluar
      if (type == 'OUT' && qty > currentStock) {
        throw Exception("Stok tidak cukup");
      }

      final delta = type == 'IN' ? qty : -qty;

      await txn.rawUpdate(
        'UPDATE items SET stock = stock + ?, updated_at = ? WHERE id = ?',
        [delta, DateTime.now().toIso8601String(), itemId],
      );

      await txn.insert('stock_movements', {
        'item_id': itemId,
        'type': type,
        'qty': qty,
        'date': DateTime.now().toIso8601String(),
        'partner': partner,
        'notes': notes,
      });
    });

    await fetchItems();
  }
}
