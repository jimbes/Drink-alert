import 'package:material_ui/material_ui.dart';

import '../models/drink.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/besse_theme.dart';
import '../theme/besse_tokens.dart';
import '../utils/format.dart';
import '../widgets/entry_tiles.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final entries = mergeEntries(state.drinks, state.meals);

    final byDay = <DateTime, List<Object>>{};
    for (final e in entries) {
      final time = entryTime(e);
      // Une soirée qui finit à 5 h compte pour la veille.
      final shifted = time.subtract(const Duration(hours: 6));
      final day = DateTime(shifted.year, shifted.month, shifted.day);
      byDay.putIfAbsent(day, () => []).add(e);
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: entries.isEmpty
          ? Center(
              child: Text('Aucune consommation enregistrée',
                  style: text.bodyLarge))
          : ListView(
              padding: const EdgeInsets.only(bottom: BesseSpace.s8),
              children: [
                for (final entry in byDay.entries) ...[
                  _DayHeader(day: entry.key, entries: entry.value),
                  for (final e in entry.value)
                    _Swipeable(entry: e, state: state),
                ],
              ],
            ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.day, required this.entries});
  final DateTime day;
  final List<Object> entries;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final total =
        entries.whereType<Drink>().fold<double>(0, (s, d) => s + d.units);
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

class _Swipeable extends StatelessWidget {
  const _Swipeable({required this.entry, required this.state});
  final Object entry;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final b = context.besse;
    return Dismissible(
      key: ValueKey(entryId(entry)),
      direction: DismissDirection.endToStart,
      background: Container(
        color: b.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: BesseSpace.s8),
        child: const Icon(Icons.delete_outline, color: BesseColors.white),
      ),
      onDismissed: (_) => deleteEntryWithUndo(context, state, entry),
      child: EntryTile(entry: entry, state: state, showDelete: false),
    );
  }
}
