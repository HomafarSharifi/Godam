import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'populated_screen_widgets.dart';

class GodamMenuDrawer extends StatelessWidget {
  const GodamMenuDrawer({super.key});

  @override
  Widget build(BuildContext context) => Drawer(
    width: 264,
    backgroundColor: godamCream,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 85),
            SizedBox(
              height: 40,
              child: Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  tooltip: 'بستن منو',
                  onPressed: () => Navigator.pop(context),
                  icon: SvgPicture.asset(
                    'assets/Icons/Menu/close.svg',
                    width: 19,
                    height: 19,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Row(
                children: [
                  Material(
                    color: godamPaleTeal,
                    shape: const CircleBorder(),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/Icons/Menu/profile.svg',
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'گدام',
                          style: TextStyle(
                            fontFamily: 'Kalameh',
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: godamInk,
                          ),
                        ),
                        Text(
                          'مدیریت دکان',
                          style: TextStyle(
                            fontFamily: 'Kalameh',
                            fontSize: 11,
                            color: godamMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _MenuEntry(icon: 'profile.svg', title: 'پروفایل', selected: true),
            _MenuEntry(icon: 'lock.svg', title: 'قفل کردن اپ'),
            _MenuEntry(icon: 'calendar.svg', title: 'تغییر تقویم'),
            _MenuEntry(icon: 'send.svg', title: 'ارسال نظر'),
            _MenuEntry(icon: 'diamonds.svg', title: 'حمایت از سازنده'),
          ],
        ),
      ),
    ),
  );
}

class _MenuEntry extends StatelessWidget {
  const _MenuEntry({
    required this.icon,
    required this.title,
    this.selected = false,
  });
  final String icon;
  final String title;
  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    margin: const EdgeInsets.only(bottom: 6),
    child: Material(
      color: selected ? godamPaleTeal : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        dense: true,
        visualDensity: VisualDensity.compact,
        leading: SvgPicture.asset(
          'assets/Icons/Menu/$icon',
          width: 18,
          height: 18,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontFamily: 'Kalameh',
            fontSize: 12,
            color: selected ? godamTeal : godamInk,
          ),
        ),
        onTap: () {},
      ),
    ),
  );
}
