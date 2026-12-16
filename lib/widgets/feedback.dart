import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';

/// Durée d'affichage des confirmations.
const confirmationDuration = Duration(seconds: 5);

/// Confirmation en bas d'écran, masquée automatiquement après 5 s,
/// avec un bouton « Annuler » facultatif.
void showConfirmation(BuildContext context, String message,
    {VoidCallback? onUndo}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: confirmationDuration,
      // Avec une action, Material garde la barre affichée par défaut.
      persist: false,
      action: onUndo == null
          ? null
          : SnackBarAction(
              label: AppLocalizations.of(context).undo, onPressed: onUndo),
    ));
}
