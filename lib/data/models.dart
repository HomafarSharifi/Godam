class InventoryItem {
  const InventoryItem({
    this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.purchasePrice,
    required this.sellingPrice,
  });
  final int? id;
  final String name, category, unit;
  final double quantity;
  final int purchasePrice, sellingPrice;
  factory InventoryItem.fromMap(Map<String, Object?> m) => InventoryItem(
    id: m['id'] as int,
    name: m['name'] as String,
    category: m['category'] as String,
    quantity: (m['quantity'] as num).toDouble(),
    unit: m['unit'] as String,
    purchasePrice: m['purchase_price'] as int,
    sellingPrice: m['selling_price'] as int,
  );
  Map<String, Object?> toMap() => {
    'name': name,
    'category': category,
    'quantity': quantity,
    'unit': unit,
    'purchase_price': purchasePrice,
    'selling_price': sellingPrice,
  };
}

class ExpenseRecord {
  const ExpenseRecord({
    this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.description,
  });
  final int? id;
  final int amount;
  final String category, date;
  final String? description;
  factory ExpenseRecord.fromMap(Map<String, Object?> m) => ExpenseRecord(
    id: m['id'] as int,
    amount: m['amount'] as int,
    category: m['category'] as String,
    date: m['date'] as String,
    description: m['description'] as String?,
  );
  Map<String, Object?> toMap() => {
    'amount': amount,
    'category': category,
    'date': date,
    'description': description,
  };
}

class SaleDraftLine {
  const SaleDraftLine({required this.item, required this.quantity});
  final InventoryItem item;
  final double quantity;
}
