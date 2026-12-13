import 'package:material_ui/material_ui.dart';

import '../models/drink.dart';
import '../models/meal.dart';
import '../state/app_state.dart';
import '../utils/format.dart';

DateTime entryTime(Object e) => e is Drink ? e.time : (e as Meal).time;
String entryId(Object e) => e is Drink ? e.id : (e as Meal).id;

/// Prises et repas triés du plus récent au plus ancien.
List<Object> mergeEntries(Iterable<Drink> drinks, Iterable<Meal> meals) =>
    <Object>[...drinks, ...meals]
      ..sort((a, b) => entryTime(b).compareTo(entryTime(a)));

/// Ligne d'une prise ou d'un repas, avec suppression annulable.
class EntryTile extends StatelessWidget {
  const EntryTile({
    super.key,
    required this.entry,
    required this.state,
    this.dense = false,
    this.showDelete = true,
  });

  final Object entry;
  final AppState state;
  final bool dense;
  final bool showDelete;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final e = entry;
    final String title;
    final String? subtitle;
    final IconData icon;
    final DateTime time;
    if (e is Drink) {
      final grams = e.units * (state.profile?.gramsPerUnit ?? 10);
      title = unitsLabel(e.units);
      subtitle = '${formatUnits(grams)} g d\'alcool pur'
          '${state.isFed(e) ? ' · pendant un repas' : ''}';
      icon = Icons.local_bar_outlined;
      time = e.time;
    } else {
      e as Meal;
      title = 'Repas';
      subtitle = null;
      icon = Icons.restaurant;
      time = e.time;
    }
    return ListTile(
      dense: dense,
      leading: Icon(icon, size: 20),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatTime(time, reference: dense ? null : time),
              style: text.titleSmall),
          if (showDelete)
            IconButton(
              tooltip: 'Supprimer',
              icon: const Icon(Icons.close, size: 20),
              onPressed: () => deleteEntryWithUndo(context, state, e),
            ),
        ],
      ),
    );
  }
}

void deleteEntryWithUndo(BuildContext context, AppState state, Object entry) {
  final isMeal = entry is Meal;
  if (entry is Drink) state.removeDrink(entry.id);
  if (entry is Meal) state.removeMeal(entry.id);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(isMeal ? 'Repas supprimé' : 'Consommation supprimée'),
      action: SnackBarAction(
        label: 'Annuler',
        onPressed: () => entry is Drink
            ? state.restoreDrink(entry)
            : state.restoreMeal(entry as Meal),
      ),
    ));
}
