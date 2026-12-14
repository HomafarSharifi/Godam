import 'package:sqflite/sqflite.dart';

import 'godam_database.dart';
import 'models.dart';

class GodamRepository {
  GodamRepository({GodamDatabase? source})
    : _source = source ?? GodamDatabase.instance;
  final GodamDatabase _source;
  Future<Database> get _db => _source.database;

  Future<Map<String, String>?> profile() async {
    final rows = await (await _db).query('app_profile', where: 'id = 1');
    if (rows.isEmpty) return null;
    return {
      'userName': rows.first['user_name'] as String,
      'shopName': rows.first['shop_name'] as String,
    };
  }

  Future<void> saveProfile({
    required String userName,
    required String shopName,
  }) async {
    await (await _db).insert('app_profile', {
      'id': 1,
      'user_name': userName,
      'shop_name': shopName,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<InventoryItem>> items() async => (await (await _db).query(
    'items',
    orderBy: 'name COLLATE NOCASE',
  )).map(InventoryItem.fromMap).toList();
  Future<void> saveItem(InventoryItem item) async {
    final db = await _db;
    if (item.id == null) {
      await db.insert('items', item.toMap());
    } else {
      await db.update(
        'items',
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
    }
  }

  Future<void> deleteItem(int id) async =>
      (await _db).delete('items', where: 'id = ?', whereArgs: [id]);
  Future<List<ExpenseRecord>> expenses() async => (await (await _db).query(
    'expenses',
    orderBy: 'date DESC, id DESC',
  )).map(ExpenseRecord.fromMap).toList();
  Future<void> saveExpense(ExpenseRecord expense) async {
    final db = await _db;
    if (expense.id == null) {
      await db.insert('expenses', expense.toMap());
    } else {
      await db.update(
        'expenses',
        expense.toMap(),
        where: 'id = ?',
        whereArgs: [expense.id],
      );
    }
  }

  Future<void> deleteExpense(int id) async =>
      (await _db).delete('expenses', where: 'id = ?', whereArgs: [id]);
  Future<void> createSale(List<SaleDraftLine> lines, DateTime date) async {
    if (lines.isEmpty) throw ArgumentError('Add at least one item.');
    final db = await _db;
    await db.transaction((txn) async {
      var total = 0;
      final checked = <(SaleDraftLine, double, int, String)>[];
      final remainingStock = <int, double>{};
      for (final line in lines) {
        final itemId = line.item.id;
        if (itemId == null) {
          throw StateError('Save the inventory item before selling it.');
        }
        final rows = await txn.query(
          'items',
          where: 'id = ?',
          whereArgs: [itemId],
          limit: 1,
        );
        final row = rows.isEmpty ? null : rows.first;
        if (row == null || line.quantity <= 0) {
          throw StateError('An item is no longer available.');
        }
        final available = remainingStock.putIfAbsent(
          itemId,
          () => (row['quantity'] as num).toDouble(),
        );
        if (line.quantity > available) {
          throw StateError('Not enough stock for ${row['name']}.');
        }
        final price = row['selling_price'] as int;
        final updatedStock = available - line.quantity;
        remainingStock[itemId] = updatedStock;
        checked.add((line, updatedStock, price, row['name'] as String));
        total += (line.quantity * price).round();
      }
      final saleId = await txn.insert('sales', {
        'date': date.toIso8601String(),
        'total': total,
      });
      for (final (line, available, price, name) in checked) {
        await txn.insert('sale_lines', {
          'sale_id': saleId,
          'item_id': line.item.id,
          'item_name': name,
          'quantity': line.quantity,
          'unit_price': price,
          'subtotal': (line.quantity * price).round(),
        });
        await txn.update(
          'items',
          {'quantity': available - line.quantity},
          where: 'id = ?',
          whereArgs: [line.item.id],
        );
      }
    });
  }

  Future<List<Map<String, Object?>>> sales() async =>
      (await (await _db).rawQuery(
        '''SELECT s.id, s.date, s.total, COUNT(l.id) AS line_count, GROUP_CONCAT(l.item_name, ', ') AS items FROM sales s LEFT JOIN sale_lines l ON l.sale_id=s.id GROUP BY s.id ORDER BY s.date DESC, s.id DESC''',
      ));

  Future<void> deleteSale(int id) async {
    final db = await _db;
    await db.transaction((txn) async {
      final lines = await txn.query(
        'sale_lines',
        where: 'sale_id = ?',
        whereArgs: [id],
      );
      for (final line in lines) {
        final current = await txn.query(
          'items',
          columns: ['quantity'],
          where: 'id = ?',
          whereArgs: [line['item_id']],
          limit: 1,
        );
        if (current.isNotEmpty) {
          final restored =
              (current.first['quantity'] as num).toDouble() +
              (line['quantity'] as num).toDouble();
          await txn.update(
            'items',
            {'quantity': restored},
            where: 'id = ?',
            whereArgs: [line['item_id']],
          );
        }
      }
      await txn.delete('sales', where: 'id = ?', whereArgs: [id]);
    });
  }

  Future<Map<String, int>> summary({DateTime? from}) async {
    final db = await _db;
    final stock =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM items'),
        ) ??
        0;
    final expense =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COALESCE(SUM(amount),0) FROM expenses${from == null ? '' : ' WHERE date >= ?'}',
            from == null ? null : [from.toIso8601String()],
          ),
        ) ??
        0;
    final sales =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COALESCE(SUM(total),0) FROM sales${from == null ? '' : ' WHERE date >= ?'}',
            from == null ? null : [from.toIso8601String()],
          ),
        ) ??
        0;
    return {'items': stock, 'expenses': expense, 'sales': sales};
  }

  Future<Map<String, List<Map<String, Object?>>>> dashboardBreakdowns({
    DateTime? from,
  }) async {
    final db = await _db;
    final sales = await db.rawQuery('''
      SELECT item_name AS label, SUM(subtotal) AS amount
      FROM sale_lines
      JOIN sales ON sales.id = sale_lines.sale_id
      ${from == null ? '' : 'WHERE sales.date >= ?'}
      GROUP BY item_id, item_name
      ORDER BY amount DESC
      LIMIT 6
    ''', from == null ? null : [from.toIso8601String()]);
    final expenses = await db.rawQuery('''
      SELECT category AS label, SUM(amount) AS amount
      FROM expenses
      ${from == null ? '' : 'WHERE date >= ?'}
      GROUP BY category
      ORDER BY amount DESC
      LIMIT 6
    ''', from == null ? null : [from.toIso8601String()]);
    return {'sales': sales, 'expenses': expenses};
  }

  Future<List<Map<String, Object?>>> dashboardRecentActivity({
    DateTime? from,
    int limit = 2,
  }) async {
    final db = await _db;
    return db.rawQuery(
      '''
      SELECT 'sale' AS kind, 'فروش ثبت شد' AS label, total AS amount, date, id
      FROM sales${from == null ? '' : ' WHERE date >= ?'}
      UNION ALL
      SELECT 'expense' AS kind, category AS label, amount, date, id
      FROM expenses${from == null ? '' : ' WHERE date >= ?'}
      ORDER BY date DESC, id DESC
      LIMIT ?
      ''',
      from == null
          ? [limit]
          : [from.toIso8601String(), from.toIso8601String(), limit],
    );
  }
}
