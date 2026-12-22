import 'package:material_ui/material_ui.dart';

enum NavIconKind { home, transactions, lists, loans, settings }

enum NavAddIconKind { add, lists, loans }

/// Custom duotone / outline vector icons for the center action button in [FloatingBottomNav].
class NavAddIcon extends StatelessWidget {
  const NavAddIcon({
    super.key,
    required this.kind,
    required this.color,
    this.size = 24,
  });

  final NavAddIconKind kind;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NavAddIconPainter(kind: kind, color: color),
      ),
    );
  }
}

class _NavAddIconPainter extends CustomPainter {
  const _NavAddIconPainter({required this.kind, required this.color});

  final NavAddIconKind kind;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final standalone = kind == NavAddIconKind.add;
    if (!standalone) {
      // Leave a clear gap around the plus on the lower right.
      canvas.save();
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(const Rect.fromLTWH(0, 0, 24, 24))
          ..addOval(Rect.fromCircle(center: const Offset(18, 17), radius: 5.6)),
        doAntiAlias: true,
      );
      final shape = Path();
      if (kind == NavAddIconKind.lists) {
        shape
          ..moveTo(6.5, 7)
          ..lineTo(16.5, 7)
          ..quadraticBezierTo(19, 7, 19.3, 9.5)
          ..lineTo(20.2, 18)
          ..quadraticBezierTo(20.5, 21, 17, 21)
          ..lineTo(6, 21)
          ..quadraticBezierTo(2.5, 21, 2.8, 18)
          ..lineTo(3.7, 9.5)
          ..quadraticBezierTo(4, 7, 6.5, 7)
          ..close();
        canvas.drawPath(
          Path()
            ..moveTo(7.8, 7)
            ..cubicTo(7.8, 1, 15.2, 1, 15.2, 7),
          stroke,
        );
      } else {
        shape.addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(2, 4.5, 21.5, 19.5),
            const Radius.circular(3.8),
          ),
        );
        canvas.drawLine(const Offset(2, 9.5), const Offset(21.5, 9.5), stroke);
        canvas.drawLine(const Offset(6, 15), const Offset(9, 15), stroke);
      }
      canvas.drawPath(shape, Paint()..color = color.withValues(alpha: 0.18));
      canvas.drawPath(shape, stroke);
      canvas.restore();
    }

    final center = standalone ? const Offset(12, 12) : const Offset(18, 17);
    final radius = standalone ? 7.5 : 3.4;
    stroke.strokeWidth = standalone ? 2.7 : 2.1;
    canvas.drawLine(
      center.translate(-radius, 0),
      center.translate(radius, 0),
      stroke,
    );
    canvas.drawLine(
      center.translate(0, -radius),
      center.translate(0, radius),
      stroke,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NavAddIconPainter oldDelegate) =>
      oldDelegate.kind != kind || oldDelegate.color != color;
}

/// Custom duotone / outline vector icons for [FloatingBottomNav] tabs.
class NavIcon extends StatelessWidget {
  const NavIcon({
    super.key,
    required this.kind,
    required this.color,
    required this.isActive,
    this.size = 22,
  });

  final NavIconKind kind;
  final Color color;
  final bool isActive;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (kind == NavIconKind.settings) {
      return Icon(
        isActive ? Icons.settings_rounded : Icons.settings_outlined,
        size: size,
        color: color,
      );
    }
    if (kind == NavIconKind.transactions) {
      return Icon(
        Icons.account_balance_wallet_rounded,
        size: size,
        color: color,
      );
    }
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NavIconPainter(kind: kind, color: color, isActive: isActive),
      ),
    );
  }
}

class _NavIconPainter extends CustomPainter {
  const _NavIconPainter({
    required this.kind,
    required this.color,
    required this.isActive,
  });

  final NavIconKind kind;
  final Color color;
  final bool isActive;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24.0, size.height / 24.0);

    final outline = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()..color = color;
    final body = Path()..fillType = PathFillType.evenOdd;
    final detail = Path();

    switch (kind) {
      case NavIconKind.home:
        body
          ..moveTo(2.8, 10.8)
          ..quadraticBezierTo(2.8, 9.1, 4.2, 8)
          ..lineTo(10, 3.5)
          ..quadraticBezierTo(12, 1.9, 14, 3.5)
          ..lineTo(19.8, 8)
          ..quadraticBezierTo(21.2, 9.1, 21.2, 10.8)
          ..lineTo(21.2, 17.2)
          ..quadraticBezierTo(21.2, 21.2, 17.2, 21.2)
          ..lineTo(6.8, 21.2)
          ..quadraticBezierTo(2.8, 21.2, 2.8, 17.2)
          ..close();
        detail.moveTo(9, 16.5);
        detail.lineTo(15, 16.5);
      case NavIconKind.lists:
        body
          ..moveTo(6.6, 6.8)
          ..lineTo(17.4, 6.8)
          ..quadraticBezierTo(20, 6.8, 20.2, 9.4)
          ..lineTo(21, 17.2)
          ..quadraticBezierTo(21.4, 21.4, 17, 21.4)
          ..lineTo(7, 21.4)
          ..quadraticBezierTo(2.6, 21.4, 3, 17.2)
          ..lineTo(3.8, 9.4)
          ..quadraticBezierTo(4, 6.8, 6.6, 6.8)
          ..close();
        canvas.drawPath(
          Path()
            ..moveTo(8.3, 6.8)
            ..cubicTo(8.3, 0.8, 15.7, 0.8, 15.7, 6.8),
          outline,
        );
        detail
          ..moveTo(8.5, 14)
          ..lineTo(11, 16.4)
          ..lineTo(15.7, 11.6);
      case NavIconKind.loans:
        body.addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTRB(1.9, 4.1, 22.1, 19.9),
            const Radius.circular(4),
          ),
        );
        detail
          ..moveTo(2, 9.4)
          ..lineTo(22, 9.4)
          ..moveTo(6.2, 15)
          ..lineTo(10, 15);
      case NavIconKind.settings || NavIconKind.transactions:
        break;
    }
    if (isActive) {
      // Cut through to the tab background, including in dark mode.
      canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
      canvas.drawPath(body, fill);
      canvas.drawPath(body, outline..strokeWidth = 1.2);
      canvas.drawPath(
        detail,
        outline
          ..strokeWidth = 2.1
          ..blendMode = BlendMode.clear,
      );
      canvas.restore();
    } else {
      canvas.drawPath(body, outline);
      canvas.drawPath(detail, outline);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NavIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.isActive != isActive;
}
