class ItemModel {
  final int? id;
  final String code, name, category, unit;
  final int stock, minStock, purchasePrice, sellingPrice;
  final String? location, notes;
  final DateTime createdAt, updatedAt;

  ItemModel({
    this.id, required this.code, required this.name, required this.category,
    required this.unit, required this.stock, required this.minStock,
    required this.purchasePrice, required this.sellingPrice,
    this.location, this.notes, required this.createdAt, required this.updatedAt,
  });

  // WAJIB: Agar dropdown tidak error dan transaksi bisa diproses
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ItemModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toMap() => {
    'id': id, 'code': code, 'name': name, 'category': category, 'unit': unit,
    'stock': stock, 'min_stock': minStock, 'purchase_price': purchasePrice,
    'selling_price': sellingPrice, 'location': location, 'notes': notes,
    'created_at': createdAt.toIso8601String(), 'updated_at': updatedAt.toIso8601String(),
  };

  factory ItemModel.fromMap(Map<String, dynamic> map) => ItemModel(
    id: map['id'], 
    code: map['code'] ?? '', 
    name: map['name'] ?? '', 
    category: map['category'] ?? '',
    unit: map['unit'] ?? '', 
    stock: map['stock'] ?? 0, 
    minStock: map['min_stock'] ?? 0, 
    purchasePrice: map['purchase_price'] ?? 0, 
    sellingPrice: map['selling_price'] ?? 0,
    location: map['location'], 
    notes: map['notes'],
    createdAt: DateTime.parse(map['created_at'] ?? DateTime.now().toIso8601String()), 
    updatedAt: DateTime.parse(map['updated_at'] ?? DateTime.now().toIso8601String()),
  );
}