import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/labels.dart';
import '../../core/settings_widgets.dart';
import '../../core/time_picker.dart';
import '../../domain/alerts.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../../services/alert_service.dart';
import '../masjid/masjid_providers.dart';
import 'alert_providers.dart';

/// The adhan would be the wrong sound for a reminder.
const _reminderModes = [
  AlertMode.tone,
  AlertMode.vibrate,
  AlertMode.silent,
  AlertMode.off,
];

class AlertsScreen extends ConsumerWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(alertSettingsProvider);
    final notifier = ref.read(alertSettingsProvider.notifier);
    final service = ref.watch(alertServiceProvider);
    final hasMasjid = ref.watch(masjidsProvider).selected != null;
    final prayers = DayTime.values.where((t) => t.isPrayer);
    return AppPage(
      title: l10n.alerts,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (service == null)
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(l10n.alertsOnlyOnPhone),
              ),
            ),
          const _PermissionCards(),
          SettingsSection(
            title: l10n.adhanAlerts,
            children: [
              for (final prayer in prayers)
                _ModeTile(
                  name: prayer.label(l10n),
                  modes: AlertMode.values,
                  value: settings.adhanMode(prayer),
                  onChanged: (mode) => notifier.setAdhan(prayer, mode),
                ),
              const SizedBox(height: 8),
              Text(l10n.adhanSoundNote),
              TextButton(
                onPressed: service?.openNotificationSettings,
                child: Text(l10n.changeSounds),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.iqamahReminders,
            children: hasMasjid
                ? [
                    Row(
                      children: [
                        Expanded(child: Text(l10n.reminderBefore)),
                        IconButton(
                          icon: const Icon(Icons.remove_circle_outline),
                          tooltip: l10n.fewerMinutes(l10n.reminderBefore),
                          onPressed: settings.reminderMinutes > 5
                              ? () => notifier.changeReminder(-5)
                              : null,
                        ),
                        Text(l10n.minutesValue('${settings.reminderMinutes}')),
                        IconButton(
                          icon: const Icon(Icons.add_circle_outline),
                          tooltip: l10n.moreMinutes(l10n.reminderBefore),
                          onPressed:
                              settings.reminderMinutes < maxReminderMinutes
                              ? () => notifier.changeReminder(5)
                              : null,
                        ),
                      ],
                    ),
                    for (final prayer in prayers)
                      _ModeTile(
                        name: prayer.label(l10n),
                        modes: _reminderModes,
                        value: settings.iqamahMode(prayer),
                        onChanged: (mode) => notifier.setIqamah(prayer, mode),
                      ),
                    const SizedBox(height: 8),
                    Text(l10n.khutbahReminderNote),
                  ]
                : [
                    Text(l10n.addMasjidWhy),
                    TextButton(
                      onPressed: () => context.go('/settings/masjids'),
                      child: Text(l10n.addMasjid),
                    ),
                  ],
          ),
          SettingsSection(
            title: l10n.fridayReminder,
            children: [
              _ModeTile(
                name: l10n.fridayReminder,
                modes: _reminderModes,
                value: settings.friday,
                onChanged: notifier.setFriday,
              ),
              ListTile(
                contentPadding: EdgeInsets.zero,
                enabled: settings.friday != AlertMode.off,
                leading: const Icon(Icons.schedule),
                title: Text(formatMinuteOfDay(context, settings.fridayMinute)),
                subtitle: Text(l10n.chooseTime),
                onTap: () async {
                  final minute = await pickMinuteOfDay(
                    context,
                    settings.fridayMinute,
                  );
                  if (minute != null) notifier.setFridayMinute(minute);
                },
              ),
            ],
          ),
          SettingsSection(
            title: l10n.alertsMissing,
            children: [
              Text(l10n.alertsMissingHelp),
              const SizedBox(height: 8),
              FilledButton.tonal(
                onPressed: service?.openAppSettings,
                child: Text(l10n.openPhoneSettings),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModeTile extends StatelessWidget {
  const _ModeTile({
    required this.name,
    required this.modes,
    required this.value,
    required this.onChanged,
  });

  final String name;
  final List<AlertMode> modes;
  final AlertMode value;
  final ValueChanged<AlertMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(value.icon),
      title: Text(name),
      subtitle: Text(value.label(l10n)),
      trailing: const Icon(Icons.arrow_drop_down),
      onTap: () async {
        final chosen = await showDialog<AlertMode>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(name),
            children: [
              RadioGroup<AlertMode>(
                groupValue: value,
                onChanged: (mode) => Navigator.pop(context, mode),
                child: Column(
                  children: [
                    for (final mode in modes)
                      RadioListTile(
                        value: mode,
                        title: Text(mode.label(l10n)),
                        secondary: Icon(mode.icon),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
        if (chosen != null) onChanged(chosen);
      },
    );
  }
}

/// Shown only while something the alerts need is not allowed.
class _PermissionCards extends ConsumerWidget {
  const _PermissionCards();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final service = ref.watch(alertServiceProvider);
    final allowed = ref.watch(alertPermissionsProvider).value;
    if (service == null || allowed == null) return const SizedBox.shrink();
    Future<void> ask(Future<void> Function() request) async {
      await request();
      ref.invalidate(alertPermissionsProvider);
    }

    return Column(
      children: [
        if (!allowed.notifications)
          _PermissionCard(
            text: l10n.notificationsOff,
            button: l10n.allowNotifications,
            onPressed: () => ask(service.requestNotifications),
          ),
        if (!allowed.exactTime)
          _PermissionCard(
            text: l10n.exactTimeOff,
            button: l10n.allowExactTime,
            onPressed: () => ask(service.requestExactTime),
          ),
      ],
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.text,
    required this.button,
    required this.onPressed,
  });

  final String text;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: colors.errorContainer,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text, style: TextStyle(color: colors.onErrorContainer)),
            const SizedBox(height: 12),
            FilledButton(onPressed: onPressed, child: Text(button)),
          ],
        ),
      ),
    );
  }
}

/// On the home screen: leads to the settings until alerts can work properly.
class AlertsOffCard extends ConsumerWidget {
  const AlertsOffCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final allowed = ref.watch(alertPermissionsProvider).value;
    if (allowed == null ||
        (allowed.notifications && allowed.exactTime) ||
        !ref.watch(alertSettingsProvider).anyOn ||
        ref.watch(alertCardHiddenProvider)) {
      return const SizedBox.shrink();
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const Icon(Icons.notifications_off_outlined),
        title: Text(
          allowed.notifications ? l10n.alertsMayBeLate : l10n.alertsAreOff,
        ),
        subtitle: Text(l10n.tapToTurnOn),
        trailing: IconButton(
          icon: const Icon(Icons.close),
          tooltip: l10n.hide,
          onPressed: ref.read(alertCardHiddenProvider.notifier).hide,
        ),
        onTap: () => context.go('/home/alerts'),
      ),
    );
  }
}
