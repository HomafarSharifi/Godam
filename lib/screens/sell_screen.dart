import 'package:material_ui/material_ui.dart';

import '../widgets/populated_screen_widgets.dart';
import 'empty_state_page.dart';

class SellScreen extends StatelessWidget {
  const SellScreen({
    super.key,
    required this.sales,
    required this.onAdd,
    required this.onDelete,
  });
  final List<Map<String, Object?>> sales;
  final VoidCallback onAdd;
  final ValueChanged<Map<String, Object?>> onDelete;

  @override
  Widget build(BuildContext context) {
    if (sales.isEmpty) {
      return EmptyStatePage(state: EmptyStateKind.sales, onAction: onAdd);
    }
    final total = sales.fold<int>(
      0,
      (sum, sale) => sum + (sale['total'] as int),
    );
    return PopulatedScreenTheme(
      child: Directionality(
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
                  color: godamGreenSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'مجموع فروش',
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
                        const SizedBox(width: 8),
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.point_of_sale,
                            color: godamGreen,
                            size: 19,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: SizedBox(
                        height: 25,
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
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 21),
              Row(
                children: [
                  const Expanded(child: PopulatedSectionTitle('فروش‌های اخیر')),
                  Text(
                    '${sales.length} فروش',
                    style: const TextStyle(
                      fontFamily: 'Kalameh',
                      fontSize: 11,
                      color: godamMuted,
                    ),
                  ),
                  TextButton(
                    onPressed: onAdd,
                    style: TextButton.styleFrom(
                      foregroundColor: godamTeal,
                      textStyle: const TextStyle(fontFamily: 'Kalameh'),
                    ),
                    child: const Text('فروش جدید'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              AnalyticsPanel(
                title: 'آخرین رسیدها',
                height: 304,
                child: Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        itemCount: sales.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 24),
                        itemBuilder: (_, index) {
                          final sale = sales[index];
                          final amount = sale['total'] as int;
                          return SizedBox(
                            height: 48,
                            child: Row(
                              children: [
                                Container(
                                  width: 34,
                                  height: 34,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.receipt_long_outlined,
                                    size: 17,
                                    color: godamGreen,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        (sale['items'] as String?) ??
                                            'رسید فروش · ${sale['line_count']} جنس',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontFamily: 'Kalameh',
                                          fontSize: 12,
                                          color: godamInk,
                                        ),
                                      ),
                                      Text(
                                        (sale['date'] as String).substring(
                                          0,
                                          10,
                                        ),
                                        style: const TextStyle(
                                          fontFamily: 'Kalameh',
                                          fontSize: 10,
                                          color: godamMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  (amount / 100).toStringAsFixed(2),
                                  style: const TextStyle(
                                    fontFamily: 'Kalameh',
                                    fontSize: 12,
                                    color: godamGreen,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'حذف فروش',
                                  onPressed: () => onDelete(sale),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
