// Écrans bruts pour les captures des stores (pas un test : lancé à la main,
// voir store/README.md). SCENE, OUT, SHIFT (minutes), NOMEAL.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'dart:ui' as ui;
import 'package:drink_alert/app.dart';
import 'package:drink_alert/data/local_store.dart';
import 'package:drink_alert/models/drink.dart';
import 'package:drink_alert/models/meal.dart';
import 'package:drink_alert/models/profile.dart';
import 'package:drink_alert/state/app_state.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> load(String family, List<String> files) async {
  final l = FontLoader(family);
  for (final f in files) {
    l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  final scene = Platform.environment['SCENE']!;
  final out = Platform.environment['OUT']!;
  testWidgets(scene, (tester) async {
    await initializeDateFormatting();
    const dir = '/opt/flutter/bin/cache/artifacts/material_fonts';
    await tester.runAsync(() async {
      for (final fam in ['Mulish', 'Newsreader', 'Roboto']) {
        await load(fam, [
          '$dir/Roboto-Regular.ttf',
          '$dir/Roboto-Bold.ttf',
          '$dir/Roboto-Medium.ttf'
        ]);
      }
      await load('MaterialIcons', ['$dir/MaterialIcons-Regular.otf']);
    });
    final now = DateTime.now();
    final shift = int.parse(Platform.environment['SHIFT'] ?? '0');
    DateTime at(int h, int m) {
      final d = DateTime(now.year, now.month, now.day, h, m)
          .subtract(Duration(minutes: shift));
      return d.isAfter(now) ? d.subtract(const Duration(days: 1)) : d;
    }

    SharedPreferences.setMockInitialValues({});
    final store = await LocalStore.open();
    await store.saveProfile(
        const Profile(sex: Sex.male, age: 27, heightCm: 178, weightKg: 72));
    if (Platform.environment['NOMEAL'] == null) {
      await store.saveMeals([Meal(id: 'm', time: at(20, 15))]);
    }
    await store.saveDrinks([
      for (final (h, m, u) in [
        (20, 10, 1.0),
        (20, 45, 1.0),
        (21, 25, 1.5),
        (22, 0, Platform.environment['NOMEAL'] == null ? 1.0 : 1.5)
      ])
        Drink(id: '$h$m', time: at(h, m), units: u),
    ]);
    // Langue des écrans : LOCALE=de_DE, en_US…, français par défaut.
    final parts = (Platform.environment['LOCALE'] ?? 'fr_FR').split('_');
    final locale = Locale(parts[0], parts.length > 1 ? parts[1] : null);
    final state = AppState(store, deviceLocales: () => [locale]);
    if (scene.contains('dark')) {
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    }
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RepaintBoundary(
        key: const Key('root'), child: DrinkAlertApp(state: state)));
    await tester.pump();
    TestGesture? g;
    if (scene.startsWith('chart')) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -430));
      await tester.pump(const Duration(seconds: 1));
    } else if (scene.startsWith('adjust')) {
      g = await tester
          .startGesture(tester.getCenter(find.byKey(const Key('addOne'))));
      await tester.pump(const Duration(milliseconds: 600));
      for (var i = 0; i < 5; i++) {
        await g.moveBy(const Offset(0, -12));
        await tester.pump();
      }
    } else if (scene.startsWith('profile')) {
      await tester.tap(find.byIcon(Icons.person_outline));
      await tester.pump(const Duration(seconds: 1));
    }
    final boundary = tester
        .renderObject<RenderRepaintBoundary>(find.byKey(const Key('root')));
    await tester.runAsync(() async {
      final img = await boundary.toImage(pixelRatio: 3);
      final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
      File(out).writeAsBytesSync(bytes!.buffer.asUint8List());
    });
    await g?.up();
    await tester.pump(const Duration(seconds: 8));
  });
}
