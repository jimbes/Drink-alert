import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../theme/besse_tokens.dart';
import '../widgets/profile_form.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(BesseSpace.screenPadding),
          children: [
            const SizedBox(height: BesseSpace.s8),
            Text('Votre profil', style: text.headlineLarge),
            const SizedBox(height: BesseSpace.s3),
            Text(
              'Ces informations servent à estimer votre alcoolémie. '
              'Elles restent sur cet appareil.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: BesseSpace.s8),
            ProfileForm(
              submitLabel: 'Enregistrer',
              onSubmit: (p) => AppScope.read(context).saveProfile(p),
            ),
          ],
        ),
      ),
    );
  }
}
