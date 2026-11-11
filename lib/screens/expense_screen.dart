import 'package:flutter/material.dart';

import '../data/models.dart';
import '../widgets/populated_screen_widgets.dart';
import 'empty_state_page.dart';

class ExpenseScreen extends StatelessWidget {
  const ExpenseScreen({
    super.key,
    required this.expenses,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
  });
  final List<ExpenseRecord> expenses;
  final VoidCallback onAdd;
  final ValueChanged<ExpenseRecord> onEdit;
  final ValueChanged<ExpenseRecord> onDelete;

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return EmptyStatePage(state: EmptyStateKind.expenses, onAction: onAdd);
    }
    final total = expenses.fold<int>(0, (sum, expense) => sum + expense.amount);
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 96,
              padding: const EdgeInsets.fromLTRB(15, 10, 15, 8),
              decoration: BoxDecoration(
                color: const Color(0x26B07A1E),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.receipt_long_outlined,
                        color: Color(0xFFB07A1E),
                        size: 19,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'مجموع مصارف',
                          style: TextStyle(
                            fontFamily: 'Kalameh',
                            fontWeight: FontWeight.w600,
                            color: godamInk,
                          ),
                        ),
                      ),
                      Text(
                        (total / 100).toStringAsFixed(2),
                        style: const TextStyle(
                          fontFamily: 'Kalameh',
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: godamInk,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _ReferenceBar(),
                ],
              ),
            ),
            const SizedBox(height: 21),
            Row(
              children: [
                Expanded(
                  child: PopulatedSectionTitle(
                    'آخرین مصارف',
                    action: 'ثبت مصرف',
                    onAction: onAdd,
                  ),
                ),
                Text(
                  '${expenses.length} ثبت',
                  style: const TextStyle(
                    fontFamily: 'Kalameh',
                    fontSize: 11,
                    color: godamMuted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 35),
            Container(
              height: 304,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: godamPaleTeal,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListView.separated(
                itemCount: expenses.length,
                separatorBuilder: (_, _) => const Divider(
                  height: 9,
                  color: Color(0xFFB9B5A9),
                  thickness: 0.6,
                ),
                itemBuilder: (_, index) {
                  final expense = expenses[index];
                  final color = _colors[index % _colors.length];
                  return InkWell(
                    onTap: () => onEdit(expense),
                    child: SizedBox(
                      height: 58,
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.receipt_long_outlined,
                              size: 17,
                              color: color,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                expense.category,
                                style: const TextStyle(
                                  fontFamily: 'Kalameh',
                                  fontSize: 12,
                                  color: godamInk,
                                ),
                              ),
                              Text(
                                expense.description ?? 'مصرف ثبت‌شده',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontFamily: 'Kalameh',
                                  fontSize: 10,
                                  color: godamMuted,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  (expense.amount / 100).toStringAsFixed(2),
                                  textAlign: TextAlign.left,
                                  style: TextStyle(
                                    fontFamily: 'Kalameh',
                                    fontSize: 14,
                                    color: color,
                                  ),
                                ),
                                Text(
                                  expense.date.substring(0, 10),
                                  textAlign: TextAlign.left,
                                  style: const TextStyle(
                                    fontFamily: 'Kalameh',
                                    fontSize: 10,
                                    color: godamMuted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuButton<String>(
                            tooltip: 'گزینه‌های مصرف',
                            onSelected: (value) => value == 'edit'
                                ? onEdit(expense)
                                : onDelete(expense),
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('ویرایش'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text('حذف'),
                              ),
                            ],
                            child: const Icon(
                              Icons.more_horiz,
                              color: godamTeal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _colors = [
    Color(0xFFB07A1E),
    Color(0xFF008081),
    Color(0xFFFF8D28),
    Color(0xFF00C0E8),
  ];
}

class _ReferenceBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(13),
    child: SizedBox(
      height: 25,
      width: double.infinity,
      child: ColoredBox(
        color: Colors.white,
        child: Align(
          alignment: Alignment.centerRight,
          child: FractionallySizedBox(
            widthFactor: 0.25,
            heightFactor: 1,
            child: ColoredBox(color: godamTeal),
          ),
        ),
      ),
    ),
  );
}
