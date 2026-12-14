import 'package:material_ui/material_ui.dart';

import '../data/models.dart';
import '../widgets/populated_screen_widgets.dart';
import 'empty_state_page.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onSell,
  });

  final List<InventoryItem> items;
  final VoidCallback onAdd;
  final ValueChanged<InventoryItem> onEdit;
  final ValueChanged<InventoryItem> onDelete;
  final VoidCallback onSell;

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  String _search = '';
  String _category = 'همه';

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return EmptyStatePage(
        state: EmptyStateKind.inventory,
        onAction: widget.onAdd,
      );
    }

    final categories = [
      'همه',
      ...widget.items.map((item) => item.category).toSet(),
    ];
    final shown = widget.items
        .where(
          (item) =>
              item.name.contains(_search) &&
              (_category == 'همه' || item.category == _category),
        )
        .toList();
    final featured = shown.isEmpty ? widget.items.first : shown.first;
    final quantity = widget.items.fold<double>(
      0,
      (sum, item) => sum + item.quantity,
    );
    final stockValue = widget.items.fold<int>(
      0,
      (sum, item) => sum + (item.quantity * item.purchasePrice).round(),
    );

    return PopulatedScreenTheme(
      child: Material(
        color: Colors.transparent,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 40,
                        child: TextField(
                          onChanged: (value) => setState(() => _search = value),
                          decoration: InputDecoration(
                            hintText: 'جستجوی جنس',
                            prefixIcon: const Icon(Icons.search, size: 18),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.zero,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: godamBorder,
                                width: 0.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 40,
                      height: 40,
                      child: Material(
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(
                            color: godamBorder,
                            width: 0.5,
                          ),
                        ),
                        child: PopupMenuButton<String>(
                          icon: const Icon(
                            Icons.tune,
                            size: 19,
                            color: godamMuted,
                          ),
                          tooltip: 'فیلتر دسته‌بندی',
                          onSelected: (value) =>
                              setState(() => _category = value),
                          itemBuilder: (_) => categories
                              .map(
                                (category) => PopupMenuItem(
                                  value: category,
                                  child: Text(category),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SummaryTile(
                      width: 102,
                      value: _number(quantity),
                      label: 'موجودی',
                      color: godamPaleTeal,
                      foreground: godamTeal,
                      height: 55,
                    ),
                    SummaryTile(
                      width: 124,
                      value: '${widget.items.length}',
                      label: 'انواع اجناس',
                      color: godamPaleTeal,
                      foreground: godamTeal,
                      height: 55,
                    ),
                    SummaryTile(
                      width: 102,
                      value: _money(stockValue),
                      label: 'ارزش خرید',
                      color: godamPaleTeal,
                      foreground: godamTeal,
                      height: 55,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  height: 112,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: godamPaleTeal,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              featured.name,
                              style: const TextStyle(
                                fontFamily: 'Kalameh',
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                                color: godamInk,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '${featured.category} · ${_number(featured.quantity)} ${featured.unit}',
                              style: const TextStyle(
                                fontFamily: 'Kalameh',
                                fontSize: 12,
                                color: godamMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: godamCream,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.inventory_2_outlined,
                          color: godamTeal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  height: 324,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: godamPaleTeal,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'جزئیات ${featured.name}',
                          style: const TextStyle(
                            fontFamily: 'Kalameh',
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: godamInk,
                          ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      _DetailRow(
                        'موجودی فعلی',
                        '${_number(featured.quantity)} ${featured.unit}',
                      ),
                      _DetailRow('قیمت خرید', _money(featured.purchasePrice)),
                      _DetailRow('قیمت فروش', _money(featured.sellingPrice)),
                      _DetailRow(
                        'سود هر واحد',
                        _money(featured.sellingPrice - featured.purchasePrice),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: widget.onSell,
                              icon: const Icon(Icons.point_of_sale, size: 16),
                              label: const Text('فروش', maxLines: 1),
                              style: FilledButton.styleFrom(
                                minimumSize: const Size.fromHeight(43),
                                backgroundColor: godamGreen,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => widget.onEdit(featured),
                              icon: const Icon(Icons.edit_outlined, size: 16),
                              label: const Text('ویرایش', maxLines: 1),
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size.fromHeight(43),
                                foregroundColor: godamTeal,
                                side: const BorderSide(color: godamBorder),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const PopulatedSectionTitle('فهرست اجناس'),
                if (shown.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('جنس پیدا نشد.', textAlign: TextAlign.center),
                  )
                else
                  ...shown.map(
                    (item) => Card(
                      color: Colors.white,
                      child: ListTile(
                        title: Text(
                          item.name,
                          style: const TextStyle(fontFamily: 'Kalameh'),
                        ),
                        subtitle: Text(
                          '${item.category} · ${_number(item.quantity)} ${item.unit} · ${_money(item.sellingPrice)}',
                        ),
                        onTap: () => widget.onEdit(item),
                        trailing: IconButton(
                          tooltip: 'حذف جنس',
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => widget.onDelete(item),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _number(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toStringAsFixed(2);

  String _money(int cents) => (cents / 100).toStringAsFixed(2);
}

class _DetailRow extends StatelessWidget {
  const _DetailRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 7),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontFamily: 'Kalameh',
              fontSize: 12,
              color: godamMuted,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontFamily: 'Kalameh',
            fontSize: 12,
            color: godamInk,
          ),
        ),
      ],
    ),
  );
}
