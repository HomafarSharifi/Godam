import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

const godamHeaderWhite = Colors.white;
const godamNavBackground = Color(0xFFFBFAF6);
const godamNavTeal = Color(0xFF008081);
const godamNavActiveText = Color(0xFF006667);
const godamNavPillFill = Color(0xFFE6F5F5);
const godamNavPillBorder = Color(0xFF99D6D6);

class HomeShellHeader extends StatelessWidget {
  const HomeShellHeader({super.key, required this.onMenu});
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) => Container(
    height: 120,
    color: godamHeaderWhite,
    alignment: const Alignment(0, 0.5),
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(
      children: [
        InkWell(
          onTap: onMenu,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Center(
              child: SvgPicture.asset(
                'assets/Icons/Menu/menu.svg',
                width: 24,
                height: 24,
              ),
            ),
          ),
        ),
        const Spacer(),
        Material(
          color: const Color(0xFFE6F5F5),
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
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class HomeShellNavigation extends StatelessWidget {
  const HomeShellNavigation({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.navigationKey,
    required this.tabKeyBuilder,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Key navigationKey;
  final ValueKey<String> Function(int) tabKeyBuilder;

  static const _tabs = <_NavigationTab>[
    _NavigationTab(
      'خانه',
      'assets/Icons/Navigation bar/Outline_home.svg',
      'assets/Icons/Navigation bar/Filled_home.svg',
    ),
    _NavigationTab(
      'انبار',
      'assets/Icons/Navigation bar/Outline_inventory.svg',
      'assets/Icons/Navigation bar/Filled_inventory.svg',
    ),
    _NavigationTab(
      'مصارف',
      'assets/Icons/Navigation bar/Outline_expense.svg',
      'assets/Icons/Navigation bar/Filled_expense.svg',
    ),
    _NavigationTab(
      'فروش',
      'assets/Icons/Navigation bar/Outline_sell.svg',
      'assets/Icons/Navigation bar/Filled_sell.svg',
    ),
  ];

  @override
  Widget build(BuildContext context) => Center(
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth < 284
            ? constraints.maxWidth - 32
            : 252.0;
        final slotWidth = width / _tabs.length;
        const activeWidth = 64.0;
        const activeHeight = 48.0;
        final activeLeft =
            width -
            ((selectedIndex + 1) * slotWidth) +
            (slotWidth - activeWidth) / 2;
        return SizedBox(
          key: navigationKey,
          width: width,
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: godamNavPillFill,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: godamNavPillBorder),
            ),
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  left: activeLeft,
                  top: 4,
                  width: activeWidth,
                  height: activeHeight,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: godamNavPillBorder,
                      borderRadius: BorderRadius.circular(24),
                    ),
                  ),
                ),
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

  Widget _buildTab(int index, double slotWidth) {
    final tab = _tabs[index];
    final selected = selectedIndex == index;
    return SizedBox(
      width: slotWidth,
      height: 56,
      child: Semantics(
        key: tabKeyBuilder(index),
        button: true,
        selected: selected,
        label: tab.label,
        child: InkWell(
          onTap: () => onSelected(index),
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
                      selected ? tab.selectedAsset : tab.asset,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tab.label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.clip,
                    style: TextStyle(
                      fontFamily: 'Kalameh',
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w300,
                      color: selected ? godamNavActiveText : godamNavTeal,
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

class _NavigationTab {
  const _NavigationTab(this.label, this.asset, this.selectedAsset);
  final String label;
  final String asset;
  final String selectedAsset;
}

SystemUiOverlayStyle godamHomeSystemUiStyle() => const SystemUiOverlayStyle(
  statusBarColor: godamHeaderWhite,
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: godamNavBackground,
  systemNavigationBarIconBrightness: Brightness.dark,
);
