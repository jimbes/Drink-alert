import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../models/drink.dart';
import '../models/meal.dart';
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
    this.upperCurve = const [],
    this.drinks = const [],
    this.meals = const [],
  });

  final List<BacPoint> curve;

  /// Haut de la fourchette, dessiné en zone claire derrière la courbe.
  final List<BacPoint> upperCurve;
  final DateTime now;
  final double limit;

  /// Prises à marquer sur la courbe.
  final List<Drink> drinks;

  /// Repas, marqués par une icône sous la bande des quantités.
  final List<Meal> meals;

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    return SizedBox(
      height: 180,
      child: CustomPaint(
        size: Size.infinite,
        painter: _BacChartPainter(
          curve: curve,
          upperCurve: upperCurve,
          now: now,
          limit: limit,
          drinks: drinks,
          meals: meals,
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
    required this.upperCurve,
    required this.now,
    required this.limit,
    required this.drinks,
    required this.meals,
    required this.lineColor,
    required this.markerBorderColor,
    required this.fillColor,
    required this.gridColor,
    required this.limitColor,
    required this.labelStyle,
  });

  final List<BacPoint> curve;
  final List<BacPoint> upperCurve;
  final DateTime now;
  final double limit;
  final List<Drink> drinks;
  final List<Meal> meals;
  final Color lineColor;
  final Color markerBorderColor;
  final Color fillColor;
  final Color gridColor;
  final Color limitColor;
  final TextStyle labelStyle;

  static const _leftPad = 36.0;
  static const _bottomPad = 38.0;
  static const _topPad = 34.0;

  @override
  void paint(Canvas canvas, Size size) {
    if (curve.length < 2) return;
    final plot = Rect.fromLTRB(
        _leftPad, _topPad, size.width - 4, size.height - _bottomPad);
    final t0 = curve.first.time;
    final t1 = curve.last.time;
    // Le haut de la fourchette commence au même instant et peut finir
    // plus tard : l'axe va jusqu'à son retour à 0.
    final upper = upperCurve.where((p) => !p.time.isBefore(t0)).toList();
    final tEnd =
        upper.isNotEmpty && upper.last.time.isAfter(t1) ? upper.last.time : t1;
    final spanMin = math.max(60, tEnd.difference(t0).inMinutes).toDouble();
    final maxBac =
        [...curve, ...upper].map((p) => p.bac).fold<double>(limit, math.max);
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

    // Fourchette : zone claire jusqu'au scénario haut.
    if (upper.length >= 2) {
      final top = Path();
      for (var i = 0; i < upper.length; i++) {
        final o = at(upper[i].time, upper[i].bac);
        i == 0 ? top.moveTo(o.dx, o.dy) : top.lineTo(o.dx, o.dy);
      }
      final area = Path.from(top)
        ..lineTo(at(upper.last.time, 0).dx, plot.bottom)
        ..lineTo(at(upper.first.time, 0).dx, plot.bottom)
        ..close();
      canvas.drawPath(area, Paint()..color = lineColor.withValues(alpha: 0.08));
      canvas.drawPath(
          top,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = lineColor.withValues(alpha: 0.25));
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
    // Les prises quasi simultanées à l'écran sont regroupées.
    final markers = <({double x, double y, double units})>[];
    for (final d in [...drinks]..sort((a, b) => a.time.compareTo(b.time))) {
      if (d.time.isBefore(t0) || d.time.isAfter(t1)) continue;
      final o = at(d.time, _bacAt(d.time));
      if (markers.isNotEmpty && o.dx - markers.last.x < 10) {
        final last = markers.removeLast();
        markers.add((x: last.x, y: last.y, units: last.units + d.units));
      } else {
        markers.add((x: o.dx, y: o.dy, units: d.units));
      }
    }
    // Bande au-dessus du graphique : quantité de chaque prise, reliée à
    // son point par un trait fin, sans chevaucher la courbe. Deux lignes :
    // une prise proche de la précédente passe sur l'autre ligne.
    final guide = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    var lastXRow0 = double.negativeInfinity;
    for (final m in markers) {
      final row = m.x - lastXRow0 >= 24 ? 0 : 1;
      if (row == 0) lastXRow0 = m.x;
      final labelTop = row * 13.0;
      final o = Offset(m.x, m.y);
      canvas.drawLine(Offset(m.x, labelTop + 13), o, guide);
      canvas.drawCircle(o, 5, Paint()..color = markerBorderColor);
      canvas.drawCircle(o, 3.5, Paint()..color = lineColor);
      _label(canvas, '+${_units(m.units)}', Offset(m.x - 14, labelTop),
          maxWidth: 28, center: true, bold: true);
    }

    // Repas : ligne dédiée sous l'axe des heures.
    for (final meal in meals) {
      if (meal.time.isBefore(t0) || meal.time.isAfter(t1)) continue;
      final x = at(meal.time, 0).dx;
      canvas.drawLine(
          Offset(x, plot.bottom), Offset(x, plot.bottom + 3), guide);
      _icon(canvas, Icons.restaurant, Offset(x, plot.bottom + 28));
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

  void _icon(Canvas canvas, IconData icon, Offset center) {
    final tp = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(icon.codePoint),
        style: TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 13,
          color: lineColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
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
      old.upperCurve != upperCurve ||
      old.now != now ||
      old.limit != limit ||
      old.drinks != drinks ||
      old.meals != meals;
}
