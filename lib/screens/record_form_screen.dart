import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../data/godam_repository.dart';
import '../data/models.dart';

enum RecordFormKind { item, expense, sale }

class RecordFormScreen extends StatefulWidget {
  const RecordFormScreen({
    super.key,
    required this.kind,
    required this.repository,
    this.item,
    this.expense,
  });
  final RecordFormKind kind;
  final GodamRepository repository;
  final InventoryItem? item;
  final ExpenseRecord? expense;
  @override
  State<RecordFormScreen> createState() => _RecordFormScreenState();
}

class _RecordFormScreenState extends State<RecordFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _category = TextEditingController(text: widget.item?.category);
  late final _quantity = TextEditingController(
    text: widget.item?.quantity.toString(),
  );
  late final _purchase = TextEditingController(
    text: widget.item == null
        ? ''
        : (widget.item!.purchasePrice / 100).toStringAsFixed(2),
  );
  late final _selling = TextEditingController(
    text: widget.item == null
        ? ''
        : (widget.item!.sellingPrice / 100).toStringAsFixed(2),
  );
  late final _amount = TextEditingController(
    text: widget.expense == null
        ? ''
        : (widget.expense!.amount / 100).toStringAsFixed(2),
  );
  late final _description = TextEditingController(
    text: widget.expense?.description,
  );
  late final _unit = TextEditingController(text: widget.item?.unit ?? 'عدد');
  late DateTime _date =
      DateTime.tryParse(widget.expense?.date ?? '') ?? DateTime.now();
  bool _saving = false;
  List<InventoryItem> _items = [];
  final Map<int, double> _saleQuantities = {};
  static const _itemCategories = [
    'خوراکی',
    'نوشیدنی',
    'بهداشتی',
    'پوشاک',
    'سایر',
  ];
  static const _expenseCategories = [
    'کرایه',
    'برق و آب',
    'خرید اجناس',
    'معاش',
    'سایر',
  ];
  static const _units = ['عدد', 'بسته', 'کیلوگرام', 'لیتر'];

  @override
  void initState() {
    super.initState();
    if (widget.kind == RecordFormKind.sale) _loadItems();
  }

  Future<void> _loadItems() async {
    try {
      final items = await widget.repository.items();
      if (mounted) {
        setState(() => _items = items.where((e) => e.quantity > 0).toList());
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _category,
      _quantity,
      _purchase,
      _selling,
      _amount,
      _description,
      _unit,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  String get _title => switch (widget.kind) {
    RecordFormKind.item => widget.item == null ? 'افزودن جنس' : 'ویرایش جنس',
    RecordFormKind.expense =>
      widget.expense == null ? 'ثبت مصرف' : 'ویرایش مصرف',
    RecordFormKind.sale => 'ثبت فروش',
  };
  int _money(String value) => (double.parse(value.trim()) * 100).round();
  String? _required(String? v) =>
      v == null || v.trim().isEmpty ? 'این بخش را پر کنید.' : null;
  String? _positive(String? v) {
    if (_required(v) != null) return _required(v);
    final n = double.tryParse(v!.trim());
    return n == null || n <= 0 ? 'مقدار باید بیشتر از صفر باشد.' : null;
  }

  String? _nonNegative(String? v) {
    if (_required(v) != null) return _required(v);
    final n = double.tryParse(v!.trim());
    return n == null || n < 0 ? 'مقدار معتبر وارد کنید.' : null;
  }

  Future<void> _save() async {
    if (_saving || !(_form.currentState?.validate() ?? false)) return;
    if (widget.kind == RecordFormKind.sale && _saleQuantities.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('حداقل یک جنس انتخاب کنید.')),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      switch (widget.kind) {
        case RecordFormKind.item:
          await widget.repository.saveItem(
            InventoryItem(
              id: widget.item?.id,
              name: _name.text.trim(),
              category: _category.text.trim(),
              quantity: double.parse(_quantity.text),
              unit: _unit.text.trim(),
              purchasePrice: _money(_purchase.text),
              sellingPrice: _money(_selling.text),
            ),
          );
        case RecordFormKind.expense:
          await widget.repository.saveExpense(
            ExpenseRecord(
              id: widget.expense?.id,
              amount: _money(_amount.text),
              category: _category.text.trim(),
              date: _date.toIso8601String(),
              description: _description.text.trim().isEmpty
                  ? null
                  : _description.text.trim(),
            ),
          );
        case RecordFormKind.sale:
          await widget.repository.createSale(
            _saleQuantities.entries
                .map(
                  (e) => SaleDraftLine(
                    item: _items.firstWhere((i) => i.id == e.key),
                    quantity: e.value,
                  ),
                )
                .toList(),
            _date,
          );
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'ذخیره انجام نشد: ${e.toString().replaceFirst('Exception: ', '')}',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      backgroundColor: const Color(0xFFFBFAF6),
      appBar: AppBar(
        title: Text(_title, style: const TextStyle(fontFamily: 'Kalameh')),
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              if (widget.kind == RecordFormKind.item) ...[
                _field('نام جنس *', _name, validator: _required),
                _choice('دسته‌بندی *', _category, _itemCategories),
                _field(
                  'مقدار موجودی *',
                  _quantity,
                  number: true,
                  validator: _nonNegative,
                ),
                _choice('واحد *', _unit, _units),
                _field(
                  'قیمت خرید *',
                  _purchase,
                  number: true,
                  validator: _nonNegative,
                ),
                _field(
                  'قیمت فروش *',
                  _selling,
                  number: true,
                  validator: _nonNegative,
                ),
              ],
              if (widget.kind == RecordFormKind.expense) ...[
                _field(
                  'مبلغ مصرف *',
                  _amount,
                  number: true,
                  validator: _positive,
                ),
                _choice('دسته‌بندی *', _category, _expenseCategories),
                _dateButton(),
                _field('توضیحات (اختیاری)', _description, lines: 3),
              ],
              if (widget.kind == RecordFormKind.sale) ...[
                _dateButton(),
                if (_items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('جنس دارای موجودی برای فروش وجود ندارد.'),
                  )
                else
                  ..._items.map(
                    (item) => Card(
                      color: Colors.white,
                      child: ListTile(
                        title: Text(item.name),
                        subtitle: Text(
                          'موجودی: ${item.quantity} ${item.unit} · قیمت: ${(item.sellingPrice / 100).toStringAsFixed(2)}',
                        ),
                        trailing: SizedBox(
                          width: 76,
                          child: TextFormField(
                            key: ValueKey('sale-${item.id}'),
                            decoration: const InputDecoration(
                              labelText: 'تعداد',
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.]'),
                              ),
                            ],
                            onChanged: (v) {
                              final n = double.tryParse(v);
                              setState(() {
                                if (n == null || n <= 0) {
                                  _saleQuantities.remove(item.id);
                                } else {
                                  _saleQuantities[item.id!] = n;
                                }
                              });
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                Text(
                  'مجموع: ${_saleTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => Navigator.pop(context),
                      child: const Text('انصراف'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF008081),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('ذخیره'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  double get _saleTotal {
    var total = 0.0;
    for (final e in _saleQuantities.entries) {
      final item = _items.where((i) => i.id == e.key).firstOrNull;
      if (item != null) total += e.value * item.sellingPrice / 100;
    }
    return total;
  }

  Widget _field(
    String label,
    TextEditingController controller, {
    bool number = false,
    int lines = 1,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: TextFormField(
      controller: controller,
      maxLines: lines,
      validator: validator,
      keyboardType: number
          ? const TextInputType.numberWithOptions(decimal: true)
          : TextInputType.text,
      inputFormatters: number
          ? [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))]
          : null,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      ),
    ),
  );
  Widget _choice(
    String label,
    TextEditingController controller,
    List<String> options,
  ) {
    final choices = [...options];
    if (controller.text.isNotEmpty && !choices.contains(controller.text)) {
      choices.insert(0, controller.text);
    }
    final initial = controller.text.isNotEmpty
        ? controller.text
        : choices.first;
    if (controller.text.isEmpty) controller.text = initial;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: DropdownButtonFormField<String>(
        initialValue: initial,
        isExpanded: true,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        ),
        items: choices
            .map((value) => DropdownMenuItem(value: value, child: Text(value)))
            .toList(),
        validator: (value) => value == null ? 'یک گزینه انتخاب کنید.' : null,
        onChanged: (value) {
          if (value != null) controller.text = value;
        },
      ),
    );
  }

  Widget _dateButton() => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: OutlinedButton.icon(
      onPressed: () async {
        final selected = await showDatePicker(
          context: context,
          initialDate: _date,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (selected != null) setState(() => _date = selected);
      },
      icon: const Icon(Icons.calendar_today),
      label: Text('تاریخ: ${_date.year}/${_date.month}/${_date.day}'),
    ),
  );
}
