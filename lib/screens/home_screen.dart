import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'empty_state_page.dart';
import '../data/godam_repository.dart';
import 'record_form_screen.dart';
import 'record_tab_page.dart';

/// Main shell for the four reference empty states.
/// Tabs are ordered right to left: Home, Inventory, Expenses, Sales.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, this.repository});
  final GodamRepository? repository;

  static const routeName = '/home';
  static const bottomNavigationKey = ValueKey('home-bottom-navigation');

  static ValueKey<String> tabKey(int index) => ValueKey('home-tab-$index');

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _background = Color(0xFFFBFAF6);
  static const _header = Colors.white;
  static const _primary = Color(0xFF008081);
  static const _activeText = Color(0xFF006667);
  static const _pillFill = Color(0xFFE6F5F5);
  static const _pillBorder = Color(0xFF99D6D6);
  static const _kalameh = 'Kalameh';

  static const _tabs = <_TabData>[
    _TabData(
      'خانه',
      'assets/Icons/Navigation bar/Outline_home.svg',
      'assets/Icons/Navigation bar/Filled_home.svg',
    ),
    _TabData(
      'انبار',
      'assets/Icons/Navigation bar/Outline_inventory.svg',
      'assets/Icons/Navigation bar/Filled_inventory.svg',
    ),
    _TabData(
      'مصارف',
      'assets/Icons/Navigation bar/Outline_expense.svg',
      'assets/Icons/Navigation bar/Filled_expense.svg',
    ),
    _TabData(
      'فروش',
      'assets/Icons/Navigation bar/Outline_sell.svg',
      'assets/Icons/Navigation bar/Filled_sell.svg',
    ),
  ];

  int _selectedTab = 0;
  late final GodamRepository _repository;
  final ValueNotifier<int> _dataRevision = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? GodamRepository();
  }

  @override
  void dispose() {
    _dataRevision.dispose();
    super.dispose();
  }

  Future<void> _addItem() async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => RecordFormScreen(
          kind: RecordFormKind.item,
          repository: _repository,
        ),
      ),
    );
    if (saved == true) {
      _dataRevision.value++;
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('با موفقیت ذخیره شد.')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: _header,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          backgroundColor: _background,
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                _buildHeader(),
                Expanded(
                  child: IndexedStack(
                    index: _selectedTab,
                    children: [
                      DashboardPage(
                        repository: _repository,
                        onAddItem: _addItem,
                        revision: _dataRevision,
                      ),
                      RecordTabPage(
                        kind: EmptyStateKind.inventory,
                        repository: _repository,
                        revision: _dataRevision,
                        onChanged: () => _dataRevision.value++,
                      ),
                      RecordTabPage(
                        kind: EmptyStateKind.expenses,
                        repository: _repository,
                        revision: _dataRevision,
                        onChanged: () => _dataRevision.value++,
                      ),
                      RecordTabPage(
                        kind: EmptyStateKind.sales,
                        repository: _repository,
                        revision: _dataRevision,
                        onChanged: () => _dataRevision.value++,
                      ),
                    ],
                  ),
                ),
                _buildBottomNavigation(),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      height: 120,
      color: _header, // White background across the header
      child: Align(
        alignment: const Alignment(0, 0.5),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Row(
            children: [
              _buildMenuMark(),
              const Spacer(),
              _buildNotificationMark(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuMark() {
    return InkWell(
      onTap: () {},
      child: SizedBox(
        width: 40,
        height: 40,
        child: Center(
          child: SvgPicture.asset(
            'assets/Icons/Menu/menu.svg',
            width: 24,
            height: 24,
            fit: BoxFit.contain,
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationMark() {
    return Material(
      color: _pillFill,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: () {},
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: SvgPicture.asset(
              'assets/Icons/Menu/bell.svg',
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return Center(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth < 284
              ? constraints.maxWidth - 32
              : 252.0;

          // Four equal slots occupy the available bar width.
          final slotWidth = width / _tabs.length;

          const activeWidth = 54.0;
          const activeHeight = 48.0;

          final activeLeft =
              width -
              ((_selectedTab + 1) * slotWidth) +
              (slotWidth - activeWidth) / 2;

          return SizedBox(
            key: HomeScreen.bottomNavigationKey,
            width: width,
            height: 56,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: _pillFill,
                borderRadius: BorderRadius.circular(28),
                border: Border.all(color: _pillBorder),
              ),
              child: Stack(
                children: [
                  AnimatedPositioned(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    left: activeLeft,
                    top: (56 - activeHeight) / 2,
                    width: activeWidth,
                    height: activeHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: _pillBorder,
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                  ),

                  // Each tab occupies exactly one equal slot.
                  Row(
                    children: List.generate(
                      _tabs.length,
                      (index) => _buildTab(index, slotWidth),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTab(int index, double slotWidth) {
    final tab = _tabs[index];
    final selected = _selectedTab == index;

    return SizedBox(
      width: slotWidth,
      height: 56,
      child: Semantics(
        key: HomeScreen.tabKey(index),
        button: true,
        selected: selected,
        label: tab.label,
        child: InkWell(
          onTap: () {
            setState(() {
              _selectedTab = index;
            });
          },
          borderRadius: BorderRadius.circular(24),
          child: ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: SvgPicture.asset(
                      selected ? tab.selectedIcon : tab.icon,
                      fit: BoxFit.contain,
                      placeholderBuilder: (_) =>
                          const SizedBox(width: 22, height: 22),
                      errorBuilder: (context, error, stackTrace) {
                        debugPrint(
                          'Failed to load navigation SVG: '
                          '${selected ? tab.selectedIcon : tab.icon}',
                        );
                        debugPrint('$error');

                        return const Icon(
                          Icons.error_outline,
                          size: 20,
                          color: Colors.red,
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tab.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontFamily: _kalameh,
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w300,
                      color: selected ? _activeText : _primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _TabData {
  const _TabData(this.label, this.icon, this.selectedIcon);

  final String label;
  final String icon;
  final String selectedIcon;
}
