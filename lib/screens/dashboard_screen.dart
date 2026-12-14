import 'package:material_ui/material_ui.dart';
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
    required this.onAddSale,
    required this.onViewActivity,
    this.userName,
  });

  final GodamRepository repository;
  final ValueListenable<int> revision;
  final VoidCallback onAddItem;
  final VoidCallback onAddSale;
  final ValueChanged<String> onViewActivity;
  final String? userName;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<_DashboardData> _data;
  int _range = 0;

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
      0 => DateTime(now.year, now.month, now.day),
      1 => DateTime(now.year, now.month),
      _ => DateTime(now.year, 1, 1),
    };
    final result = await Future.wait([
      widget.repository.summary(from: from),
      widget.repository.dashboardRecentActivity(from: from),
    ]);
    return _DashboardData(
      result[0] as Map<String, int>,
      result[1] as List<Map<String, Object?>>,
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
      final today = DateTime.now();
      final persianDate = _persianDate(today);
      return PopulatedScreenTheme(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: SingleChildScrollView(
            key: const ValueKey('dashboard-populated-scroll'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  // In an RTL vertical Column, `end` is the physical left.
                  // `start` places the greeting and date on the right.
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'سلام${widget.userName?.trim().isNotEmpty == true ? ' ${widget.userName!.trim()}' : ''}',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: 'Kalameh',
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: godamInk,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'امروز ${_weekdays[today.weekday - 1]} ${persianDate.$3} ${_months[persianDate.$2 - 1]}',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontFamily: 'Kalameh',
                        fontSize: 12,
                        fontWeight: FontWeight.w300,
                        color: godamMuted,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 44),
                Row(
                  children: [
                    const Text(
                      'وضعیت کلی',
                      style: TextStyle(
                        fontFamily: 'Kalameh',
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: godamInk,
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilterChips(
                      labels: const ['امروز', 'این ماه', 'امسال'],
                      selected: _range,
                      onSelected: (value) => setState(() {
                        _range = value;
                        _data = _load();
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SummaryTile(
                      value: _money(sales),
                      label: 'فروش',
                      color: godamBlue,
                    ),
                    SummaryTile(
                      value: _money(expenses),
                      label: 'مصارف',
                      color: godamAmber,
                    ),
                    SummaryTile(
                      value: _money(net),
                      label: 'سود خالص',
                      color: godamGreen,
                    ),
                  ],
                ),
                if (data.activities.isNotEmpty) ...[
                  const SizedBox(height: 41),
                  const PopulatedSectionTitle('فعالیت‌های اخیر'),
                  const SizedBox(height: 10),
                  _NetPanel(
                    activities: data.activities,
                    onViewAll: () => widget.onViewActivity(
                      data.activities.first['kind'] as String,
                    ),
                  ),
                  const SizedBox(height: 105),
                ] else
                  // Keep the quick actions near the bottom when the activity
                  // section is omitted, without drawing an empty panel.
                  const SizedBox(height: 292),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: widget.onAddSale,
                          style: FilledButton.styleFrom(
                            backgroundColor: godamTeal,
                            foregroundColor: Colors.white,
                            minimumSize: const Size.fromHeight(44),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('ثبت فروش'),
                        ),
                      ),
                      const SizedBox(width: 20),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: widget.onAddItem,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: godamTeal,
                            side: const BorderSide(color: godamTeal),
                            minimumSize: const Size.fromHeight(44),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('ثبت جنس'),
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
    },
  );

  String _money(int cents) => (cents / 100).toStringAsFixed(0);
}

const _weekdays = [
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
  'شنبه',
  'یکشنبه',
];

const _months = [
  'حمل',
  'ثور',
  'جوزا',
  'سرطان',
  'اسد',
  'سنبله',
  'میزان',
  'عقرب',
  'قوس',
  'جدی',
  'دلو',
  'حوت',
];

// Converts a Gregorian date to the Solar Hijri calendar used in Afghanistan.
(int, int, int) _persianDate(DateTime date) {
  const gregorianMonthDays = [
    0,
    31,
    59,
    90,
    120,
    151,
    181,
    212,
    243,
    273,
    304,
    334,
  ];
  var year = date.year;
  final month = date.month;
  var solarYear = year <= 1600 ? 0 : 979;
  year -= year <= 1600 ? 621 : 1600;
  final adjustedYear = month > 2 ? year + 1 : year;
  var days =
      365 * year +
      (adjustedYear ~/ 4) -
      (adjustedYear ~/ 100) +
      (adjustedYear ~/ 400) +
      gregorianMonthDays[month - 1] +
      date.day -
      1;
  solarYear += 33 * (days ~/ 12053);
  days %= 12053;
  solarYear += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    solarYear += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  final solarMonth = days < 186 ? 1 + days ~/ 31 : 7 + (days - 186) ~/ 30;
  final solarDay = days < 186 ? 1 + days % 31 : 1 + (days - 186) % 30;
  return (solarYear, solarMonth, solarDay);
}

class _DashboardData {
  const _DashboardData(this.totals, this.activities);
  final Map<String, int> totals;
  final List<Map<String, Object?>> activities;
}

class _NetPanel extends StatelessWidget {
  const _NetPanel({required this.activities, required this.onViewAll});
  final List<Map<String, Object?>> activities;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: godamPaleTeal,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var index = 0; index < activities.length; index++) ...[
            if (index > 0)
              const Divider(height: 4, color: godamDivider, thickness: 0.6),
            _activityRow(activities[index]),
          ],
          const SizedBox(height: 2),
          InkWell(
            onTap: onViewAll,
            borderRadius: BorderRadius.circular(11),
            child: Center(
              child: Container(
                width: 79,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF99D6D6),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Text(
                  'مشاهده همه',
                  style: TextStyle(
                    fontFamily: 'Kalameh',
                    fontSize: 9,
                    color: godamInk,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityRow(Map<String, Object?> activity) {
    final isSale = activity['kind'] == 'sale';
    final color = isSale ? godamGreen : godamAmber;
    final date = DateTime.tryParse(activity['date'] as String? ?? '');
    final dateLabel = date == null
        ? ''
        : '${date.year}/${date.month}/${date.day}';

    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              isSale ? Icons.point_of_sale : Icons.receipt_long_outlined,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                activity['label'] as String? ?? '',
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontFamily: 'Kalameh',
                  fontSize: 11,
                  color: godamInk,
                ),
              ),
              Text(
                isSale ? 'رسید فروش' : 'مصرف ثبت‌شده',
                textAlign: TextAlign.start,
                style: const TextStyle(
                  fontFamily: 'Kalameh',
                  fontSize: 9,
                  color: godamMuted,
                ),
              ),
            ],
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ((activity['amount'] as int) / 100).toStringAsFixed(2),
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontFamily: 'Kalameh',
                    fontSize: 12,
                    color: color,
                  ),
                ),
                Text(
                  dateLabel,
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontFamily: 'Kalameh',
                    fontSize: 9,
                    color: godamMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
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
