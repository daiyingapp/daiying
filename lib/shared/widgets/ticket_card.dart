import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_tokens.dart';

/// 票根形状：左右上下的半圆缺口在副券与正文的交界处。
/// 用 ClipPath / PhysicalShape 做裁切，背景自然透出来。
class TicketClipper extends CustomClipper<Path> {
  const TicketClipper({
    this.stubWidth = 82,
    this.notchRadius = 7.5,
    this.cornerRadius = AppRadii.ticket,
  });

  final double stubWidth;
  final double notchRadius;
  final double cornerRadius;

  @override
  Path getClip(Size size) {
    final shape = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(cornerRadius),
        ),
      );
    final topNotch = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(stubWidth, 0), radius: notchRadius),
      );
    final bottomNotch = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(stubWidth, size.height),
          radius: notchRadius,
        ),
      );
    return Path.combine(
      PathOperation.difference,
      Path.combine(PathOperation.difference, shape, topNotch),
      bottomNotch,
    );
  }

  @override
  bool shouldReclip(TicketClipper oldClipper) =>
      oldClipper.stubWidth != stubWidth ||
      oldClipper.notchRadius != notchRadius ||
      oldClipper.cornerRadius != cornerRadius;
}

/// 票根卡片骨架：左侧日期副券，中间内容，右侧可选的缩略海报。
class TicketCard extends StatelessWidget {
  const TicketCard({
    super.key,
    required this.stub,
    required this.body,
    this.trailing,
    this.highlighted = false,
    this.stubWidth = 82,
  });

  final Widget stub;
  final Widget body;
  final Widget? trailing;
  final bool highlighted;
  final double stubWidth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = TicketClipper(stubWidth: stubWidth);

    return PhysicalShape(
      clipper: shape,
      color: palette.surface,
      elevation: highlighted ? 3 : 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.35),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(
            color: highlighted
                ? palette.accent.withValues(alpha: 0.55)
                : palette.line,
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: stubWidth, child: stub),
              Expanded(child: body),
              if (trailing != null)
                Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: Center(child: trailing),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
