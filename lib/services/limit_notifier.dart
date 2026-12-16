import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../utils/format.dart';

/// Prévient l'utilisateur quand son taux estimé repasse sous le seuil.
abstract class LimitNotifier {
  /// Programme (ou reprogramme) la notification à [at].
  /// [latest] : heure du haut de la fourchette, rappelée dans le texte.
  Future<void> scheduleBelowLimit(
      {required DateTime at, required double limit, DateTime? latest});

  /// Annule la notification programmée.
  Future<void> cancel();
}

/// Texte de la notification « sous le seuil », dans la langue de l'appli.
/// [latest] : haut de la fourchette, rappelé s'il est plus tardif.
({String title, String body}) belowLimitMessage(
    {required DateTime at, required double limit, DateTime? latest}) {
  final parts = [
    l10n.notifBody(formatLimit(limit)),
    if (latest != null && latest.isAfter(at))
      l10n.notifLatest(formatTime(latest, reference: at)),
    l10n.notifDisclaimer,
  ];
  return (title: l10n.notifTitle, body: parts.join(' '));
}

/// Ne fait rien (tests, plateformes sans notifications).
class NoopLimitNotifier implements LimitNotifier {
  const NoopLimitNotifier();

  @override
  Future<void> scheduleBelowLimit(
      {required DateTime at, required double limit, DateTime? latest}) async {}

  @override
  Future<void> cancel() async {}
}

/// Notification locale, programmée sur l'appareil (aucun serveur).
class LocalLimitNotifier implements LimitNotifier {
  LocalLimitNotifier._(this._plugin);

  static const _id = 1;
  static const _channelId = 'below_limit';

  /// Silhouette blanche (barre d'état) ; android/app/src/main/res/drawable-*.
  static const _smallIcon = '@drawable/ic_stat_notify';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _permissionAsked = false;

  static Future<LimitNotifier> create() async {
    try {
      tz.initializeTimeZones();
      try {
        final zone = await FlutterTimezone.getLocalTimezone();
        tz.setLocalLocation(tz.getLocation(zone.identifier));
      } catch (_) {
        // Sans fuseau local, l'instant reste juste : on programme une heure
        // absolue convertie depuis DateTime.
      }
      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings(_smallIcon),
          // La permission est demandée au premier verre, pas au lancement.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      return LocalLimitNotifier._(plugin);
    } catch (e) {
      debugPrint('Notifications indisponibles : $e');
      return const NoopLimitNotifier();
    }
  }

  Future<void> _askPermissionOnce() async {
    if (_permissionAsked) return;
    _permissionAsked = true;
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> scheduleBelowLimit(
      {required DateTime at, required double limit, DateTime? latest}) async {
    final message = belowLimitMessage(at: at, limit: limit, latest: latest);
    try {
      await _askPermissionOnce();
      await _plugin.cancel(id: _id);
      await _plugin.zonedSchedule(
        id: _id,
        scheduledDate: tz.TZDateTime.from(at, tz.local),
        title: message.title,
        body: message.body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            l10n.notifChannel,
            channelDescription: l10n.notifChannelDesc,
            importance: Importance.high,
            priority: Priority.high,
            icon: _smallIcon,
            color: const Color(0xFF6C4BFF),
          ),
          iOS: const DarwinNotificationDetails(),
        ),
        // Jamais en avance ; peut arriver quelques minutes plus tard en
        // veille. Pas besoin de la permission « alarmes exactes ».
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Notification non programmée : $e');
    }
  }

  @override
  Future<void> cancel() async {
    try {
      await _plugin.cancel(id: _id);
    } catch (_) {}
  }
}
