import 'package:material_ui/material_ui.dart';

import '../theme/besse_tokens.dart';
import '../utils/format.dart';

typedef DrinkEntry = ({double units, DateTime time});

/// Saisie d'une quantité libre et/ou d'une heure passée.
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
          Text('Ajouter une consommation', style: text.titleLarge),
          const SizedBox(height: BesseSpace.s8),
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
                context, (units: _units, time: _time)),
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
