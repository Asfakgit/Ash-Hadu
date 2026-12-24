import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/labels.dart';
import '../../core/router.dart';
import '../../domain/alerts.dart';
import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import '../../services/alert_service.dart';
import '../masjid/masjid_providers.dart';
import '../prayer/prayer_providers.dart';
import 'alert_providers.dart';

/// Keeps the phone's waiting alerts in step with the settings: at every start
/// and return to the app, and soon after any change.
class AlertSync extends ConsumerStatefulWidget {
  const AlertSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AlertSync> createState() => _AlertSyncState();
}

class _AlertSyncState extends ConsumerState<AlertSync> {
  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  Future<void> _last = Future.value();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _soon();
        _openFriday();
      },
      // Do not lose a change made just before leaving.
      onHide: () {
        if (_timer?.isActive ?? false) _now();
      },
    );
    _openFriday();
  }

  Future<void> _openFriday() async {
    final service = ref.read(alertServiceProvider);
    if (await (service?.takeOpenFriday() ?? Future.value(false)) && mounted) {
      ref.read(routerProvider).go('/friday');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _soon() {
    if (ref.read(alertServiceProvider) == null) return;
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 500), _now);
  }

  void _now() {
    _timer?.cancel();
    final service = ref.read(alertServiceProvider);
    if (service == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    final messages = _messages(l10n, service.limit);
    final settings = ref.read(alertSettingsProvider);
    final names = {
      for (final mode in AlertMode.values)
        if (mode != AlertMode.off) mode: mode.label(l10n),
    };
    // One at a time, so that an older plan cannot replace a newer one.
    _last = _last
        .then((_) => service.schedule(messages, names, settings))
        .catchError((Object error, StackTrace stack) {
          FlutterError.reportError(
            FlutterErrorDetails(exception: error, stack: stack),
          );
        });
  }

  List<AlertMessage> _messages(AppLocalizations l10n, int? limit) {
    final place = ref.read(placeProvider);
    if (place == null) return const [];
    final masjid = ref.read(masjidsProvider).selected;
    final plan = planAlerts(
      now: ref.read(clockProvider)(),
      place: place,
      settings: ref.read(prayerSettingsProvider),
      alerts: ref.read(alertSettingsProvider),
      masjid: masjid,
      limit: limit,
    );
    return [
      for (final alert in plan)
        (
          alert: alert,
          title: _title(l10n, place, alert),
          body: switch (alert.kind) {
            AlertKind.adhan => place.label(l10n),
            AlertKind.iqamah || AlertKind.khutbah => masjid?.name ?? '',
            AlertKind.friday => l10n.fridayAlertBody,
            AlertKind.renew => l10n.renewAlertBody,
          },
        ),
    ];
  }

  String _title(AppLocalizations l10n, Place place, PlannedAlert alert) {
    final time = place.formatTime(context, alert.about);
    final prayer = alert.prayer?.labelOn(l10n, friday: alert.friday) ?? '';
    return switch (alert.kind) {
      AlertKind.adhan => l10n.adhanAlert(prayer, time),
      AlertKind.iqamah => l10n.iqamahAlert(prayer, time),
      AlertKind.khutbah => l10n.khutbahAlert(time),
      AlertKind.friday => l10n.todayIsFriday,
      AlertKind.renew => l10n.renewAlert,
    };
  }

  @override
  Widget build(BuildContext context) {
    ref
      ..watch(placeProvider)
      ..watch(prayerSettingsProvider)
      ..watch(masjidsProvider)
      ..watch(alertSettingsProvider);
    // The texts depend on the language and the 12 or 24 hour style.
    AppLocalizations.of(context);
    MediaQuery.alwaysUse24HourFormatOf(context);
    _soon();
    return widget.child;
  }
}
