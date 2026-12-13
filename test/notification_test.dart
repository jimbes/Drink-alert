import 'package:drink_alert/data/local_store.dart';
import 'package:drink_alert/models/profile.dart';
import 'package:drink_alert/services/limit_notifier.dart';
import 'package:drink_alert/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeNotifier implements LimitNotifier {
  DateTime? scheduledAt;
  DateTime? latest;
  double? limit;
  int cancels = 0;

  @override
  Future<void> scheduleBelowLimit(
      {required DateTime at, required double limit, DateTime? latest}) async {
    scheduledAt = at;
    this.latest = latest;
    this.limit = limit;
  }

  @override
  Future<void> cancel() async {
    scheduledAt = null;
    cancels++;
  }
}

void main() {
  late FakeNotifier notifier;
  late AppState state;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    notifier = FakeNotifier();
    state = AppState(await LocalStore.open(), notifier: notifier);
    await state.saveProfile(
        const Profile(sex: Sex.male, age: 30, heightCm: 180, weightKg: 75));
  });

  test('sous le seuil : pas de notification', () async {
    await state.addDrink(1);
    expect(notifier.scheduledAt, isNull);
  });

  test('au-dessus du seuil : notification à l\'heure de retour sous 0,5',
      () async {
    final now = DateTime.now();
    for (var i = 0; i < 6; i++) {
      await state.addDrink(1, at: now.subtract(Duration(minutes: 30 - i * 5)));
    }
    final expected = state.estimate().belowLimitAt;
    expect(expected, isNotNull);
    expect(notifier.scheduledAt, expected);
    expect(notifier.limit, 0.5);
  });

  test('repas ou suppression : notification déplacée ou annulée', () async {
    final now = DateTime.now();
    for (var i = 0; i < 6; i++) {
      await state.addDrink(1, at: now.subtract(Duration(minutes: 30 - i * 5)));
    }
    final first = notifier.scheduledAt!;

    // Un repas avant les verres abaisse le pic : l'heure avance.
    await state.addMeal(at: now.subtract(const Duration(minutes: 40)));
    expect(notifier.scheduledAt, isNot(first));

    // Plus assez d'alcool pour dépasser le seuil : annulée.
    for (final d in state.drinks.skip(1).toList()) {
      await state.removeDrink(d.id);
    }
    expect(notifier.scheduledAt, isNull);
    expect(notifier.cancels, greaterThan(0));
  });

  test('seuil 0,2 g/L pris en compte', () async {
    await state.saveProfile(state.profile!.copyWith(legalLimit: 0.2));
    await state.addDrink(2);
    expect(notifier.scheduledAt, isNotNull);
    expect(notifier.limit, 0.2);
  });

  test('heure au plus tard (haut de la fourchette) transmise', () async {
    final now = DateTime.now();
    for (var i = 0; i < 6; i++) {
      await state.addDrink(1, at: now.subtract(Duration(minutes: 30 - i * 5)));
    }
    expect(notifier.latest, state.upperEstimate().belowLimitAt);
    expect(notifier.latest!.isAfter(notifier.scheduledAt!), isTrue);
  });

  test('ancien profil avec mode prudent : réglage ignoré', () {
    final p = Profile.fromJson({
      ...const Profile(sex: Sex.female, age: 40, heightCm: 165, weightKg: 60)
          .toJson(),
      'cautiousMode': true,
    });
    expect(p.toJson().containsKey('cautiousMode'), isFalse);
  });
}
