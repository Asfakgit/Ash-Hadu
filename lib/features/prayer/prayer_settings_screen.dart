import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../core/labels.dart';
import '../../core/settings_widgets.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import 'prayer_providers.dart';

class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(prayerSettingsProvider);
    final notifier = ref.read(prayerSettingsProvider.notifier);
    return AppPage(
      title: l10n.prayerSettings,
      body: PageList(
        children: [
          SettingsSection(
            title: l10n.asrMethod,
            children: [
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                    value: false,
                    label: SegmentLabel(l10n.asrShafi),
                  ),
                  ButtonSegment(
                    value: true,
                    label: SegmentLabel(l10n.asrHanafi),
                  ),
                ],
                selected: {settings.hanafiAsr},
                onSelectionChanged: (s) => notifier.setHanafiAsr(s.first),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.adjustments,
            children: [
              Text(l10n.adjustmentsWhy),
              const SizedBox(height: 8),
              for (final time in DayTime.values)
                _AdjustmentRow(
                  name: time.label(l10n),
                  minutes: settings.adjustment(time),
                  onChange: (change) => notifier.adjust(time, change),
                ),
            ],
          ),
          SettingsSection(
            title: l10n.method,
            children: [
              RadioGroup<PrayerMethod>(
                groupValue: settings.method,
                onChanged: (method) => notifier.setMethod(method!),
                child: Column(
                  children: [
                    for (final method in PrayerMethod.values)
                      RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        value: method,
                        title: Text(method.label(l10n)),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdjustmentRow extends StatelessWidget {
  const _AdjustmentRow({
    required this.name,
    required this.minutes,
    required this.onChange,
  });

  final String name;
  final int minutes;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(name)),
          StepButtons(
            value: Text(
              l10n.minutesValue(minutes > 0 ? '+$minutes' : '$minutes'),
            ),
            lessTooltip: l10n.decrease(name),
            moreTooltip: l10n.increase(name),
            onLess: minutes > -maxAdjustment ? () => onChange(-1) : null,
            onMore: minutes < maxAdjustment ? () => onChange(1) : null,
          ),
        ],
      ),
    );
  }
}
