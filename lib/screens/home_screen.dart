import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/drink.dart';
import '../services/bac_calculator.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/besse_theme.dart';
import '../theme/besse_tokens.dart';
import '../utils/format.dart';
import '../widgets/add_drink_sheet.dart';
import '../widgets/bac_chart.dart';
import 'history_screen.dart' show deleteWithUndo;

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
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('${unitsLabel(units)} ajoutée${units > 1 ? 's' : ''}'),
        action: SnackBarAction(
            label: 'Annuler', onPressed: () => state.removeDrink(drink.id)),
      ));
  }

  Future<void> _addCustom(AppState state) async {
    final entry = await showAddDrinkSheet(context,
        gramsPerUnit: state.profile!.gramsPerUnit);
    if (entry == null) return;
    await _add(state, entry.units, at: entry.time);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final profile = state.profile!;
    final now = DateTime.now();
    final estimate = state.estimate(now);
    final sessionDrinks = estimate.isActive
        ? state.drinks
            .where((d) => !d.time.isBefore(estimate.curve.first.time))
            .toList()
        : const <Drink>[];

    return Scaffold(
      appBar: AppBar(title: const Text('Alcoolémie')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(BesseSpace.screenPadding),
              children: [
                _HeroCard(estimate: estimate, limit: profile.legalLimit),
                const SizedBox(height: BesseSpace.s6),
                if (estimate.isActive) ...[
                  _TimesCard(
                      estimate: estimate, limit: profile.legalLimit, now: now),
                  const SizedBox(height: BesseSpace.s6),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(BesseSpace.s6),
                      child: BacChart(
                        curve: estimate.curve,
                        now: now,
                        limit: profile.legalLimit,
                        drinks: sessionDrinks,
                      ),
                    ),
                  ),
                  const SizedBox(height: BesseSpace.s6),
                  _SessionDrinks(drinks: sessionDrinks, state: state),
                  const SizedBox(height: BesseSpace.s6),
                ],
                Text(
                  'Estimation théorique, variable selon l\'alimentation, la '
                  'fatigue et les médicaments. Elle ne remplace pas un '
                  'éthylotest. En cas de doute, ne prenez pas le volant.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          _AddBar(
            onAddOne: () => _add(state, 1),
            onAddHalf: () => _add(state, 0.5),
            onCustom: () => _addCustom(state),
          ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.estimate, required this.limit});
  final BacEstimate estimate;
  final double limit;

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    final text = Theme.of(context).textTheme;
    final above = estimate.current > limit;
    final rising = estimate.peakAt != null &&
        estimate.peakAt!.isAfter(DateTime.now()) &&
        estimate.peak > estimate.current;

    final String status;
    if (!estimate.isActive) {
      status = 'Aucun alcool estimé';
    } else if (above) {
      status = 'Au-dessus du seuil de ${formatBac(limit)}';
    } else if (estimate.belowLimitAt != null) {
      status = 'Va dépasser le seuil de ${formatBac(limit)}';
    } else {
      status = 'Sous le seuil de ${formatBac(limit)}';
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
          Text('MAINTENANT',
              style: text.labelSmall?.copyWith(
                  color: BesseColors.textOnAccentMuted, letterSpacing: 1.4)),
          const SizedBox(height: BesseSpace.s3),
          Text(
            formatBac(estimate.current),
            key: const Key('currentBac'),
            style:
                text.displayMedium?.copyWith(color: BesseColors.textOnAccent),
          ),
          const SizedBox(height: BesseSpace.s1),
          Text(
            '${formatBreath(estimate.current)}${rising ? ' · en hausse' : ''}',
            style:
                text.bodyMedium?.copyWith(color: BesseColors.textOnAccentMuted),
          ),
          const SizedBox(height: BesseSpace.s6),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: BesseSpace.s4, vertical: BesseSpace.s2),
            decoration: BoxDecoration(
              color: above || estimate.belowLimitAt != null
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
      {required this.estimate, required this.limit, required this.now});
  final BacEstimate estimate;
  final double limit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    if (estimate.belowLimitAt != null) {
      rows.add(_TimeRow(
        label: 'Sous ${formatBac(limit)}',
        time: estimate.belowLimitAt!,
        now: now,
        emphasize: true,
      ));
    }
    if (estimate.soberAt != null) {
      rows.add(
          _TimeRow(label: 'Retour à 0', time: estimate.soberAt!, now: now));
    }
    if (estimate.peakAt != null) {
      rows.add(_TimeRow(
        label: 'Pic ${formatBac(estimate.peak)}',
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
    this.emphasize = false,
  });
  final String label;
  final DateTime time;
  final DateTime now;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final remaining = time.difference(now);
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
                    ? 'atteint'
                    : 'dans ${formatDuration(remaining)}',
                style: text.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionDrinks extends StatelessWidget {
  const _SessionDrinks({required this.drinks, required this.state});
  final List<Drink> drinks;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = drinks.fold<double>(0, (s, d) => s + d.units);
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                BesseSpace.s6, BesseSpace.s6, BesseSpace.s6, BesseSpace.s3),
            child: Row(
              children: [
                Expanded(child: Text('En cours', style: text.titleMedium)),
                Text(unitsLabel(total), style: text.labelMedium),
              ],
            ),
          ),
          for (final d in drinks)
            ListTile(
              dense: true,
              title: Text(unitsLabel(d.units)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(formatTime(d.time), style: text.titleSmall),
                  IconButton(
                    tooltip: 'Supprimer',
                    icon: const Icon(Icons.close, size: 20),
                    onPressed: () => deleteWithUndo(context, state, d),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _AddBar extends StatelessWidget {
  const _AddBar({
    required this.onAddOne,
    required this.onAddHalf,
    required this.onCustom,
  });
  final VoidCallback onAddOne;
  final VoidCallback onAddHalf;
  final VoidCallback onCustom;

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    return Container(
      decoration: BoxDecoration(
        color: b.surfaceCard,
        border: Border(top: BorderSide(color: b.borderSubtle)),
      ),
      padding: const EdgeInsets.fromLTRB(BesseSpace.screenPadding,
          BesseSpace.s4, BesseSpace.screenPadding, BesseSpace.s4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: FilledButton(
              key: const Key('addOne'),
              onPressed: onAddOne,
              child: const Text('+1 unité'),
            ),
          ),
          const SizedBox(width: BesseSpace.s3),
          Expanded(
            flex: 3,
            child: OutlinedButton(
              key: const Key('addHalf'),
              onPressed: onAddHalf,
              child: const Text('+½ unité'),
            ),
          ),
          const SizedBox(width: BesseSpace.s3),
          SizedBox(
            width: BesseSpace.controlHeight,
            height: BesseSpace.controlHeight,
            child: IconButton.outlined(
              tooltip: 'Autre quantité ou heure',
              onPressed: onCustom,
              icon: const Icon(Icons.more_time),
            ),
          ),
        ],
      ),
    );
  }
}
