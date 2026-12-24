import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_settings.dart';
import '../../core/app_widgets.dart';
import '../../core/arabic_text.dart';
import '../../core/labels.dart';
import '../../core/settings_widgets.dart';
import '../../core/theme.dart';
import '../../domain/hijri_date.dart';
import '../../l10n/app_localizations.dart';
import '../../services/sound_player.dart';
import '../masjid/masjid_providers.dart';
import '../prayer/prayer_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(appSettingsProvider);
    final place = ref.watch(placeProvider);
    final masjid = ref.watch(masjidsProvider).selected;
    final now = ref.watch(minuteProvider);
    final today = place?.clock(now) ?? now;
    final hijriDays = ref.watch(prayerSettingsProvider).hijriAdjustment;
    final prayerNotifier = ref.read(prayerSettingsProvider.notifier);
    final notifier = ref.read(appSettingsProvider.notifier);
    return AppPage(
      title: l10n.tabSettings,
      body: PageList(
        children: [
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: Column(
              children: [
                LinkTile(
                  icon: Icons.location_on_outlined,
                  title: l10n.location,
                  subtitle: Text(place?.label(l10n) ?? l10n.chooseLocation),
                  onTap: () => context.go('/settings/place'),
                ),
                const Divider(indent: 76),
                LinkTile(
                  icon: Icons.mosque_outlined,
                  title: l10n.masjids,
                  subtitle: Text(masjid?.name ?? l10n.addMasjid),
                  onTap: () => context.go('/settings/masjids'),
                ),
                const Divider(indent: 76),
                LinkTile(
                  icon: Icons.notifications_outlined,
                  title: l10n.alerts,
                  subtitle: ref.watch(soundPlayerProvider) == null
                      ? null
                      : Text('${l10n.adhanVoice}, ${l10n.iqamahVoice}'),
                  onTap: () => context.go('/settings/alerts'),
                ),
                const Divider(indent: 76),
                LinkTile(
                  icon: Icons.tune,
                  title: l10n.prayerSettings,
                  onTap: () => context.go('/settings/prayer'),
                ),
              ],
            ),
          ),
          SettingsSection(
            title: l10n.language,
            children: [
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'ml', label: SegmentLabel('മലയാളം')),
                  ButtonSegment(value: 'en', label: SegmentLabel('English')),
                ],
                selected: {settings.locale.languageCode},
                onSelectionChanged: (s) => notifier.setLocale(Locale(s.first)),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.theme,
            children: [
              SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: SegmentLabel(l10n.themeSystem),
                  ),
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: SegmentLabel(l10n.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: SegmentLabel(l10n.themeDark),
                  ),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (s) => notifier.setThemeMode(s.first),
              ),
            ],
          ),
          SettingsSection(
            title: l10n.textSize,
            children: [
              Text(l10n.arabicTextSize),
              _ScaleSlider(
                key: const Key('arabicScale'),
                label: l10n.arabicTextSize,
                value: settings.arabicScale,
                onChanged: notifier.setArabicScale,
              ),
              // A neutral sample ("the Arabic language"), not religious text.
              const ArabicText(
                'اللُّغَةُ العَرَبِيَّةُ',
                textAlign: TextAlign.center,
              ),
              const Divider(height: 32),
              Text(l10n.appTextSize),
              _ScaleSlider(
                key: const Key('textScale'),
                label: l10n.appTextSize,
                value: settings.textScale,
                onChanged: notifier.setTextScale,
              ),
            ],
          ),
          SettingsSection(
            title: l10n.hijriDate,
            children: [
              Text(l10n.hijriWhy),
              const SizedBox(height: 8),
              Row(
                children: [
                  IconButton.filledTonal(
                    icon: const Icon(Icons.remove),
                    tooltip: l10n.hijriEarlier,
                    onPressed: hijriDays > -maxHijriAdjustment
                        ? () => prayerNotifier.adjustHijri(-1)
                        : null,
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          hijriDate(
                                today,
                                adjustment: hijriDays,
                              )?.label(l10n) ??
                              '—',
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          l10n.daysValue(
                            hijriDays > 0 ? '+$hijriDays' : '$hijriDays',
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.add),
                    tooltip: l10n.hijriLater,
                    onPressed: hijriDays < maxHijriAdjustment
                        ? () => prayerNotifier.adjustHijri(1)
                        : null,
                  ),
                ],
              ),
            ],
          ),
          Card(
            margin: EdgeInsets.zero,
            child: LinkTile(
              icon: Icons.description_outlined,
              title: l10n.licences,
              onTap: () => showLicensePage(
                context: context,
                applicationName: l10n.appName,
                applicationIcon: const Padding(
                  padding: EdgeInsets.all(12),
                  child: _LogoTile(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScaleSlider extends StatelessWidget {
  const _ScaleSlider({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Slider(
    min: minTextScale,
    max: maxTextScale,
    divisions: 8,
    value: value,
    label: '${(value * 100).round()}%',
    semanticFormatterCallback: (v) => '$label ${(v * 100).round()}%',
    onChanged: onChanged,
  );
}

/// The logo on its own black, since gold is hard to see on a light page.
class _LogoTile extends StatelessWidget {
  const _LogoTile();

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.logoBlack,
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Padding(padding: EdgeInsets.all(8), child: AppLogo(size: 64)),
  );
}
