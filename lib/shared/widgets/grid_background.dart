import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// 明亮 = 灰绿细网格；暗黑 = 暗房底色 + 暖橙径向光。对应 hybrid mockup 的背景。
class GridBackground extends StatelessWidget {
  const GridBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = context.isDarkMode;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.background,
        gradient: RadialGradient(
          center: isDark ? const Alignment(0.78, -0.9) : const Alignment(0.9, -0.88),
          radius: isDark ? 1.35 : 1.1,
          colors: [
            palette.accent.withValues(alpha: isDark ? 0.16 : 0.06),
            palette.accent.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.58],
        ),
      ),
      child: CustomPaint(
        painter: isDark
            ? null
            : _GridPainter(
                color: palette.ink.withValues(alpha: 0.055),
                spacing: 26,
              ),
        child: child,
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter({required this.color, required this.spacing});

  final Color color;
  final double spacing;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.spacing != spacing;
}
