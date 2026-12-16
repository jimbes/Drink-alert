import 'package:drink_alert/app.dart';
import 'package:drink_alert/data/local_store.dart';
import 'package:drink_alert/state/app_state.dart';
import 'package:drink_alert/utils/format.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  testWidgets('profil saisi au démarrage, puis ajout d\'une unité',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    final state =
        AppState(store, deviceLocales: () => const [Locale('fr', 'FR')]);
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
    expect(find.text(formatBac(0, decimals: 3)), findsOneWidget);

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
    // Appui long puis glisser : pas de 0,1 (12 px), 0 annule.
    Future<void> longPressDrag(double dy, String expectedLabel) async {
      final g = await tester
          .startGesture(tester.getCenter(find.byKey(const Key('addOne'))));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('adjustHint')), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await g.moveBy(Offset(0, dy / 4));
        await tester.pump();
      }
      expect(tester.widget<Text>(find.byKey(const Key('addOneLabel'))).data,
          expectedLabel);
      await g.up();
      await tester.pump();
    }

    await longPressDrag(-36, '+1,3 unité');
    expect(state.drinks.map((d) => d.units), [1.3, 1.0]);
    await longPressDrag(150, 'Annuler');
    expect(state.drinks, hasLength(2));
    expect(find.byKey(const Key('adjustHint')), findsNothing);
    expect(tester.widget<Text>(find.byKey(const Key('addOneLabel'))).data,
        '+1 unité');
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(seconds: 1)); // confirmation masquée
    }

    expect(state.drinks.map((d) => d.units), containsAll([1.0, 1.3]));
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
