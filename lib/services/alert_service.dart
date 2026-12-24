import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/alerts.dart';

/// Set in `main`; null where there is no phone, as in tests.
final alertServiceProvider = Provider<AlertService?>((ref) => null);

typedef AlertPermissions = ({bool notifications, bool exactTime});

/// An alert with its final text.
typedef AlertMessage = ({PlannedAlert alert, String title, String body});

abstract interface class AlertService {
  /// How many alerts can wait at once; null if there is no practical limit.
  int? get limit;

  Future<AlertPermissions> permissions();

  /// Asks, or opens the phone's settings if asking is no longer possible.
  Future<void> requestNotifications();

  Future<void> requestExactTime();

  Future<void> openNotificationSettings();

  /// The phone's page for this app, which leads to its battery setting.
  Future<void> openAppSettings();

  /// Whether the Friday reminder was just tapped; true only once per tap.
  Future<bool> takeOpenFriday();

  /// Replaces all waiting alerts. [channelNames] are shown in the phone's
  /// notification settings.
  Future<void> schedule(
    List<AlertMessage> messages,
    Map<AlertMode, String> channelNames,
  );
}

/// Android's own part is in `AlertScheduler.kt`: it keeps working while the app
/// is closed and after a restart, and drops alerts missed while the phone was
/// off instead of showing them all at once.
class AndroidAlertService implements AlertService {
  static const _channel = MethodChannel('ashhadu/alerts');

  final _plugin = FlutterLocalNotificationsPlugin()
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >()!;

  @override
  int? get limit => null;

  @override
  Future<AlertPermissions> permissions() async => (
    notifications: await _plugin.areNotificationsEnabled() ?? true,
    exactTime: await _plugin.canScheduleExactNotifications() ?? true,
  );

  @override
  Future<void> requestNotifications() async {
    final watch = Stopwatch()..start();
    final allowed = await _plugin.requestNotificationsPermission() ?? false;
    // An instant "no" means Android did not show its question.
    if (!allowed && watch.elapsedMilliseconds < 400) {
      await openNotificationSettings();
    }
  }

  @override
  Future<void> requestExactTime() => _plugin.requestExactAlarmsPermission();

  @override
  Future<void> openNotificationSettings() =>
      _plugin.openAppNotificationSettings();

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> takeOpenFriday() async =>
      await _channel.invokeMethod<bool>('takeOpenFriday') ?? false;

  @override
  Future<void> schedule(
    List<AlertMessage> messages,
    Map<AlertMode, String> channelNames,
  ) async {
    for (final MapEntry(key: mode, value: name) in channelNames.entries) {
      // Android never changes the sound of an existing channel: when the adhan
      // recording is added, its channel needs a new id.
      await _plugin.createNotificationChannel(
        AndroidNotificationChannel(
          mode.name,
          name,
          importance: mode == AlertMode.silent
              ? Importance.low
              : Importance.high,
          playSound: mode == AlertMode.adhan || mode == AlertMode.tone,
          sound: mode == AlertMode.tone
              ? const RawResourceAndroidNotificationSound('tone')
              : null,
          enableVibration: mode != AlertMode.silent,
        ),
      );
    }
    await _channel.invokeMethod<void>(
      'schedule',
      jsonEncode([
        for (final (:alert, :title, :body) in messages)
          {
            'at': alert.at.millisecondsSinceEpoch,
            'until': alert.until.millisecondsSinceEpoch,
            // A new alert replaces the previous one of its kind.
            'id': switch (alert.kind) {
              AlertKind.adhan => 1,
              AlertKind.iqamah || AlertKind.khutbah => 2,
              AlertKind.renew => 3,
              AlertKind.friday => 4,
            },
            'channel': alert.mode.name,
            'title': title,
            'body': body,
          },
      ]),
    );
  }
}

/// iOS holds at most 64 waiting alerts and cannot vibrate without a sound, so
/// "vibrate" is shown silently there.
class IosAlertService implements AlertService {
  final _plugin = FlutterLocalNotificationsPlugin();
  late final _ready = _plugin.initialize(
    settings: const InitializationSettings(
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestSoundPermission: false,
        requestBadgePermission: false,
      ),
    ),
  );

  IOSFlutterLocalNotificationsPlugin get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >()!;

  @override
  int? get limit => 60;

  @override
  Future<AlertPermissions> permissions() async {
    await _ready;
    final options = await _ios.checkPermissions();
    return (notifications: options?.isEnabled ?? false, exactTime: true);
  }

  @override
  Future<void> requestNotifications() async {
    await _ready;
    final allowed = await _ios.requestPermissions(alert: true, sound: true);
    if (allowed != true) await openNotificationSettings();
  }

  @override
  Future<void> requestExactTime() async {}

  @override
  Future<void> openNotificationSettings() async {
    await _ready;
    await _plugin.openAppNotificationSettings();
  }

  @override
  Future<void> openAppSettings() => Geolocator.openAppSettings();

  // iOS opens the home screen, which links to the Friday page on Fridays.
  @override
  Future<bool> takeOpenFriday() async => false;

  @override
  Future<void> schedule(
    List<AlertMessage> messages,
    Map<AlertMode, String> channelNames,
  ) async {
    await _ready;
    await _plugin.cancelAllPendingNotifications();
    for (final (index, (:alert, :title, :body)) in messages.indexed) {
      // iOS refuses times that have already passed.
      if (!alert.at.isAfter(DateTime.now())) continue;
      await _plugin.zonedSchedule(
        id: index,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(alert.at, tz.UTC),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        notificationDetails: NotificationDetails(
          iOS: DarwinNotificationDetails(
            presentSound:
                alert.mode == AlertMode.adhan || alert.mode == AlertMode.tone,
          ),
        ),
      );
    }
  }
}

/// Null in a browser, which cannot show alerts while the page is closed.
AlertService? createAlertService() => switch (defaultTargetPlatform) {
  _ when kIsWeb => null,
  TargetPlatform.android => AndroidAlertService(),
  TargetPlatform.iOS => IosAlertService(),
  _ => null,
};
