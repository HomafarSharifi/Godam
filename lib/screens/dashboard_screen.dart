import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

import '../data/godam_repository.dart';
import '../screens/empty_state_page.dart';
import '../widgets/populated_screen_widgets.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.repository,
    required this.revision,
    required this.onAddItem,
  });

  final GodamRepository repository;
  final ValueListenable<int> revision;
  final VoidCallback onAddItem;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<_DashboardData> _data;
  int _range = 2;
  int _chartType = 0;

  @override
  void initState() {
    super.initState();
    _data = _load();
    widget.revision.addListener(_refresh);
  }

  @override
  void dispose() {
    widget.revision.removeListener(_refresh);
    super.dispose();
  }

  Future<_DashboardData> _load() async {
    final now = DateTime.now();
    final from = switch (_range) {
      0 => DateTime(now.year, 1, 1),
      1 => DateTime(now.year, now.month),
      _ => DateTime(now.year, now.month, now.day),
    };
    final result = await Future.wait([
      widget.repository.summary(from: from),
      widget.repository.dashboardBreakdowns(from: from),
      widget.repository.dashboardRecentActivity(),
    ]);
    return _DashboardData(
      result[0] as Map<String, int>,
      result[1] as Map<String, List<Map<String, Object?>>>,
      result[2] as List<Map<String, Object?>>,
    );
  }

  void _refresh() => setState(() => _data = _load());

  @override
  Widget build(BuildContext context) => FutureBuilder<_DashboardData>(
    future: _data,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return _Failure(onRetry: _refresh);
      }
      if (!snapshot.hasData) {
        return const Center(child: CircularProgressIndicator(color: godamTeal));
      }
      final data = snapshot.data!;
      final totals = data.totals;
      if (totals['items'] == 0 &&
          totals['expenses'] == 0 &&
          totals['sales'] == 0) {
        return EmptyStatePage(
          state: EmptyStateKind.home,
          onAction: widget.onAddItem,
        );
      }
      final sales = totals['sales']!;
      final expenses = totals['expenses']!;
      final net = sales - expenses;
      return Directionality(
        textDirection: TextDirection.rtl,
        child: SingleChildScrollView(
          key: const ValueKey('dashboard-populated-scroll'),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text(
                    'سلام',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      fontFamily: 'Kalameh',
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: godamInk,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'امروز، ${DateTime.now().year}/${DateTime.now().month}/${DateTime.now().day}',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      fontFamily: 'Kalameh',
                      fontSize: 11,
                      color: godamMuted,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 29),
              Align(
                alignment: Alignment.centerRight,
                child: FilterChips(
                  labels: const ['امسال', 'این ماه', 'امروز'],
                  selected: _range,
                  onSelected: (value) => setState(() {
                    _range = value;
                    _data = _load();
                  }),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SummaryTile(
                    value: _money(sales),
                    label: 'فروش',
                    color: const Color(0xFF1C8B5C),
                  ),
                  SummaryTile(
                    value: _money(expenses),
                    label: 'مصارف',
                    color: const Color(0xFFB07A1E),
                  ),
                  SummaryTile(
                    value: _money(net),
                    label: 'سود خالص',
                    color: const Color(0xFF2E75B6),
                  ),
                ],
              ),
              const SizedBox(height: 37),
              Row(
                children: [
                  Expanded(
                    child: PopulatedSectionTitle(
                      _chartType == 0 ? 'پرفروش‌ترین محصولات' : 'بیشترین مصارف',
                    ),
                  ),
                  FilterChips(
                    labels: const ['فروش', 'مصارف'],
                    selected: _chartType,
                    onSelected: (value) => setState(() => _chartType = value),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                height: 276,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: godamPaleTeal,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: _RingGrid(
                  rows:
                      data.breakdowns[_chartType == 0 ? 'sales' : 'expenses']!,
                ),
              ),
              const SizedBox(height: 46),
              const PopulatedSectionTitle('فعالیت‌های اخیر'),
              const SizedBox(height: 12),
              _NetPanel(activities: data.activities),
            ],
          ),
        ),
      );
    },
  );

  String _money(int cents) => (cents / 100).toStringAsFixed(0);
}

class _DashboardData {
  const _DashboardData(this.totals, this.breakdowns, this.activities);
  final Map<String, int> totals;
  final Map<String, List<Map<String, Object?>>> breakdowns;
  final List<Map<String, Object?>> activities;
}

class _RingGrid extends StatelessWidget {
  const _RingGrid({required this.rows});
  final List<Map<String, Object?>> rows;

  @override
  Widget build(BuildContext context) {
    final total = rows.fold<int>(0, (sum, row) => sum + (row['amount'] as int));
    final rings = List.generate(6, (index) {
      final source = index < rows.length ? rows[index] : null;
      final amount = source == null ? 0 : source['amount'] as int;
      final share = total == 0 ? 0.0 : amount / total;
      final label = source == null ? 'ثبت نشده' : source['label'] as String;
      return PercentageRing(value: share, label: label);
    });
    return GridView.count(
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 3,
      mainAxisSpacing: 8,
      crossAxisSpacing: 4,
      childAspectRatio: 1.16,
      children: rings,
    );
  }
}

class _NetPanel extends StatelessWidget {
  const _NetPanel({required this.activities});
  final List<Map<String, Object?>> activities;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 136,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: godamPaleTeal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: activities.length,
        separatorBuilder: (_, _) =>
            const Divider(height: 8, color: Color(0xFFB9B5A9), thickness: 0.6),
        itemBuilder: (context, index) {
          final activity = activities[index];
          final isSale = activity['kind'] == 'sale';
          final color = isSale
              ? const Color(0xFF1C8B5C)
              : const Color(0xFFB07A1E);
          final date = DateTime.tryParse(activity['date'] as String? ?? '');
          final dateLabel = date == null
              ? ''
              : '${date.year}/${date.month}/${date.day}';
          return SizedBox(
            height: 48,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ((activity['amount'] as int) / 100).toStringAsFixed(2),
                        style: TextStyle(
                          fontFamily: 'Kalameh',
                          fontSize: 12,
                          color: color,
                        ),
                      ),
                      Text(
                        dateLabel,
                        style: const TextStyle(
                          fontFamily: 'Kalameh',
                          fontSize: 9,
                          color: godamMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      activity['label'] as String? ?? '',
                      style: const TextStyle(
                        fontFamily: 'Kalameh',
                        fontSize: 11,
                        color: godamInk,
                      ),
                    ),
                    Text(
                      isSale ? 'رسید فروش' : 'مصرف ثبت‌شده',
                      style: const TextStyle(
                        fontFamily: 'Kalameh',
                        fontSize: 9,
                        color: godamMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 10),
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isSale ? Icons.point_of_sale : Icons.receipt_long_outlined,
                    color: color,
                    size: 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Failure extends StatelessWidget {
  const _Failure({required this.onRetry});
  final VoidCallback onRetry;
  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Text('بارگذاری گزارش انجام نشد. دوباره تلاش کنید.'),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('تلاش دوباره')),
      ],
    ),
  );
}
