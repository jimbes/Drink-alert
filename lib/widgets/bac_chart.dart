import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../services/bac_calculator.dart';
import '../theme/besse_theme.dart';

/// Courbe d'alcoolémie : passé en trait plein, projection en trait clair,
/// seuil légal en pointillés.
class BacChart extends StatelessWidget {
  const BacChart({
    super.key,
    required this.curve,
    required this.now,
    required this.limit,
  });

  final List<BacPoint> curve;
  final DateTime now;
  final double limit;

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    return SizedBox(
      height: 180,
      child: CustomPaint(
        size: Size.infinite,
        painter: _BacChartPainter(
          curve: curve,
          now: now,
          limit: limit,
          lineColor: b.accentInk,
          fillColor: b.accentSoft,
          gridColor: b.borderSubtle,
          limitColor: b.warning,
          labelStyle: Theme.of(context).textTheme.bodySmall!,
        ),
      ),
    );
  }
}

class _BacChartPainter extends CustomPainter {
  _BacChartPainter({
    required this.curve,
    required this.now,
    required this.limit,
    required this.lineColor,
    required this.fillColor,
    required this.gridColor,
    required this.limitColor,
    required this.labelStyle,
  });

  final List<BacPoint> curve;
  final DateTime now;
  final double limit;
  final Color lineColor;
  final Color fillColor;
  final Color gridColor;
  final Color limitColor;
  final TextStyle labelStyle;

  static const _leftPad = 36.0;
  static const _bottomPad = 20.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (curve.length < 2) return;
    final plot =
        Rect.fromLTRB(_leftPad, 6, size.width - 4, size.height - _bottomPad);
    final t0 = curve.first.time;
    final t1 = curve.last.time;
    final spanMin = math.max(60, t1.difference(t0).inMinutes).toDouble();
    final maxBac = curve.map((p) => p.bac).fold<double>(limit, math.max);
    final yMax = (maxBac * 1.15 * 10).ceil() / 10;

    Offset at(DateTime t, double bac) => Offset(
          plot.left + t.difference(t0).inMinutes / spanMin * plot.width,
          plot.bottom - bac / yMax * plot.height,
        );

    // Grille horizontale + libellés.
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final step = yMax <= 0.6 ? 0.1 : (yMax <= 1.5 ? 0.25 : 0.5);
    for (double v = 0; v <= yMax + 1e-9; v += step) {
      final y = at(t0, v).dy;
      canvas.drawLine(Offset(plot.left, y), Offset(plot.right, y), grid);
      _label(
          canvas, v.toStringAsFixed(2).replaceAll('.', ','), Offset(0, y - 7),
          maxWidth: _leftPad - 4);
    }

    // Graduations horaires.
    final firstHour = DateTime(t0.year, t0.month, t0.day, t0.hour + 1);
    final hourStep = spanMin > 8 * 60 ? 2 : 1;
    for (var h = firstHour;
        !h.isAfter(t0.add(Duration(minutes: spanMin.toInt())));
        h = h.add(Duration(hours: hourStep))) {
      final x = at(h, 0).dx;
      _label(canvas, DateFormat.Hm('fr_FR').format(h),
          Offset(x - 16, plot.bottom + 4),
          maxWidth: 32, center: true);
    }

    // Seuil légal.
    final ly = at(t0, limit).dy;
    final dash = Paint()
      ..color = limitColor
      ..strokeWidth = 1.5;
    for (double x = plot.left; x < plot.right; x += 8) {
      canvas.drawLine(
          Offset(x, ly), Offset(math.min(x + 4, plot.right), ly), dash);
    }

    // Courbe : passé / futur.
    final past = Path();
    final future = Path();
    var pastStarted = false;
    var futureStarted = false;
    for (final p in curve) {
      final o = at(p.time, p.bac);
      if (!p.time.isAfter(now)) {
        pastStarted ? past.lineTo(o.dx, o.dy) : past.moveTo(o.dx, o.dy);
        pastStarted = true;
      }
      if (!p.time.isBefore(now)) {
        futureStarted ? future.lineTo(o.dx, o.dy) : future.moveTo(o.dx, o.dy);
        futureStarted = true;
      }
    }

    if (pastStarted) {
      final pastPoints = curve.where((p) => !p.time.isAfter(now)).toList();
      final fill = Path.from(past)
        ..lineTo(at(pastPoints.last.time, 0).dx, plot.bottom)
        ..lineTo(at(pastPoints.first.time, 0).dx, plot.bottom)
        ..close();
      canvas.drawPath(fill, Paint()..color = fillColor);
    }

    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(past, stroke..color = lineColor);
    canvas.drawPath(future, stroke..color = lineColor.withValues(alpha: 0.4));

    // Repère « maintenant ».
    if (!now.isBefore(t0) && !now.isAfter(t1)) {
      final current = curve.lastWhere((p) => !p.time.isAfter(now));
      final o = at(now, current.bac);
      canvas.drawLine(Offset(o.dx, plot.top), Offset(o.dx, plot.bottom),
          Paint()..color = lineColor.withValues(alpha: 0.3));
      canvas.drawCircle(o, 4.5, Paint()..color = lineColor);
    }
  }

  void _label(Canvas canvas, String text, Offset offset,
      {required double maxWidth, bool center = false}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: labelStyle.copyWith(fontSize: 10)),
      textDirection: TextDirection.ltr,
      textAlign: center ? TextAlign.center : TextAlign.right,
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(_BacChartPainter old) =>
      old.curve != curve || old.now != now || old.limit != limit;
}
