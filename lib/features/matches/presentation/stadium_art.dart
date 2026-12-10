import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';

class StadiumPitch extends StatelessWidget {
  const StadiumPitch({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: CustomPaint(painter: _PitchPainter(compact: compact)),
  );
}

class _PitchPainter extends CustomPainter {
  const _PitchPainter({required this.compact});

  final bool compact;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = sage.withValues(alpha: compact ? .14 : .08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    if (compact) {
      final right = size.width + 24;
      final top = size.height * .24;
      final field = Rect.fromLTWH(right - 160, top, 160, size.height * .63);
      canvas.drawRect(field, line);
      canvas.drawLine(field.topCenter, field.bottomCenter, line);
      canvas.drawCircle(field.center, 19, line);
      canvas.drawRect(
        Rect.fromCenter(center: field.centerRight, width: 62, height: 49),
        line,
      );
      return;
    }
    final field = Rect.fromLTWH(14, 14, size.width - 28, size.height - 28);
    if (field.isEmpty) return;
    canvas.drawRect(field, line);
    canvas.drawLine(field.centerLeft, field.centerRight, line);
    canvas.drawCircle(field.center, field.shortestSide * .16, line);
    final boxWidth = field.width * .48;
    final boxHeight = field.height * .13;
    canvas.drawRect(
      Rect.fromCenter(
        center: field.topCenter.translate(0, boxHeight / 2),
        width: boxWidth,
        height: boxHeight,
      ),
      line,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: field.bottomCenter.translate(0, -boxHeight / 2),
        width: boxWidth,
        height: boxHeight,
      ),
      line,
    );
  }

  @override
  bool shouldRepaint(covariant _PitchPainter oldDelegate) =>
      compact != oldDelegate.compact;
}

class PitchMark extends StatelessWidget {
  const PitchMark({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(
    width: 34,
    height: 25,
    child: CustomPaint(painter: _MarkPainter()),
  );
}

class _MarkPainter extends CustomPainter {
  const _MarkPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()
      ..color = foliage
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.rotate(-.14);
    canvas.translate(-size.width / 2, -size.height / 2);
    final rect = (Offset.zero & size).deflate(3);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(3)),
      ink,
    );
    canvas.drawLine(rect.topCenter, rect.bottomCenter, ink);
    canvas.drawCircle(rect.center, 5, ink);
    canvas.drawCircle(rect.center, 2, Paint()..color = foliage);
    canvas.drawRect(Rect.fromLTWH(rect.left, 7, 4, 11), ink);
    canvas.drawRect(Rect.fromLTWH(rect.right - 4, 7, 4, 11), ink);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) => false;
}

class EmptyPitchPainter extends CustomPainter {
  const EmptyPitchPainter({this.interrupted = false});

  final bool interrupted;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 148, size.height / 99);
    final ground = Path()
      ..moveTo(31, 41)
      ..lineTo(115, 41)
      ..lineTo(143, 91)
      ..lineTo(5, 91)
      ..close();
    canvas.drawPath(ground, Paint()..color = mist);
    final line = Paint()
      ..color = foliage
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(ground, line);
    canvas.drawLine(const Offset(18, 70), const Offset(131, 70), line);
    final goal = Path()
      ..moveTo(51, 55)
      ..lineTo(51, 17)
      ..lineTo(102, 17)
      ..lineTo(102, 55);
    final side = Path()
      ..moveTo(102, 17)
      ..lineTo(112, 26)
      ..lineTo(112, 55)
      ..lineTo(51, 55);
    canvas.drawPath(
      side,
      Paint()
        ..color = foliage.withValues(alpha: .45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
    canvas.drawPath(goal, line..strokeWidth = 2.6);
    for (var x = 59.0; x < 100; x += 9) {
      canvas.drawLine(
        Offset(x, 24),
        Offset(x, 54),
        Paint()..color = foliage.withValues(alpha: .3),
      );
    }
    const ball = Offset(84, 76);
    canvas.drawCircle(ball, 7, Paint()..color = sage);
    canvas.drawCircle(ball, 7, line..strokeWidth = 1.5);
    canvas.drawCircle(ball, 2.5, Paint()..color = forest);
    if (interrupted) {
      final marker = Path()
        ..moveTo(110, 13)
        ..lineTo(137, 13)
        ..lineTo(137, 32)
        ..lineTo(117, 32)
        ..lineTo(110, 38)
        ..close();
      canvas.drawPath(marker, Paint()..color = field);
      canvas.drawPath(marker, line);
      canvas.drawLine(const Offset(123, 18), const Offset(123, 24), line);
      canvas.drawCircle(const Offset(123, 28), 1.1, Paint()..color = forest);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant EmptyPitchPainter oldDelegate) =>
      interrupted != oldDelegate.interrupted;
}

class TicketPerforation extends CustomPainter {
  const TicketPerforation();

  @override
  void paint(Canvas canvas, Size size) {
    final middle = size.height / 2;
    final cut = Paint()..color = ivory;
    canvas.drawCircle(Offset(0, middle), 7, cut);
    canvas.drawCircle(Offset(size.width, middle), 7, cut);
    final dash = Paint()
      ..color = sage.withValues(alpha: .52)
      ..strokeWidth = 1;
    for (var x = 13.0; x + 4 < size.width - 13; x += 8) {
      canvas.drawLine(Offset(x, middle), Offset(x + 4, middle), dash);
    }
  }

  @override
  bool shouldRepaint(covariant TicketPerforation oldDelegate) => false;
}
