import 'package:material_ui/material_ui.dart';
import 'package:flutter/foundation.dart';

import '../data/godam_repository.dart';
import '../data/models.dart';
import 'empty_state_page.dart';
import 'expense_screen.dart';
import 'inventory_screen.dart';
import 'record_form_screen.dart';
import 'sell_screen.dart';

/// Loads records and routes actions; each populated tab owns its own layout.
class RecordTabPage extends StatefulWidget {
  const RecordTabPage({
    super.key,
    required this.kind,
    required this.repository,
    this.onChanged,
    this.revision,
  });

  final EmptyStateKind kind;
  final GodamRepository repository;
  final VoidCallback? onChanged;
  final ValueListenable<int>? revision;

  @override
  State<RecordTabPage> createState() => _RecordTabPageState();
}

class _RecordTabPageState extends State<RecordTabPage> {
  List<InventoryItem> _items = [];
  List<ExpenseRecord> _expenses = [];
  List<Map<String, Object?>> _sales = [];
  bool _loading = true;
  String? _loadError;

  bool get _inventory => widget.kind == EmptyStateKind.inventory;
  bool get _expense => widget.kind == EmptyStateKind.expenses;

  @override
  void initState() {
    super.initState();
    widget.revision?.addListener(_revisionChanged);
    _refresh();
  }

  @override
  void dispose() {
    widget.revision?.removeListener(_revisionChanged);
    super.dispose();
  }

  void _revisionChanged() {
    if (mounted) _refresh();
  }

  Future<void> _refresh() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      if (_inventory) _items = await widget.repository.items();
      if (_expense) _expenses = await widget.repository.expenses();
      if (!_inventory && !_expense) _sales = await widget.repository.sales();
    } catch (error) {
      _loadError = '$error';
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _openForm({InventoryItem? item, ExpenseRecord? expense}) async {
    final kind = _inventory
        ? RecordFormKind.item
        : _expense
        ? RecordFormKind.expense
        : RecordFormKind.sale;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          kind: kind,
          repository: widget.repository,
          item: item,
          expense: expense,
        ),
      ),
    );
    if (!mounted) return;
    await _refresh();
    if (!mounted) return;
    if (saved == true) {
      widget.onChanged?.call();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('با موفقیت ذخیره شد.')));
    }
  }

  Future<void> _openSale() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          kind: RecordFormKind.sale,
          repository: widget.repository,
        ),
      ),
    );
    if (!mounted) return;
    await _refresh();
    if (!mounted) return;
    if (saved == true) {
      widget.onChanged?.call();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('با موفقیت ذخیره شد.')));
    }
  }

  Future<void> _deleteRecord(Future<void> Function() action) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف رکورد'),
        content: const Text('این رکورد حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await action();
      if (!mounted) return;
      await _refresh();
      widget.onChanged?.call();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('حذف انجام نشد: $error')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF008081)),
      );
    }
    if (_loadError != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('بارگذاری اطلاعات انجام نشد. دوباره تلاش کنید.'),
            const SizedBox(height: 12),
            FilledButton(onPressed: _refresh, child: const Text('تلاش دوباره')),
          ],
        ),
      );
    }
    if (_inventory) {
      return InventoryScreen(
        items: _items,
        onAdd: () => _openForm(),
        onEdit: (item) => _openForm(item: item),
        onDelete: (item) =>
            _deleteRecord(() => widget.repository.deleteItem(item.id!)),
        onSell: _openSale,
      );
    }
    if (_expense) {
      return ExpenseScreen(
        expenses: _expenses,
        onAdd: () => _openForm(),
        onEdit: (expense) => _openForm(expense: expense),
        onDelete: (expense) =>
            _deleteRecord(() => widget.repository.deleteExpense(expense.id!)),
      );
    }
    return SellScreen(
      sales: _sales,
      onAdd: () => _openForm(),
      onDelete: (sale) =>
          _deleteRecord(() => widget.repository.deleteSale(sale['id'] as int)),
    );
  }
}
