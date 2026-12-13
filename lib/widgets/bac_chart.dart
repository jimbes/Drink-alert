import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../models/drink.dart';
import '../services/bac_calculator.dart';
import '../theme/besse_theme.dart';

/// Courbe d'alcoolémie : passé en trait plein, projection en trait clair,
/// seuil légal en pointillés, chaque prise marquée sur la courbe.
class BacChart extends StatelessWidget {
  const BacChart({
    super.key,
    required this.curve,
    required this.now,
    required this.limit,
    this.drinks = const [],
  });

  final List<BacPoint> curve;
  final DateTime now;
  final double limit;

  /// Prises à marquer sur la courbe.
  final List<Drink> drinks;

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
          drinks: drinks,
          lineColor: b.accentInk,
          markerBorderColor: b.surfaceCard,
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
    required this.drinks,
    required this.lineColor,
    required this.markerBorderColor,
    required this.fillColor,
    required this.gridColor,
    required this.limitColor,
    required this.labelStyle,
  });

  final List<BacPoint> curve;
  final DateTime now;
  final double limit;
  final List<Drink> drinks;
  final Color lineColor;
  final Color markerBorderColor;
  final Color fillColor;
  final Color gridColor;
  final Color limitColor;
  final TextStyle labelStyle;

  static const _leftPad = 36.0;
  static const _bottomPad = 20.0;
  static const _topPad = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (curve.length < 2) return;
    final plot = Rect.fromLTRB(
        _leftPad, _topPad, size.width - 4, size.height - _bottomPad);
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

    // Prises : point sur la courbe + quantité au-dessus.
    // Les prises trop proches à l'écran sont regroupées.
    final markers = <({double x, double y, double units})>[];
    for (final d in [...drinks]..sort((a, b) => a.time.compareTo(b.time))) {
      if (d.time.isBefore(t0) || d.time.isAfter(t1)) continue;
      final o = at(d.time, _bacAt(d.time));
      if (markers.isNotEmpty && o.dx - markers.last.x < 18) {
        final last = markers.removeLast();
        markers.add((x: last.x, y: last.y, units: last.units + d.units));
      } else {
        markers.add((x: o.dx, y: o.dy, units: d.units));
      }
    }
    // Quantité dans la bande au-dessus du graphique, reliée au point
    // par un trait fin : elle ne chevauche jamais la courbe.
    final guide = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final m in markers) {
      final o = Offset(m.x, m.y);
      canvas.drawLine(Offset(m.x, plot.top - 6), o, guide);
      canvas.drawCircle(o, 5, Paint()..color = markerBorderColor);
      canvas.drawCircle(o, 3.5, Paint()..color = lineColor);
      _label(canvas, '+${_units(m.units)}', Offset(m.x - 14, 0),
          maxWidth: 28, center: true, bold: true);
    }

    // Repère « maintenant ».
    if (!now.isBefore(t0) && !now.isAfter(t1)) {
      final current = curve.lastWhere((p) => !p.time.isAfter(now));
      final o = at(now, current.bac);
      canvas.drawLine(Offset(o.dx, plot.top), Offset(o.dx, plot.bottom),
          Paint()..color = lineColor.withValues(alpha: 0.3));
      canvas.drawCircle(o, 4.5, Paint()..color = lineColor);
    }
  }

  /// Taux interpolé à l'instant [t] à partir des points de la courbe.
  double _bacAt(DateTime t) {
    for (var i = 1; i < curve.length; i++) {
      final a = curve[i - 1];
      final b = curve[i];
      if (!t.isAfter(b.time)) {
        final span = b.time.difference(a.time).inSeconds;
        if (span <= 0) return b.bac;
        final f = (t.difference(a.time).inSeconds / span).clamp(0.0, 1.0);
        return a.bac + (b.bac - a.bac) * f;
      }
    }
    return curve.last.bac;
  }

  static String _units(double u) => u == 0.5
      ? '½'
      : (u == u.roundToDouble()
          ? u.toStringAsFixed(0)
          : u.toStringAsFixed(1).replaceAll('.', ','));

  void _label(Canvas canvas, String text, Offset offset,
      {required double maxWidth, bool center = false, bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: text,
          style: labelStyle.copyWith(
              fontSize: 10,
              color: bold ? lineColor : null,
              fontWeight: bold ? FontWeight.w700 : null)),
      textDirection: TextDirection.ltr,
      textAlign: center ? TextAlign.center : TextAlign.right,
    )..layout(minWidth: maxWidth, maxWidth: maxWidth);
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(_BacChartPainter old) =>
      old.curve != curve ||
      old.now != now ||
      old.limit != limit ||
      old.drinks != drinks;
}
