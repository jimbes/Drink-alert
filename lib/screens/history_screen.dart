import 'package:material_ui/material_ui.dart';

import '../models/drink.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/besse_theme.dart';
import '../theme/besse_tokens.dart';
import '../utils/format.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final drinks = state.drinks;

    final byDay = <DateTime, List<Drink>>{};
    for (final d in drinks) {
      // Une soirée qui finit à 5 h compte pour la veille.
      final shifted = d.time.subtract(const Duration(hours: 6));
      final day = DateTime(shifted.year, shifted.month, shifted.day);
      byDay.putIfAbsent(day, () => []).add(d);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: drinks.isEmpty
          ? Center(
              child: Text('Aucune consommation enregistrée',
                  style: text.bodyLarge))
          : ListView(
              padding: const EdgeInsets.only(bottom: BesseSpace.s8),
              children: [
                for (final entry in byDay.entries) ...[
                  _DayHeader(day: entry.key, drinks: entry.value),
                  for (final d in entry.value)
                    _DrinkTile(drink: d, state: state),
                ],
              ],
            ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.drinks});
  final DateTime day;
  final List<Drink> drinks;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total = drinks.fold<double>(0, (s, d) => s + d.units);
    return Padding(
      padding: const EdgeInsets.fromLTRB(BesseSpace.screenPadding,
          BesseSpace.s8, BesseSpace.screenPadding, BesseSpace.s3),
      child: Row(
        children: [
          Expanded(child: Text(formatDay(day), style: text.titleMedium)),
          Text(unitsLabel(total), style: text.labelMedium),
        ],
      ),
    );
  }
}

class _DrinkTile extends StatelessWidget {
  const _DrinkTile({required this.drink, required this.state});
  final Drink drink;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    final grams = drink.units * (state.profile?.gramsPerUnit ?? 10);
    return Dismissible(
      key: ValueKey(drink.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: b.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: BesseSpace.s8),
        child: const Icon(Icons.delete_outline, color: BesseColors.white),
      ),
      onDismissed: (_) => deleteWithUndo(context, state, drink),
      child: ListTile(
        title: Text(unitsLabel(drink.units)),
        subtitle: Text('${formatUnits(grams)} g d\'alcool pur'),
        trailing: Text(formatTime(drink.time, reference: drink.time),
            style: Theme.of(context).textTheme.titleSmall),
      ),
    );
  }
}

void deleteWithUndo(BuildContext context, AppState state, Drink drink) {
  state.removeDrink(drink.id);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: const Text('Consommation supprimée'),
      action: SnackBarAction(
          label: 'Annuler', onPressed: () => state.restoreDrink(drink)),
    ));
}
