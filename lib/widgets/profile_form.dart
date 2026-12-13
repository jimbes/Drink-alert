import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/profile.dart';
import '../theme/besse_theme.dart';
import '../theme/besse_tokens.dart';

/// Formulaire de profil, partagé par l'initialisation et l'écran Profil.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    this.initial,
    required this.submitLabel,
    required this.onSubmit,
  });

  final Profile? initial;
  final String submitLabel;
  final ValueChanged<Profile> onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late Sex? _sex = widget.initial?.sex;
  late double _limit = widget.initial?.legalLimit ?? Profile.defaultLegalLimit;
  late bool _cautious = widget.initial?.cautiousMode ?? false;
  late int _decimals =
      widget.initial?.displayDecimals ?? Profile.defaultDisplayDecimals;
  late final _age = TextEditingController(text: _str(widget.initial?.age));
  late final _height =
      TextEditingController(text: _str(widget.initial?.heightCm));
  late final _weight =
      TextEditingController(text: _str(widget.initial?.weightKg));
  late final _grams = TextEditingController(
      text: _str(widget.initial?.gramsPerUnit ?? Profile.defaultGramsPerUnit));
  late final _elimination = TextEditingController(
      text: _str(
          widget.initial?.eliminationRate ?? Profile.defaultEliminationRate));
  bool _sexError = false;

  static String _str(num? v) {
    if (v == null) return '';
    final s = v == v.roundToDouble() ? v.toInt().toString() : v.toString();
    return s.replaceAll('.', ',');
  }

  static double? _parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    for (final c in [_age, _height, _weight, _grams, _elimination]) {
      c.dispose();
    }
    super.dispose();
  }

  String? Function(String?) _range(double min, double max, String unit) {
    return (value) {
      final v = _parse(value ?? '');
      if (v == null) return 'Valeur requise';
      if (v < min || v > max) {
        return 'Entre ${_str(min)} et ${_str(max)} $unit';
      }
      return null;
    };
  }

  void _submit() {
    setState(() => _sexError = _sex == null);
    final valid = _formKey.currentState!.validate();
    if (!valid || _sex == null) return;
    widget.onSubmit(Profile(
      sex: _sex!,
      age: _parse(_age.text)!.round(),
      heightCm: _parse(_height.text)!,
      weightKg: _parse(_weight.text)!,
      gramsPerUnit: _parse(_grams.text)!,
      legalLimit: _limit,
      eliminationRate: _parse(_elimination.text)!,
      displayDecimals: _decimals,
      cautiousMode: _cautious,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final b = context.besse;
    const gap = SizedBox(height: BesseSpace.s6);
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Sexe', style: text.labelLarge),
          const SizedBox(height: BesseSpace.s3),
          SegmentedButton<Sex>(
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Sex.female, label: Text('Femme')),
              ButtonSegment(value: Sex.male, label: Text('Homme')),
            ],
            selected: {if (_sex != null) _sex!},
            onSelectionChanged: (s) => setState(() {
              _sex = s.isEmpty ? _sex : s.first;
              _sexError = false;
            }),
          ),
          if (_sexError)
            Padding(
              padding: const EdgeInsets.only(top: BesseSpace.s2),
              child: Text('Valeur requise',
                  style: text.bodySmall?.copyWith(color: b.error)),
            ),
          gap,
          TextFormField(
            key: const Key('age'),
            controller: _age,
            decoration:
                const InputDecoration(labelText: 'Âge', suffixText: 'ans'),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: _range(18, 110, 'ans'),
          ),
          gap,
          TextFormField(
            key: const Key('height'),
            controller: _height,
            decoration:
                const InputDecoration(labelText: 'Taille', suffixText: 'cm'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(120, 230, 'cm'),
          ),
          gap,
          TextFormField(
            key: const Key('weight'),
            controller: _weight,
            decoration:
                const InputDecoration(labelText: 'Poids', suffixText: 'kg'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(35, 250, 'kg'),
          ),
          const SizedBox(height: BesseSpace.s8),
          Text('Seuil légal', style: text.labelLarge),
          const SizedBox(height: BesseSpace.s3),
          SegmentedButton<double>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 0.5, label: Text('0,5 g/L')),
              ButtonSegment(value: 0.2, label: Text('0,2 g/L')),
            ],
            selected: {_limit},
            onSelectionChanged: (s) => setState(() => _limit = s.first),
          ),
          const SizedBox(height: BesseSpace.s2),
          Text(
              '0,5 g/L de sang = 0,25 mg/L d\'air expiré (éthylotest). '
              '0,2 g/L = 0,10 mg/L : permis probatoire et transport en commun.',
              style: text.bodySmall),
          gap,
          TextFormField(
            controller: _grams,
            decoration: const InputDecoration(
              labelText: 'Alcool pur par unité',
              suffixText: 'g',
              helperText: 'Verre standard en France : 10 g',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(5, 30, 'g'),
          ),
          gap,
          TextFormField(
            controller: _elimination,
            decoration: const InputDecoration(
              labelText: 'Vitesse d\'élimination',
              suffixText: 'g/L/h',
              helperText: 'Moyenne : 0,15. Plage habituelle : 0,10 à 0,20',
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(0.05, 0.3, 'g/L/h'),
          ),
          const SizedBox(height: BesseSpace.s8),
          SwitchListTile(
            key: const Key('cautiousMode'),
            contentPadding: EdgeInsets.zero,
            title: Text('Mode prudent', style: text.labelLarge),
            subtitle: const Text(
                'Scénario pessimiste : tout l\'alcool est compté comme absorbé '
                'immédiatement, l\'effet des repas est ignoré et l\'élimination '
                'est lente (0,10 g/L/h). Taux plus élevés, heures de retour '
                'sous le seuil plus tardives.'),
            value: _cautious,
            onChanged: (v) => setState(() => _cautious = v),
          ),
          const SizedBox(height: BesseSpace.s6),
          Text('Précision du taux affiché', style: text.labelLarge),
          const SizedBox(height: BesseSpace.s3),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: 2, label: Text('0,27')),
              ButtonSegment(value: 3, label: Text('0,274')),
              ButtonSegment(value: 4, label: Text('0,2743')),
            ],
            selected: {_decimals},
            onSelectionChanged: (s) => setState(() => _decimals = s.first),
          ),
          const SizedBox(height: BesseSpace.s2),
          Text(
              'Avec 3 ou 4 décimales, le taux évolue à l\'écran en direct. '
              'Cette précision est celle de l\'affichage : le calcul reste une '
              'estimation.',
              style: text.bodySmall),
          const SizedBox(height: BesseSpace.s8),
          FilledButton(
            key: const Key('submitProfile'),
            onPressed: _submit,
            child: Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
