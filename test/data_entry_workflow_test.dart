import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:godam/data/godam_repository.dart';
import 'package:godam/data/models.dart';
import 'package:godam/screens/empty_state_page.dart';
import 'package:godam/screens/record_tab_page.dart';

class MemoryRepository extends GodamRepository {
  final List<InventoryItem> inventory = [];
  final List<ExpenseRecord> costs = [];
  final List<Map<String, Object?>> receipts = [];
  int _next = 1;

  @override
  Future<List<InventoryItem>> items() async => List.of(inventory);
  @override
  Future<void> saveItem(InventoryItem item) async {
    if (item.id == null) {
      inventory.add(
        InventoryItem(
          id: _next++,
          name: item.name,
          category: item.category,
          quantity: item.quantity,
          unit: item.unit,
          purchasePrice: item.purchasePrice,
          sellingPrice: item.sellingPrice,
        ),
      );
    } else {
      final index = inventory.indexWhere((record) => record.id == item.id);
      inventory[index] = item;
    }
  }

  @override
  Future<void> deleteItem(int id) async {
    inventory.removeWhere((item) => item.id == id);
  }

  @override
  Future<List<ExpenseRecord>> expenses() async => List.of(costs);
  @override
  Future<void> saveExpense(ExpenseRecord expense) async {
    if (expense.id == null) {
      costs.add(
        ExpenseRecord(
          id: _next++,
          amount: expense.amount,
          category: expense.category,
          date: expense.date,
          description: expense.description,
        ),
      );
    } else {
      costs[costs.indexWhere((e) => e.id == expense.id)] = expense;
    }
  }

  @override
  Future<void> deleteExpense(int id) async {
    costs.removeWhere((expense) => expense.id == id);
  }

  @override
  Future<List<Map<String, Object?>>> sales() async => receipts;
  @override
  Future<void> createSale(List<SaleDraftLine> lines, DateTime date) async {
    var total = 0;
    for (final line in lines) {
      final index = inventory.indexWhere((item) => item.id == line.item.id);
      final item = inventory[index];
      if (line.quantity > item.quantity) throw StateError('Not enough stock.');
      total += (line.quantity * item.sellingPrice).round();
      inventory[index] = InventoryItem(
        id: item.id,
        name: item.name,
        category: item.category,
        quantity: item.quantity - line.quantity,
        unit: item.unit,
        purchasePrice: item.purchasePrice,
        sellingPrice: item.sellingPrice,
      );
    }
    receipts.add({
      'id': _next++,
      'date': date.toIso8601String(),
      'total': total,
      'line_count': lines.length,
    });
  }

  @override
  Future<void> deleteSale(int id) async {
    receipts.removeWhere((sale) => sale['id'] == id);
    // The inventory restoration path is exercised by the real repository's transaction.
  }

  @override
  Future<Map<String, int>> summary({DateTime? from}) async => {
    'items': inventory.length,
    'expenses': costs.fold(0, (sum, e) => sum + e.amount),
    'sales': 0,
  };
  @override
  Future<Map<String, List<Map<String, Object?>>>> dashboardBreakdowns({
    DateTime? from,
  }) async => {'sales': [], 'expenses': []};
  @override
  Future<List<Map<String, Object?>>> dashboardRecentActivity({
    int limit = 2,
  }) async => [];
}

void main() {
  testWidgets('inventory empty to create, edit, delete and empty again', (
    tester,
  ) async {
    final repository = MemoryRepository();
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecordTabPage(
            kind: EmptyStateKind.inventory,
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('گدام شما خالیه!'), findsOneWidget);
    await tester.tap(find.text('افزودن جنس'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'برنج');
    await tester.enterText(fields.at(1), '10');
    await tester.enterText(fields.at(2), '4.5');
    await tester.enterText(fields.at(3), '6');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('برنج'), findsNWidgets(2));

    await tester.tap(find.text('برنج').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'برنج ممتاز');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(find.text('برنج ممتاز'), findsNWidgets(2));

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    expect(find.text('گدام شما خالیه!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expense can be validated, created, edited and deleted', (
    tester,
  ) async {
    final repository = MemoryRepository();
    await tester.binding.setSurfaceSize(const Size(393, 852));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RecordTabPage(
            kind: EmptyStateKind.expenses,
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('ثبت مصارف'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('این بخش را پر کنید.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, '1.25');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('1.25'), findsNWidgets(2));
    await tester.tap(find.textContaining('1.25').last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextFormField).first, '2.50');
    await tester.tap(find.text('ذخیره'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('2.50'), findsNWidgets(2));
    await tester.tap(find.byTooltip('گزینه‌های مصرف').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    expect(find.text('هنوز مصرفی ثبت نشده'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'sale records selected quantities and returns to empty state when deleted',
    (tester) async {
      final repository = MemoryRepository();
      await repository.saveItem(
        const InventoryItem(
          name: 'چای',
          category: 'خوراکی',
          quantity: 5,
          unit: 'بسته',
          purchasePrice: 100,
          sellingPrice: 250,
        ),
      );
      await tester.binding.setSurfaceSize(const Size(393, 852));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: RecordTabPage(
              kind: EmptyStateKind.sales,
              repository: repository,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('ثبت فروش'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField).first, '2');
      await tester.tap(find.text('ذخیره'));
      await tester.pumpAndSettle();
      expect(find.text('5.00'), findsNWidgets(2));
      expect(repository.inventory.single.quantity, 3);
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف').last);
      await tester.pumpAndSettle();
      expect(find.text('چیزی فروخته نشده!'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
