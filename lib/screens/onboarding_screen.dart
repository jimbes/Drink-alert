import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/locales.dart';
import '../state/app_scope.dart';
import '../theme/besse_tokens.dart';
import '../widgets/profile_form.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final defaults = regionalDefaults(AppScope.of(context).locale);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(BesseSpace.screenPadding),
          children: [
            const SizedBox(height: BesseSpace.s8),
            Text(l10n.onboardingTitle, style: text.headlineLarge),
            const SizedBox(height: BesseSpace.s3),
            Text(l10n.onboardingIntro, style: text.bodyLarge),
            const SizedBox(height: BesseSpace.s8),
            ProfileForm(
              submitLabel: l10n.save,
              defaultLegalLimit: defaults.legalLimit,
              defaultGramsPerUnit: defaults.gramsPerUnit,
              onSubmit: (p) => AppScope.read(context).saveProfile(p),
            ),
          ],
        ),
      ),
    );
  }
}
