import 'package:material_ui/material_ui.dart';

import '../state/app_scope.dart';
import '../theme/besse_tokens.dart';
import '../widgets/profile_form.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(BesseSpace.screenPadding),
        children: [
          ProfileForm(
            initial: state.profile,
            submitLabel: 'Enregistrer',
            onSubmit: (p) async {
              await state.saveProfile(p);
              if (!context.mounted) return;
              FocusScope.of(context).unfocus();
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                    const SnackBar(content: Text('Profil enregistré')));
            },
          ),
        ],
      ),
    );
  }
}
