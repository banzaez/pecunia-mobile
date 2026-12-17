import 'package:material_ui/material_ui.dart';

enum NavIconKind { transactions, lists, loans, profile }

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
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final softFill = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.fill;

    switch (kind) {
      case NavAddIconKind.add:
        final plusStroke = Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.65
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          const Offset(12, 8.2),
          const Offset(12, 15.8),
          plusStroke,
        );
        canvas.drawLine(
          const Offset(8.2, 12),
          const Offset(15.8, 12),
          plusStroke,
        );
      case NavAddIconKind.lists:
        final bag = Path()
          ..moveTo(5.4, 8.2)
          ..lineTo(18.6, 8.2)
          ..quadraticBezierTo(19.9, 8.2, 20.1, 9.6)
          ..lineTo(20.7, 18.2)
          ..quadraticBezierTo(20.9, 20.5, 18.5, 20.5)
          ..lineTo(5.5, 20.5)
          ..quadraticBezierTo(3.1, 20.5, 3.3, 18.2)
          ..lineTo(3.9, 9.6)
          ..quadraticBezierTo(4.1, 8.2, 5.4, 8.2)
          ..close();
        canvas.drawPath(bag, softFill);
        canvas.drawPath(bag, stroke);
        final handle = Path()
          ..moveTo(8.6, 8.2)
          ..lineTo(8.6, 6.8)
          ..arcToPoint(
            const Offset(15.4, 6.8),
            radius: const Radius.circular(3.4),
          )
          ..lineTo(15.4, 8.2);
        canvas.drawPath(handle, stroke);
        canvas.drawLine(const Offset(12, 11.7), const Offset(12, 17.1), stroke);
        canvas.drawLine(
          const Offset(9.3, 14.4),
          const Offset(14.7, 14.4),
          stroke,
        );
      case NavAddIconKind.loans:
        final backCard = Path()
          ..moveTo(5.8, 6.4)
          ..lineTo(5.8, 5.2)
          ..quadraticBezierTo(5.8, 3.7, 7.3, 3.7)
          ..lineTo(17.7, 3.7)
          ..quadraticBezierTo(19.2, 3.7, 19.2, 5.2)
          ..lineTo(19.2, 6.4);
        canvas.drawPath(backCard, stroke);
        final card = RRect.fromRectAndRadius(
          const Rect.fromLTWH(3.2, 6.6, 17.6, 13.6),
          const Radius.circular(3.6),
        );
        canvas.drawRRect(card, softFill);
        canvas.drawRRect(card, stroke);
        canvas.drawLine(const Offset(12, 10.6), const Offset(12, 16.2), stroke);
        canvas.drawLine(
          const Offset(9.2, 13.4),
          const Offset(14.8, 13.4),
          stroke,
        );
    }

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

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.85
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final softFill = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.fill;

    final solidFill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (kind) {
      case NavIconKind.transactions:
        _paintTransactions(canvas, stroke, softFill, solidFill);
      case NavIconKind.lists:
        _paintLists(canvas, stroke, softFill, solidFill);
      case NavIconKind.loans:
        _paintLoans(canvas, stroke, softFill, solidFill);
      case NavIconKind.profile:
        _paintProfile(canvas, stroke, softFill, solidFill);
    }

    canvas.restore();
  }

  void _paintTransactions(
    Canvas canvas,
    Paint stroke,
    Paint softFill,
    Paint solidFill,
  ) {
    // Top peeking card/tab for vertical balance (y: 3.6 -> 20.4)
    final topCard = Path()
      ..moveTo(6.2, 6.2)
      ..lineTo(6.2, 5.2)
      ..quadraticBezierTo(6.2, 3.6, 7.8, 3.6)
      ..lineTo(17.4, 3.6)
      ..quadraticBezierTo(19.0, 3.6, 19.0, 5.2)
      ..lineTo(19.0, 6.2);
    canvas.drawPath(topCard, stroke);

    // Main wallet body
    final body = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3.0, 6.4, 18.0, 14.0),
      const Radius.circular(3.8),
    );
    if (isActive) {
      canvas.drawRRect(body, softFill);
    }
    canvas.drawRRect(body, stroke);

    // Clasp / card slot on right
    final clasp = RRect.fromRectAndRadius(
      const Rect.fromLTWH(13.8, 10.9, 7.2, 5.0),
      const Radius.circular(2.2),
    );
    if (isActive) {
      canvas.drawRRect(clasp, softFill);
    }
    canvas.drawRRect(clasp, stroke);

    // Coin dot inside clasp
    canvas.drawCircle(const Offset(16.4, 13.4), 1.05, solidFill);

    // Transaction lines on the left
    canvas.drawLine(const Offset(6.2, 11.2), const Offset(10.6, 11.2), stroke);
    canvas.drawLine(const Offset(6.2, 15.2), const Offset(9.4, 15.2), stroke);
  }

  void _paintLists(
    Canvas canvas,
    Paint stroke,
    Paint softFill,
    Paint solidFill,
  ) {
    // Shopping tote / list bag with balanced vertical height (y: 3.3 -> 20.6)
    final bag = Path()
      ..moveTo(5.2, 8.2)
      ..lineTo(18.8, 8.2)
      ..quadraticBezierTo(20.1, 8.2, 20.3, 9.6)
      ..lineTo(20.9, 18.2)
      ..quadraticBezierTo(21.1, 20.6, 18.7, 20.6)
      ..lineTo(5.3, 20.6)
      ..quadraticBezierTo(2.9, 20.6, 3.1, 18.2)
      ..lineTo(3.7, 9.6)
      ..quadraticBezierTo(3.9, 8.2, 5.2, 8.2)
      ..close();

    if (isActive) {
      canvas.drawPath(bag, softFill);
    }
    canvas.drawPath(bag, stroke);

    // Bag handle
    final handle = Path()
      ..moveTo(8.5, 8.2)
      ..lineTo(8.5, 6.8)
      ..arcToPoint(const Offset(15.5, 6.8), radius: const Radius.circular(3.5))
      ..lineTo(15.5, 8.2);
    canvas.drawPath(handle, stroke);

    // Clean checkmark inside the bag
    final check = Path()
      ..moveTo(8.6, 14.3)
      ..lineTo(10.9, 16.6)
      ..lineTo(15.6, 11.9);
    canvas.drawPath(check, stroke);
  }

  void _paintLoans(
    Canvas canvas,
    Paint stroke,
    Paint softFill,
    Paint solidFill,
  ) {
    // Stacked card silhouette for balanced vertical height (y: 3.6 -> 20.4)
    final backCard = Path()
      ..moveTo(5.6, 6.4)
      ..lineTo(5.6, 5.2)
      ..quadraticBezierTo(5.6, 3.6, 7.2, 3.6)
      ..lineTo(17.8, 3.6)
      ..quadraticBezierTo(19.4, 3.6, 19.4, 5.2)
      ..lineTo(19.4, 6.4);
    canvas.drawPath(backCard, stroke);

    final card = RRect.fromRectAndRadius(
      const Rect.fromLTWH(3.0, 6.6, 18.0, 13.8),
      const Radius.circular(3.8),
    );
    if (isActive) {
      canvas.drawRRect(card, softFill);
    }
    canvas.drawRRect(card, stroke);

    // Card stripe
    canvas.drawLine(const Offset(3.0, 10.6), const Offset(21.0, 10.6), stroke);

    // Percent / rate symbol inside lower card area
    canvas.drawLine(const Offset(14.3, 17.2), const Offset(17.7, 13.6), stroke);
    canvas.drawCircle(const Offset(14.4, 13.9), 0.9, solidFill);
    canvas.drawCircle(const Offset(17.6, 16.9), 0.9, solidFill);

    // Small card chip on left
    canvas.drawLine(const Offset(6.2, 15.6), const Offset(10.0, 15.6), stroke);
  }

  void _paintProfile(
    Canvas canvas,
    Paint stroke,
    Paint softFill,
    Paint solidFill,
  ) {
    const headCenter = Offset(12.0, 7.5);
    if (isActive) {
      canvas.drawCircle(headCenter, 3.6, softFill);
    }
    canvas.drawCircle(headCenter, 3.6, stroke);

    final shoulders = Path()
      ..moveTo(4.8, 20.3)
      ..quadraticBezierTo(5.3, 14.5, 12.0, 14.5)
      ..quadraticBezierTo(18.7, 14.5, 19.2, 20.3);
    if (isActive) {
      final filledShoulders = Path.from(shoulders)..close();
      canvas.drawPath(filledShoulders, softFill);
    }
    canvas.drawPath(shoulders, stroke);
  }

  @override
  bool shouldRepaint(_NavIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.isActive != isActive;
}
