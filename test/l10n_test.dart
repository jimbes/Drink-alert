import 'package:drink_alert/app.dart';
import 'package:drink_alert/data/local_store.dart';
import 'package:drink_alert/l10n/app_localizations.dart';
import 'package:drink_alert/l10n/locales.dart';
import 'package:drink_alert/models/profile.dart';
import 'package:drink_alert/services/limit_notifier.dart';
import 'package:drink_alert/state/app_state.dart';
import 'package:drink_alert/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Sans les caractères insécables des unités (« 0,50 g/L »).
String plain(String s) => s.replaceAll('\u00A0', ' ').replaceAll('\u2060', '');

void main() {
  setUpAll(() => initializeDateFormatting());
  tearDown(() => applyFormatLocale(const Locale('fr', 'FR')));

  group('langue de l\'appli', () {
    test('suit le téléphone et garde son pays', () {
      expect(resolveAppLocale(null, const [Locale('es', 'ES')]),
          const Locale('es', 'ES'));
      expect(resolveAppLocale(null, const [Locale('fr', 'CH')]),
          const Locale('fr', 'CH'));
      expect(resolveAppLocale(null, const [Locale('en', 'US')]),
          const Locale('en', 'US'));
    });

    test('langue non traduite : première langue traduite, sinon anglais', () {
      expect(
          resolveAppLocale(
              null, const [Locale('ja', 'JP'), Locale('de', 'AT')]),
          const Locale('de', 'AT'));
      expect(resolveAppLocale(null, const [Locale('ja', 'JP')]),
          const Locale('en', 'GB'));
    });

    test('choix du profil prioritaire, pays par défaut de la langue', () {
      expect(resolveAppLocale('de', const [Locale('fr', 'FR')]),
          const Locale('de', 'DE'));
      expect(resolveAppLocale('it', const [Locale('fr', 'CH'), Locale('it')]),
          const Locale('it', 'IT'));
    });

    test('toutes les langues proposées sont traduites', () {
      expect(
          AppLocalizations.supportedLocales.map((l) => l.languageCode).toSet(),
          languageNames.keys.toSet());
    });
  });

  group('réglages par défaut selon le pays', () {
    test('seuil 0,2 g/L en Pologne et en Suède', () {
      expect(regionalDefaults(const Locale('pl', 'PL')).legalLimit, 0.2);
      expect(regionalDefaults(const Locale('sv', 'SE')).legalLimit, 0.2);
      expect(regionalDefaults(const Locale('fr', 'FR')).legalLimit, 0.5);
      expect(regionalDefaults(const Locale('en', 'US')).legalLimit, 0.5);
    });

    test('verre standard du pays', () {
      expect(regionalDefaults(const Locale('en', 'US')).gramsPerUnit, 14);
      expect(regionalDefaults(const Locale('en', 'GB')).gramsPerUnit, 8);
      expect(regionalDefaults(const Locale('sv', 'SE')).gramsPerUnit, 12);
      expect(regionalDefaults(const Locale('it', 'IT')).gramsPerUnit, 12);
      expect(regionalDefaults(const Locale('es', 'ES')).gramsPerUnit, 10);
    });
  });

  group('formats', () {
    test('français : virgule, singulier jusqu\'à 1,9', () {
      applyFormatLocale(const Locale('fr', 'FR'));
      expect(plain(formatBac(0.4234, decimals: 3)), '0,423 g/L');
      expect(unitsLabel(1.5), '1,5 unité');
      expect(unitsLabel(2), '2 unités');
      expect(unitsAddedLabel(2), '2 unités ajoutées');
      expect(formatClock(DateTime(2026, 1, 1, 23, 5)), '23:05');
    });

    test('anglais (États-Unis) : point, heure sur 12 h', () {
      applyFormatLocale(const Locale('en', 'US'));
      expect(plain(formatBac(0.4234, decimals: 3)), '0.423 g/L');
      expect(unitsLabel(1), '1 unit');
      expect(unitsLabel(1.5), '1.5 units');
      expect(formatClock(DateTime(2026, 1, 1, 23, 5)), contains('11:05'));
      expect(formatClock(DateTime(2026, 1, 1, 23, 5)), contains('PM'));
    });

    test('anglais (Royaume-Uni) : heure sur 24 h', () {
      applyFormatLocale(const Locale('en', 'GB'));
      expect(formatClock(DateTime(2026, 1, 1, 23, 5)), '23:05');
    });

    test('polonais : trois formes du pluriel', () {
      applyFormatLocale(const Locale('pl', 'PL'));
      expect(unitsLabel(1), '1 jednostka');
      expect(unitsLabel(2), '2 jednostki');
      expect(unitsLabel(5), '5 jednostek');
      expect(unitsLabel(12), '12 jednostek');
      expect(unitsLabel(22), '22 jednostki');
      expect(unitsLabel(1.5), '1,5 jednostki');
    });

    test('notification dans la langue de l\'appli', () {
      final at = DateTime(2026, 1, 1, 23, 0);
      applyFormatLocale(const Locale('en', 'GB'));
      final en = belowLimitMessage(
          at: at, limit: 0.5, latest: at.add(const Duration(minutes: 40)));
      expect(en.title, 'Below the legal limit');
      expect(plain(en.body), contains('0.50 g/L (0.25 mg/L of breath)'));
      expect(en.body, contains('At the latest: 23:40.'));

      applyFormatLocale(const Locale('fr', 'FR'));
      final fr = belowLimitMessage(at: at, limit: 0.5);
      expect(fr.title, 'Sous le seuil légal');
      expect(plain(fr.body), contains("0,50 g/L (0,25 mg/L d'air)"));
      expect(fr.body, isNot(contains('Au plus tard')));
    });
  });

  testWidgets('téléphone en anglais, passage au français dans le profil',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(await LocalStore.open(),
        deviceLocales: () => const [Locale('en', 'GB')]);
    await state.saveProfile(
        const Profile(sex: Sex.male, age: 30, heightCm: 180, weightKg: 75));
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(DrinkAlertApp(state: state));
    expect(find.text('Blood alcohol'), findsOneWidget);
    expect(find.text('+1 unit'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('languageTile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('language-fr')));
    await tester.pumpAndSettle();

    expect(state.language, 'fr');
    expect((await LocalStore.open()).loadLanguage(), 'fr');
    expect(find.text('Langue'), findsOneWidget);
    await tester.tap(find.text('Suivi'));
    await tester.pumpAndSettle();
    expect(find.text('Alcoolémie'), findsOneWidget);
    expect(find.text('+1 unité'), findsOneWidget);

    // Retour à la langue du téléphone.
    await state.setLanguage(null);
    await tester.pumpAndSettle();
    expect(find.text('Blood alcohol'), findsOneWidget);
  });

  testWidgets('nouveau profil en Suède : seuil 0,2 g/L et verre de 12 g',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState(await LocalStore.open(),
        deviceLocales: () => const [Locale('sv', 'SE')]);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(DrinkAlertApp(state: state));
    expect(find.text('Din profil'), findsOneWidget);

    await tester.tap(find.text('Man'));
    await tester.enterText(find.byKey(const Key('age')), '30');
    await tester.enterText(find.byKey(const Key('height')), '180');
    await tester.enterText(find.byKey(const Key('weight')), '75');
    await tester.scrollUntilVisible(find.byKey(const Key('submitProfile')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submitProfile')));
    await tester.pumpAndSettle();

    expect(state.profile?.legalLimit, 0.2);
    expect(state.profile?.gramsPerUnit, 12);
  });
}
