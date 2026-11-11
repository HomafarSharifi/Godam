import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../data/godam_repository.dart';
import '../data/models.dart';
import 'empty_state_page.dart';
import 'record_form_screen.dart';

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
  bool get _sale => widget.kind == EmptyStateKind.sales;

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
      if (_inventory) {
        _items = await widget.repository.items();
      }
      if (_expense) {
        _expenses = await widget.repository.expenses();
      }
      if (_sale) {
        _sales = await widget.repository.sales();
      }
    } catch (e) {
      _loadError = e.toString();
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _form({InventoryItem? item, ExpenseRecord? expense}) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          kind: _inventory
              ? RecordFormKind.item
              : _expense
              ? RecordFormKind.expense
              : RecordFormKind.sale,
          repository: widget.repository,
          item: item,
          expense: expense,
        ),
      ),
    );
    if (mounted) {
      _refresh();
      if (saved == true) {
        widget.onChanged?.call();
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('با موفقیت ذخیره شد.')));
      }
    }
  }

  Future<void> _delete(Future<void> Function() delete) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('حذف رکورد'),
        content: const Text('این رکورد حذف شود؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('انصراف'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (ok == true) {
      try {
        await delete();
        await _refresh();
        widget.onChanged?.call();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('حذف انجام نشد: $e')));
        }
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
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('بارگذاری اطلاعات انجام نشد. دوباره تلاش کنید.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _refresh,
                child: const Text('تلاش دوباره'),
              ),
            ],
          ),
        ),
      );
    }
    final count = _inventory
        ? _items.length
        : _expense
        ? _expenses.length
        : _sales.length;
    if (count == 0) {
      return EmptyStatePage(state: widget.kind, onAction: () => _form());
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 88),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            onPressed: () => _form(),
            icon: const Icon(Icons.add),
            label: Text(
              _inventory
                  ? 'افزودن جنس'
                  : _expense
                  ? 'ثبت مصرف'
                  : 'ثبت فروش',
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (_inventory)
          ..._items.map(
            (item) => Card(
              color: Colors.white,
              child: ListTile(
                title: Text(item.name),
                subtitle: Text(
                  '${item.category} · ${item.quantity} ${item.unit} · ${(item.sellingPrice / 100).toStringAsFixed(2)}',
                ),
                onTap: () => _form(item: item),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      _delete(() => widget.repository.deleteItem(item.id!)),
                ),
              ),
            ),
          )
        else if (_expense)
          ..._expenses.map(
            (expense) => Card(
              color: Colors.white,
              child: ListTile(
                title: Text(
                  '${(expense.amount / 100).toStringAsFixed(2)} · ${expense.category}',
                ),
                subtitle: Text(
                  '${expense.date.substring(0, 10)}${expense.description == null ? '' : ' · ${expense.description}'}',
                ),
                onTap: () => _form(expense: expense),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(
                    () => widget.repository.deleteExpense(expense.id!),
                  ),
                ),
              ),
            ),
          )
        else
          ..._sales.map(
            (sale) => Card(
              color: Colors.white,
              child: ListTile(
                title: Text(
                  'فروش ${((sale['total'] as int) / 100).toStringAsFixed(2)}',
                ),
                subtitle: Text(
                  '${(sale['date'] as String).substring(0, 10)} · ${sale['line_count']} جنس',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(
                    () => widget.repository.deleteSale(sale['id'] as int),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.repository,
    required this.onAddItem,
    required this.revision,
  });
  final GodamRepository repository;
  final VoidCallback onAddItem;
  final ValueListenable<int> revision;
  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late Future<Map<String, int>> _summary;
  @override
  void initState() {
    super.initState();
    _summary = widget.repository.summary();
    widget.revision.addListener(_reload);
  }

  @override
  void dispose() {
    widget.revision.removeListener(_reload);
    super.dispose();
  }

  void _reload() {
    setState(() => _summary = widget.repository.summary());
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, int>>(
    future: _summary,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('بارگذاری گزارش انجام نشد. دوباره تلاش کنید.'),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _reload,
                child: const Text('تلاش دوباره'),
              ),
            ],
          ),
        );
      }
      if (!snapshot.hasData) {
        return const Center(
          child: CircularProgressIndicator(color: Color(0xFF008081)),
        );
      }
      final data = snapshot.data!;
      if (data['items'] == 0 && data['expenses'] == 0 && data['sales'] == 0) {
        return EmptyStatePage(
          state: EmptyStateKind.home,
          onAction: widget.onAddItem,
        );
      }
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Text(
            'گزارش کلی',
            style: TextStyle(
              fontFamily: 'Kalameh',
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _metric('تعداد اجناس', data['items'].toString()),
          _metric('مجموع فروش', (data['sales']! / 100).toStringAsFixed(2)),
          _metric('مجموع مصارف', (data['expenses']! / 100).toStringAsFixed(2)),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: widget.onAddItem,
            icon: const Icon(Icons.add),
            label: const Text('افزودن جنس'),
          ),
        ],
      );
    },
  );
  Widget _metric(String title, String value) => Card(
    color: Colors.white,
    child: ListTile(
      title: Text(title),
      trailing: Text(
        value,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
