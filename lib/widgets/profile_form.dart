import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/profile.dart';
import '../theme/besse_theme.dart';
import '../theme/besse_tokens.dart';
import '../utils/format.dart';

/// Formulaire de profil, partagé par l'initialisation et l'écran Profil.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    this.initial,
    required this.submitLabel,
    required this.onSubmit,
    this.defaultLegalLimit = Profile.defaultLegalLimit,
    this.defaultGramsPerUnit = Profile.defaultGramsPerUnit,
  });

  final Profile? initial;

  /// Valeurs proposées pour un nouveau profil (selon le pays).
  final double defaultLegalLimit;
  final double defaultGramsPerUnit;
  final String submitLabel;
  final ValueChanged<Profile> onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late Sex? _sex = widget.initial?.sex;
  late double _limit = widget.initial?.legalLimit ?? widget.defaultLegalLimit;
  late int _decimals =
      widget.initial?.displayDecimals ?? Profile.defaultDisplayDecimals;
  late final _age = TextEditingController(text: _str(widget.initial?.age));
  late final _height =
      TextEditingController(text: _str(widget.initial?.heightCm));
  late final _weight =
      TextEditingController(text: _str(widget.initial?.weightKg));
  late final _grams = TextEditingController(
      text: _str(widget.initial?.gramsPerUnit ?? widget.defaultGramsPerUnit));
  late final _elimination = TextEditingController(
      text: _str(
          widget.initial?.eliminationRate ?? Profile.defaultEliminationRate));
  bool _sexError = false;

  static String _str(num? v) => v == null ? '' : formatPlain(v);

  static double? _parse(String s) =>
      double.tryParse(s.trim().replaceAll(',', '.'));

  @override
  void dispose() {
    for (final c in [_age, _height, _weight, _grams, _elimination]) {
      c.dispose();
    }
    super.dispose();
  }

  String? Function(String?) _range(
      AppLocalizations l10n, double min, double max, String unit) {
    return (value) {
      final v = _parse(value ?? '');
      if (v == null) return l10n.valueRequired;
      if (v < min || v > max) {
        return l10n.rangeError(_str(min), _str(max), unit);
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
    ));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final b = context.besse;
    const gap = SizedBox(height: BesseSpace.s6);
    final decimal = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.sex, style: text.labelLarge),
          const SizedBox(height: BesseSpace.s3),
          SegmentedButton<Sex>(
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: Sex.female, label: Text(l10n.female)),
              ButtonSegment(value: Sex.male, label: Text(l10n.male)),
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
              child: Text(l10n.valueRequired,
                  style: text.bodySmall?.copyWith(color: b.error)),
            ),
          gap,
          TextFormField(
            key: const Key('age'),
            controller: _age,
            decoration: InputDecoration(
                labelText: l10n.age, suffixText: l10n.yearsSuffix),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            validator: _range(l10n, 18, 110, l10n.yearsSuffix),
          ),
          gap,
          TextFormField(
            key: const Key('height'),
            controller: _height,
            decoration:
                InputDecoration(labelText: l10n.height, suffixText: 'cm'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(l10n, 120, 230, 'cm'),
          ),
          gap,
          TextFormField(
            key: const Key('weight'),
            controller: _weight,
            decoration:
                InputDecoration(labelText: l10n.weight, suffixText: 'kg'),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(l10n, 35, 250, 'kg'),
          ),
          const SizedBox(height: BesseSpace.s8),
          Text(l10n.legalLimit, style: text.labelLarge),
          const SizedBox(height: BesseSpace.s3),
          SegmentedButton<double>(
            showSelectedIcon: false,
            segments: [
              for (final v in const [0.5, 0.2])
                ButtonSegment(value: v, label: Text(formatBac(v, decimals: 1))),
            ],
            selected: {_limit},
            onSelectionChanged: (s) => setState(() => _limit = s.first),
          ),
          const SizedBox(height: BesseSpace.s2),
          Text(
              l10n.limitHelp(
                  formatBac(0.5, decimals: 1),
                  formatBreathValue(0.5),
                  formatBac(0.2, decimals: 1),
                  formatBreathValue(0.2)),
              style: text.bodySmall),
          gap,
          TextFormField(
            controller: _grams,
            decoration: InputDecoration(
              labelText: l10n.gramsPerUnit,
              suffixText: 'g',
              helperText: l10n.gramsHelp,
              helperMaxLines: 2,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(l10n, 5, 30, 'g'),
          ),
          gap,
          TextFormField(
            controller: _elimination,
            decoration: InputDecoration(
              labelText: l10n.eliminationTitle,
              suffixText: 'g/L/h',
              helperText: l10n.eliminationHelp(formatNumber(0.15, 2),
                  formatNumber(0.10, 2), formatNumber(0.20, 2)),
              helperMaxLines: 2,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimal,
            validator: _range(l10n, 0.05, 0.3, 'g/L/h'),
          ),
          const SizedBox(height: BesseSpace.s8),
          Text(l10n.precisionTitle, style: text.labelLarge),
          const SizedBox(height: BesseSpace.s3),
          SegmentedButton<int>(
            showSelectedIcon: false,
            segments: [
              for (final d in const [2, 3, 4])
                ButtonSegment(value: d, label: Text(formatNumber(0.2743, d))),
            ],
            selected: {_decimals},
            onSelectionChanged: (s) => setState(() => _decimals = s.first),
          ),
          const SizedBox(height: BesseSpace.s2),
          Text(l10n.precisionHelp, style: text.bodySmall),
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
