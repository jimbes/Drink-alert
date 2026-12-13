import 'package:drink_alert/app.dart';
import 'package:drink_alert/data/local_store.dart';
import 'package:drink_alert/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  testWidgets('profil saisi au démarrage, puis ajout d\'une unité',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    final state = AppState(store);
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(DrinkAlertApp(state: state));
    expect(find.text('Votre profil'), findsOneWidget);

    await tester.tap(find.text('Homme'));
    await tester.enterText(find.byKey(const Key('age')), '30');
    await tester.enterText(find.byKey(const Key('height')), '180');
    await tester.enterText(find.byKey(const Key('weight')), '75');
    await tester.scrollUntilVisible(find.byKey(const Key('submitProfile')), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('submitProfile')));
    await tester.pumpAndSettle();

    expect(state.hasProfile, isTrue);
    // Le profil est relu depuis le stockage local.
    expect((await LocalStore.open()).loadProfile()?.weightKg, 75);
    expect(find.text('0,000 g/L'), findsOneWidget);

    await tester.tap(find.byKey(const Key('addOne')));
    await tester.pump();
    expect(find.text('1 unité ajoutée'), findsOneWidget);
    // La confirmation se masque seule après 5 s, malgré le bouton Annuler.
    await tester.pump(const Duration(milliseconds: 500)); // apparition
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 4));
    expect(find.text('1 unité ajoutée'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // 5 s écoulées
    await tester.pump(const Duration(seconds: 1)); // disparition
    expect(find.text('1 unité ajoutée'), findsNothing);
    await tester.tap(find.byKey(const Key('addHalf')));
    await tester.pump();

    expect(state.drinks.map((d) => d.units), containsAll([1.0, 0.5]));
    final before = state.estimate().peak;
    await tester.tap(find.byKey(const Key('addMeal')));
    await tester.pump();
    expect(state.meals, hasLength(1));
    expect(state.estimate().peak, lessThan(before));
    expect((await LocalStore.open()).loadMeals(), hasLength(1));
    // Fourchette : le haut est affiché sous le taux réaliste.
    expect(find.byKey(const Key('upperBac')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('En cours'), 200,
        scrollable: find.byType(Scrollable).first);
    expect(find.text('En cours'), findsOneWidget);
    expect((await LocalStore.open()).loadDrinks(), hasLength(2));
    await tester.pump(const Duration(seconds: 5));
  });
}
