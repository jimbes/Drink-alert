import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../services/bac_calculator.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../models/drink.dart';
import '../theme/besse_theme.dart';
import '../theme/besse_tokens.dart';
import '../utils/format.dart';
import '../widgets/add_drink_sheet.dart';
import '../widgets/bac_chart.dart';
import '../widgets/entry_tiles.dart';
import '../widgets/feedback.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker =
        Timer.periodic(const Duration(seconds: 30), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _add(AppState state, double units, {DateTime? at}) async {
    final drink = await state.addDrink(units, at: at);
    if (!mounted) return;
    showConfirmation(context, unitsAddedLabel(units),
        onUndo: () => state.removeDrink(drink.id));
  }

  Future<void> _addMeal(AppState state, {DateTime? at}) async {
    final meal = await state.addMeal(at: at);
    if (!mounted) return;
    showConfirmation(context, AppLocalizations.of(context).mealAdded,
        onUndo: () => state.removeMeal(meal.id));
  }

  Future<void> _addCustom(AppState state) async {
    final entry = await showAddDrinkSheet(context,
        gramsPerUnit: state.profile!.gramsPerUnit);
    if (entry == null) return;
    if (entry.meal) {
      await _addMeal(state, at: entry.time);
    } else {
      await _add(state, entry.units, at: entry.time);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    final profile = state.profile!;
    final now = DateTime.now();
    final estimate = state.estimate(now);
    final upper = state.upperEstimate(now);
    // Le scénario haut dure au moins autant : il délimite la soirée.
    final sessionStart = upper.isActive
        ? upper.curve.first.time
        : (estimate.isActive ? estimate.curve.first.time : now);
    final active = estimate.isActive || upper.isActive;
    final sessionDrinks =
        state.drinks.where((d) => !d.time.isBefore(sessionStart)).toList();
    // Les repas qui précèdent la soirée comptent aussi.
    final sessionMeals = state.meals
        .where((m) =>
            m.time.isAfter(sessionStart.subtract(state.calculator.mealEffect)))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.homeTitle)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(BesseSpace.screenPadding),
              children: [
                _HeroCard(state: state),
                const SizedBox(height: BesseSpace.s6),
                if (active) ...[
                  _TimesCard(
                      estimate: estimate,
                      upper: upper,
                      limit: profile.legalLimit,
                      now: now,
                      decimals: profile.displayDecimals),
                  const SizedBox(height: BesseSpace.s6),
                ],
                if (estimate.isActive) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(BesseSpace.s6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          BacChart(
                            curve: estimate.curve,
                            upperCurve: upper.curve,
                            now: now,
                            limit: profile.legalLimit,
                            drinks: sessionDrinks,
                            meals: sessionMeals,
                          ),
                          const SizedBox(height: BesseSpace.s3),
                          Text(
                            l10n.chartCaption,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: BesseSpace.s6),
                ],
                if (active || sessionMeals.isNotEmpty) ...[
                  _SessionEntries(
                    entries: mergeEntries(
                        active ? sessionDrinks : const [], sessionMeals),
                    state: state,
                  ),
                  const SizedBox(height: BesseSpace.s6),
                ],
                Text(
                  l10n.disclaimer,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          _AddBar(
            onAdd: (units) => _add(state, units),
            onMeal: () => _addMeal(state),
            onCustom: () => _addCustom(state),
          ),
        ],
      ),
    );
  }
}

/// Taux actuel, recalculé chaque seconde pour évoluer en direct.
class _HeroCard extends StatefulWidget {
  const _HeroCard({required this.state});
  final AppState state;

  @override
  State<_HeroCard> createState() => _HeroCardState();
}

class _HeroCardState extends State<_HeroCard> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker =
        Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final profile = widget.state.profile!;
    final limit = profile.legalLimit;
    final decimals = profile.displayDecimals;
    final now = DateTime.now();
    final estimate = widget.state.estimate(now);
    final upper = widget.state.upperEstimate(now);
    final above = estimate.current > limit;
    final value = formatBac(estimate.current, decimals: decimals);
    final upperValue = formatBac(upper.current, decimals: decimals);
    // « jusqu'à » seulement s'il se distingue à l'affichage.
    final showUpper = upper.current > estimate.current && upperValue != value;
    final rising = estimate.peakAt != null &&
        estimate.peakAt!.isAfter(now) &&
        estimate.peak > estimate.current;
    final trend = !estimate.isActive
        ? ''
        : ' · ${rising ? l10n.trendRising : l10n.trendFalling}';

    final String status;
    final warn =
        above || estimate.belowLimitAt != null || upper.current > limit;
    if (!estimate.isActive && !upper.isActive) {
      status = l10n.statusNone;
    } else if (above) {
      status = l10n.statusAbove(formatLimit(limit));
    } else if (estimate.belowLimitAt != null) {
      status = l10n.statusWillExceed(formatLimit(limit));
    } else if (upper.current > limit) {
      status = l10n.statusMaybeAbove(formatLimit(limit));
    } else {
      status = l10n.statusBelow(formatLimit(limit));
    }

    return Container(
      padding: const EdgeInsets.all(BesseSpace.s8),
      decoration: BoxDecoration(
        color: b.accent,
        borderRadius: BorderRadius.circular(BesseRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.nowLabel,
              style: text.labelSmall?.copyWith(
                  color: BesseColors.textOnAccentMuted, letterSpacing: 1.4)),
          const SizedBox(height: BesseSpace.s3),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              key: const Key('currentBac'),
              style: text.displayMedium?.copyWith(
                color: BesseColors.textOnAccent,
                // Chiffres à largeur fixe : le texte ne tremble pas.
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          if (showUpper)
            Text(
              l10n.upTo(upperValue),
              key: const Key('upperBac'),
              style: text.titleMedium?.copyWith(
                color: BesseColors.textOnAccent,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          const SizedBox(height: BesseSpace.s1),
          Text(
            '${formatBreath(estimate.current, decimals: decimals)}$trend',
            style: text.bodyMedium?.copyWith(
              color: BesseColors.textOnAccentMuted,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: BesseSpace.s6),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: BesseSpace.s4, vertical: BesseSpace.s2),
            decoration: BoxDecoration(
              color: warn
                  ? b.warning
                  : BesseColors.textOnAccent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(status,
                style: text.labelMedium
                    ?.copyWith(color: BesseColors.textOnAccent)),
          ),
        ],
      ),
    );
  }
}

class _TimesCard extends StatelessWidget {
  const _TimesCard(
      {required this.estimate,
      required this.upper,
      required this.limit,
      required this.now,
      required this.decimals});
  final BacEstimate estimate;
  final BacEstimate upper;
  final double limit;
  final DateTime now;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rows = <Widget>[];
    final limitLabel = formatBac(limit);
    if (estimate.belowLimitAt != null) {
      rows.add(_TimeRow(
        label: l10n.belowLimit(limitLabel),
        time: estimate.belowLimitAt!,
        latest: upper.belowLimitAt,
        now: now,
        emphasize: true,
      ));
    } else if (upper.belowLimitAt != null) {
      rows.add(_TimeRow(
        label: l10n.belowLimitLatest(limitLabel),
        time: upper.belowLimitAt!,
        now: now,
        emphasize: true,
      ));
    }
    if (estimate.soberAt != null) {
      rows.add(_TimeRow(
          label: l10n.backToZero,
          time: estimate.soberAt!,
          latest: upper.soberAt,
          now: now));
    } else if (upper.soberAt != null) {
      rows.add(_TimeRow(
          label: l10n.backToZeroLatest, time: upper.soberAt!, now: now));
    }
    if (estimate.peakAt != null) {
      final peak = formatBac(estimate.peak, decimals: decimals);
      final upperPeak = formatBac(upper.peak, decimals: decimals);
      rows.add(_TimeRow(
        label: upper.peak > estimate.peak && upperPeak != peak
            ? l10n.peakRange(peak, upperPeak)
            : l10n.peak(peak),
        time: estimate.peakAt!,
        now: now,
      ));
    }
    return Card(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(),
            rows[i],
          ],
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.time,
    required this.now,
    this.latest,
    this.emphasize = false,
  });
  final String label;
  final DateTime time;
  final DateTime now;

  /// Heure du haut de la fourchette, affichée si nettement plus tardive.
  final DateTime? latest;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final remaining = time.difference(now);
    final late =
        latest != null && latest!.difference(time) >= const Duration(minutes: 5)
            ? latest
            : null;
    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: BesseSpace.s6, vertical: BesseSpace.s4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: text.bodyLarge)),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(formatTime(time, reference: now),
                  style: emphasize ? text.titleLarge : text.titleMedium),
              Text(
                remaining.isNegative
                    ? l10n.reached
                    : l10n.inDuration(formatDuration(remaining)),
                style: text.bodySmall,
              ),
              if (late != null)
                Text(l10n.latestAt(formatTime(late, reference: now)),
                    style: text.bodySmall),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionEntries extends StatelessWidget {
  const _SessionEntries({required this.entries, required this.state});
  final List<Object> entries;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final total =
        entries.whereType<Drink>().fold<double>(0, (s, d) => s + d.units);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                BesseSpace.s6, BesseSpace.s6, BesseSpace.s6, BesseSpace.s3),
            child: Row(
              children: [
                Expanded(
                    child: Text(l10n.sessionTitle, style: text.titleMedium)),
                Text(unitsLabel(total), style: text.labelMedium),
              ],
            ),
          ),
          for (final e in entries)
            EntryTile(entry: e, state: state, dense: true),
        ],
      ),
    );
  }
}

/// Barre d'ajout. « +1 » : appui simple = 1 unité ; appui long puis
/// glisser vers le haut ou le bas = ajuster par pas de 0,1 (0 annule).
class _AddBar extends StatefulWidget {
  const _AddBar({
    required this.onAdd,
    required this.onMeal,
    required this.onCustom,
  });
  final ValueChanged<double> onAdd;
  final VoidCallback onMeal;
  final VoidCallback onCustom;

  /// Distance de glissement pour un pas de 0,1 unité (~2 mm).
  static const double stepPixels = 12;
  static const double maxUnits = 6;

  @override
  State<_AddBar> createState() => _AddBarState();
}

class _AddBarState extends State<_AddBar> {
  /// Quantité en cours de réglage, null hors appui long.
  double? _units;

  void _start(LongPressStartDetails _) {
    HapticFeedback.mediumImpact();
    setState(() => _units = 1);
  }

  void _move(LongPressMoveUpdateDetails d) {
    final steps = (-d.offsetFromOrigin.dy / _AddBar.stepPixels).round();
    // En dixièmes entiers : pas d'erreur d'arrondi (1,3 et non 1,2999…).
    final units = ((10 + steps).clamp(0, _AddBar.maxUnits * 10) / 10);
    if (units != _units) {
      HapticFeedback.selectionClick();
      setState(() => _units = units);
    }
  }

  void _end() {
    final units = _units;
    setState(() => _units = null);
    if (units != null && units > 0) widget.onAdd(units);
  }

  static String _label(double u) => unitsLabel(u);

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final units = _units;
    final adjusting = units != null;
    final cancel = units == 0;
    return Container(
      decoration: BoxDecoration(
        color: b.surfaceCard,
        border: Border(top: BorderSide(color: b.borderSubtle)),
      ),
      padding: const EdgeInsets.fromLTRB(BesseSpace.screenPadding,
          BesseSpace.s4, BesseSpace.screenPadding, BesseSpace.s4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Au-dessus du pouce : la valeur reste lisible pendant le glissé.
          if (adjusting)
            Padding(
              padding: const EdgeInsets.only(bottom: BesseSpace.s3),
              child: Column(
                key: const Key('adjustHint'),
                children: [
                  Text(
                    cancel ? l10n.cancel : '+${_label(units)}',
                    style: text.headlineSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()]),
                  ),
                  Text(
                    cancel ? l10n.releaseToCancel : l10n.dragHint,
                    style: text.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onLongPressStart: _start,
                  onLongPressMoveUpdate: _move,
                  onLongPressEnd: (_) => _end(),
                  onLongPressCancel: () => setState(() => _units = null),
                  child: Semantics(
                    hint: l10n.addOneHint,
                    child: FilledButton(
                      key: const Key('addOne'),
                      style: cancel
                          ? FilledButton.styleFrom(
                              backgroundColor: b.surfaceSunken,
                              foregroundColor: b.textStrong)
                          : null,
                      onPressed: () => widget.onAdd(1),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            cancel
                                ? l10n.cancel
                                : '+${_label(adjusting ? units : 1)}',
                            key: const Key('addOneLabel'),
                            style: const TextStyle(
                                fontFeatures: [FontFeature.tabularFigures()]),
                          ),
                          const SizedBox(width: BesseSpace.s2),
                          Icon(adjusting ? Icons.swap_vert : Icons.unfold_more,
                              size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: BesseSpace.s3),
              SizedBox(
                width: BesseSpace.controlHeight,
                height: BesseSpace.controlHeight,
                child: IconButton.outlined(
                  key: const Key('addMeal'),
                  tooltip: l10n.meal,
                  onPressed: widget.onMeal,
                  icon: const Icon(Icons.restaurant),
                ),
              ),
              const SizedBox(width: BesseSpace.s3),
              SizedBox(
                width: BesseSpace.controlHeight,
                height: BesseSpace.controlHeight,
                child: IconButton.outlined(
                  tooltip: l10n.customTooltip,
                  onPressed: widget.onCustom,
                  icon: const Icon(Icons.more_time),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
