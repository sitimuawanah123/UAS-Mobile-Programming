class MovementModel {
  final int? id;
  final int itemId;
  final String type; // 'IN' atau 'OUT'
  final int qty;
  final DateTime date;
  final String? partner;
  final String? notes;
  final String? itemName; // Field tambahan untuk join table

  MovementModel({
    this.id, required this.itemId, required this.type, required this.qty,
    required this.date, this.partner, this.notes, this.itemName,
  });

  factory MovementModel.fromMap(Map<String, dynamic> map) => MovementModel(
    id: map['id'],
    itemId: map['item_id'],
    type: map['type'],
    qty: map['qty'],
    date: DateTime.parse(map['date']),
    partner: map['partner'],
    notes: map['notes'],
    itemName: map['item_name'], // Diambil dari join query
  );
}