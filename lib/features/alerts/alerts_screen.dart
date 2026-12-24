import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../core/labels.dart';
import '../../core/settings_widgets.dart';
import '../../core/time_picker.dart';
import '../../domain/alert_sounds.dart';
import '../../domain/alerts.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../../services/alert_service.dart';
import '../../services/sound_player.dart';
import '../masjid/masjid_providers.dart';
import 'alert_providers.dart';

const _adhanModes = [AlertMode.adhan, ..._reminderModes];
const _iqamahModes = [AlertMode.iqamah, ..._reminderModes];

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
      body: PageList(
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
                  modes: _adhanModes,
                  value: settings.adhanMode(prayer),
                  onChanged: (mode) => notifier.setAdhan(prayer, mode),
                ),
              const _AdhanVoice(),
              TextButton(
                onPressed: service?.openNotificationSettings,
                child: Text(l10n.changeSounds),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.iqamahReminders,
            children: [
              if (hasMasjid) ...[
                Row(
                  children: [
                    Expanded(child: Text(l10n.reminderBefore)),
                    StepButtons(
                      value: Text(
                        l10n.minutesValue('${settings.reminderMinutes}'),
                      ),
                      lessTooltip: l10n.fewerMinutes(l10n.reminderBefore),
                      moreTooltip: l10n.moreMinutes(l10n.reminderBefore),
                      onLess: settings.reminderMinutes > 5
                          ? () => notifier.changeReminder(-5)
                          : null,
                      onMore: settings.reminderMinutes < maxReminderMinutes
                          ? () => notifier.changeReminder(5)
                          : null,
                    ),
                  ],
                ),
                for (final prayer in prayers)
                  _ModeTile(
                    name: prayer.label(l10n),
                    modes: _iqamahModes,
                    value: settings.iqamahMode(prayer),
                    onChanged: (mode) => notifier.setIqamah(prayer, mode),
                  ),
                const SizedBox(height: 8),
                Text(l10n.khutbahReminderNote),
              ] else ...[
                Text(l10n.addMasjidWhy),
                TextButton(
                  onPressed: () => context.go('/settings/masjids'),
                  child: Text(l10n.addMasjid),
                ),
              ],
              const _IqamahVoice(),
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
                leading: const IconBadge(Icons.schedule, size: 40),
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
      leading: IconBadge(value.icon, size: 40),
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

class _AdhanVoice extends ConsumerWidget {
  const _AdhanVoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SoundTile(
    name: AppLocalizations.of(context).adhanVoice,
    sounds: AdhanSound.values,
    value: ref.watch(alertSettingsProvider).adhanSound,
    onChanged: ref.read(alertSettingsProvider.notifier).setAdhanSound,
  );
}

class _IqamahVoice extends ConsumerWidget {
  const _IqamahVoice();

  @override
  Widget build(BuildContext context, WidgetRef ref) => _SoundTile(
    name: AppLocalizations.of(context).iqamahVoice,
    sounds: IqamahSound.values,
    value: ref.watch(alertSettingsProvider).iqamahSound,
    onChanged: ref.read(alertSettingsProvider.notifier).setIqamahSound,
  );
}

/// On the home screen: hear and choose the voices.
class VoicesCard extends ConsumerWidget {
  const VoicesCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      ref.watch(soundPlayerProvider) == null
      ? const SizedBox.shrink()
      : const Padding(
          padding: EdgeInsets.only(bottom: 14),
          child: Card(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(children: [_AdhanVoice(), _IqamahVoice()]),
            ),
          ),
        );
}

/// Chooses a recording; each can be heard first. Hidden where there are none.
class _SoundTile<T extends AlertSound> extends ConsumerWidget {
  const _SoundTile({
    required this.name,
    required this.sounds,
    required this.value,
    required this.onChanged,
  });

  final String name;
  final List<T> sounds;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final player = ref.watch(soundPlayerProvider);
    if (player == null) return const SizedBox.shrink();
    Widget play(AlertSound sound) => IconButton.filledTonal(
      icon: const Icon(Icons.play_arrow_rounded),
      tooltip: l10n.playSound('${sound.title}, ${sound.words.label(l10n)}'),
      onPressed: () => player.play(sound),
    );
    final tile = ListTile(
      contentPadding: EdgeInsets.zero,
      leading: isLargeText(context)
          ? null
          : const IconBadge(Icons.record_voice_over_outlined, size: 40),
      title: Text(name),
      subtitle: Text(value.title),
      trailing: const Icon(Icons.arrow_drop_down),
      onTap: () async {
        final chosen = await showDialog<T>(
          context: context,
          builder: (context) => SimpleDialog(
            title: Text(name),
            children: [
              RadioGroup<T>(
                groupValue: value,
                onChanged: (sound) => Navigator.pop(context, sound),
                child: Column(
                  children: [
                    for (final sound in sounds)
                      // Not inside the tile, which would hide the button from
                      // screen readers.
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile(
                              value: sound,
                              title: Text(sound.title),
                              subtitle: Text(sound.words.label(l10n)),
                            ),
                          ),
                          play(sound),
                          const SizedBox(width: 16),
                        ],
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
        await player.stop();
        if (chosen != null) onChanged(chosen);
      },
    );
    return Row(
      children: [
        Expanded(child: tile),
        const SizedBox(width: 8),
        play(value),
      ],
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
      margin: const EdgeInsets.only(bottom: 14),
      child: LinkTile(
        icon: Icons.notifications_off_outlined,
        color: Theme.of(context).colorScheme.error,
        title: allowed.notifications ? l10n.alertsMayBeLate : l10n.alertsAreOff,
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
