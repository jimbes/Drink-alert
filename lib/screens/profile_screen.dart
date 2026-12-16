import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/locales.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import '../theme/besse_tokens.dart';
import '../widgets/feedback.dart';
import '../widgets/profile_form.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: ListView(
        padding: const EdgeInsets.all(BesseSpace.screenPadding),
        children: [
          _LanguageTile(state: state),
          const SizedBox(height: BesseSpace.s8),
          ProfileForm(
            // Le formulaire se reconstruit dans la nouvelle langue
            // (formats des nombres saisis compris).
            key: ValueKey(state.locale),
            initial: state.profile,
            submitLabel: l10n.save,
            onSubmit: (p) async {
              await state.saveProfile(p);
              if (!context.mounted) return;
              FocusScope.of(context).unfocus();
              showConfirmation(context, l10n.profileSaved);
            },
          ),
        ],
      ),
    );
  }
}

/// Langue de l'interface : celle du téléphone par défaut.
class _LanguageTile extends StatelessWidget {
  const _LanguageTile({required this.state});
  final AppState state;

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final current = state.language;
    // Sélection enveloppée : null (« langue du téléphone ») est un choix.
    final picked = await showModalBottomSheet<({String? code})>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final code in [null, ...languageNames.keys])
                ListTile(
                  key: Key('language-${code ?? 'system'}'),
                  title: Text(code == null
                      ? l10n.languageSystem
                      : languageNames[code]!),
                  trailing: code == current ? const Icon(Icons.check) : null,
                  onTap: () => Navigator.pop(context, (code: code)),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked != null) await state.setLanguage(picked.code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final code = state.language;
    return Card(
      child: ListTile(
        key: const Key('languageTile'),
        leading: const Icon(Icons.language),
        title: Text(l10n.language),
        subtitle: Text(code == null
            ? '${l10n.languageSystem} · '
                '${languageNames[state.locale.languageCode]}'
            : languageNames[code]!),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _pick(context),
      ),
    );
  }
}
