import 'package:material_ui/material_ui.dart';

import '../theme/besse_tokens.dart';
import '../utils/format.dart';

/// [units] vaut 0 pour un repas.
typedef DrinkEntry = ({bool meal, double units, DateTime time});

/// Saisie d'une quantité libre et/ou d'une heure passée, ou d'un repas.
Future<DrinkEntry?> showAddDrinkSheet(BuildContext context,
    {required double gramsPerUnit}) {
  return showModalBottomSheet<DrinkEntry>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _AddDrinkSheet(gramsPerUnit: gramsPerUnit),
  );
}

class _AddDrinkSheet extends StatefulWidget {
  const _AddDrinkSheet({required this.gramsPerUnit});
  final double gramsPerUnit;

  @override
  State<_AddDrinkSheet> createState() => _AddDrinkSheetState();
}

class _AddDrinkSheetState extends State<_AddDrinkSheet> {
  bool _meal = false;
  double _units = 1;
  DateTime _time = DateTime.now();

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_time),
    );
    if (picked == null) return;
    final now = DateTime.now();
    var t = DateTime(now.year, now.month, now.day, picked.hour, picked.minute);
    // Une heure future désigne la veille (saisie après minuit).
    if (t.isAfter(now)) t = t.subtract(const Duration(days: 1));
    setState(() => _time = t);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
          BesseSpace.screenPadding,
          0,
          BesseSpace.screenPadding,
          BesseSpace.s8 + MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Ajouter', style: text.titleLarge),
          const SizedBox(height: BesseSpace.s6),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Alcool')),
              ButtonSegment(value: true, label: Text('Repas')),
            ],
            selected: {_meal},
            onSelectionChanged: (s) => setState(() => _meal = s.first),
          ),
          const SizedBox(height: BesseSpace.s8),
          if (_meal)
            Text(
              'Un repas ralentit l\'absorption des verres pris dans les 3 h '
              'qui suivent : le pic est plus bas et plus tardif.',
              style: text.bodyMedium,
            )
          else
            Row(
              children: [
                IconButton.outlined(
                  tooltip: 'Retirer une demi-unité',
                  onPressed:
                      _units > 0.5 ? () => setState(() => _units -= 0.5) : null,
                  icon: const Icon(Icons.remove),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(unitsLabel(_units), style: text.headlineSmall),
                      Text(
                          '${formatUnits(_units * widget.gramsPerUnit)} g d\'alcool pur',
                          style: text.bodySmall),
                    ],
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Ajouter une demi-unité',
                  onPressed:
                      _units < 20 ? () => setState(() => _units += 0.5) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          const SizedBox(height: BesseSpace.s6),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: const Text('Heure'),
            trailing: Text(formatTime(_time), style: text.titleMedium),
            onTap: _pickTime,
          ),
          const SizedBox(height: BesseSpace.s6),
          FilledButton(
            onPressed: () => Navigator.pop<DrinkEntry>(
                context, (meal: _meal, units: _meal ? 0 : _units, time: _time)),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
