import 'dart:math' as math;

import 'package:flutter/material.dart';

const godamCream = Color(0xFFFBFAF6);
const godamTeal = Color(0xFF008081);
const godamPaleTeal = Color(0xFFE6F5F5);
const godamBorder = Color(0xFFE2E0D8);
const godamInk = Color(0xFF1C1A15);
const godamMuted = Color(0xFF645F50);

class PopulatedSectionTitle extends StatelessWidget {
  const PopulatedSectionTitle(
    this.title, {
    super.key,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(
            fontFamily: 'Kalameh',
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: godamInk,
          ),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 32),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            foregroundColor: godamTeal,
          ),
          child: Text(
            action!,
            style: const TextStyle(fontFamily: 'Kalameh', color: godamTeal),
          ),
        ),
    ],
  );
}

class SummaryTile extends StatelessWidget {
  const SummaryTile({
    super.key,
    required this.value,
    required this.label,
    required this.color,
    this.width = 112,
    this.height = 75,
    this.foreground = Colors.white,
  });

  final String value;
  final String label;
  final Color color;
  final double width;
  final double height;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    padding: EdgeInsets.symmetric(
      horizontal: 10,
      vertical: height < 75 ? 4 : 8,
    ),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(8),
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            maxLines: 1,
            style: TextStyle(
              fontFamily: 'Kalameh',
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: 'Kalameh',
            fontSize: 11,
            color: foreground,
          ),
        ),
      ],
    ),
  );
}

class FilterChips extends StatelessWidget {
  const FilterChips({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: godamPaleTeal,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < labels.length; i++)
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => onSelected(i),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: selected == i ? godamTeal : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(
                labels[i],
                style: TextStyle(
                  fontFamily: 'Kalameh',
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected == i ? Colors.white : godamTeal,
                ),
              ),
            ),
          ),
      ],
    ),
  );
}

class AnalyticsPanel extends StatelessWidget {
  const AnalyticsPanel({
    super.key,
    required this.title,
    required this.child,
    this.height = 276,
    this.trailing,
  });

  final String title;
  final Widget child;
  final double height;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
    decoration: BoxDecoration(
      color: godamPaleTeal,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Kalameh',
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: godamInk,
                ),
              ),
            ),
            trailing ?? const SizedBox.shrink(),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(child: child),
      ],
    ),
  );
}

class PercentageRing extends StatelessWidget {
  const PercentageRing({
    super.key,
    required this.value,
    required this.label,
    this.radius = 36,
    this.color = godamTeal,
  });

  final double value;
  final String label;
  final double radius;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(
        width: radius * 2,
        height: radius * 2,
        child: CustomPaint(
          painter: _RingPainter(value: value.clamp(0, 1), color: color),
          child: Center(
            child: Text(
              '${(value * 100).round()}%',
              style: const TextStyle(
                fontFamily: 'Kalameh',
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: godamInk,
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: 4),
      SizedBox(
        width: radius * 2 + 12,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: 'Kalameh',
            fontSize: 10,
            color: godamMuted,
          ),
        ),
      ),
    ],
  );
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.value, required this.color});
  final double value;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final base = Paint()
      ..color = const Color(0xFFE2E0D8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    final progress = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect.deflate(4), -math.pi / 2, math.pi * 2, false, base);
    if (value > 0) {
      canvas.drawArc(
        rect.deflate(4),
        -math.pi / 2,
        math.pi * 2 * value,
        false,
        progress,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      value != oldDelegate.value || color != oldDelegate.color;
}
