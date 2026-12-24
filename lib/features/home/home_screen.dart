import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../core/labels.dart';
import '../../domain/dhikr.dart';
import '../../domain/hijri_date.dart';
import '../../domain/masjid.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../alerts/alerts_screen.dart';
import '../dhikr/dhikr_providers.dart';
import '../masjid/masjid_providers.dart';
import '../prayer/day_widgets.dart';
import '../prayer/prayer_providers.dart';
import 'sky_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final place = ref.watch(placeProvider);
    if (place == null) {
      return AppPage(
        title: l10n.appName,
        showLogo: true,
        body: const Column(
          children: [
            Expanded(child: ChoosePlace(tab: '/home')),
            Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: SizedBox(width: 640, child: VoicesCard()),
            ),
          ],
        ),
      );
    }
    final settings = ref.watch(prayerSettingsProvider);
    final now = ref.watch(minuteProvider);
    final today = place.clock(now);
    final day = calculatePrayerDay(today, place, settings);
    final about = [
      _DateCard(
        today: today,
        hijri: hijriDate(today, adjustment: settings.hijriAdjustment),
      ),
      if (day.isFriday) ...[
        const SizedBox(height: 14),
        _FridayCard(place: place, day: day),
      ],
    ];
    final table = [
      SectionHeading(l10n.todayTimes),
      const SizedBox(height: 10),
      TodayTable(place: place),
    ];
    final more = [
      const VoicesCard(),
      _Shortcuts(evening: !now.isBefore(day[DayTime.asr])),
      const SizedBox(height: 14),
      const MasjidCard(tab: '/home'),
    ];
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          final wide = box.maxWidth >= 840;
          final side = math.max(16.0, (box.maxWidth - (wide ? 1040 : 640)) / 2);
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              SkyHeader(
                place: place,
                now: now,
                day: day,
                next: nextPrayer(now, place, settings),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(side, 16, side, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const AlertsOffCard(),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: table,
                            ),
                          ),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                ...about,
                                const SizedBox(height: 14),
                                ...more,
                              ],
                            ),
                          ),
                        ],
                      )
                    else ...[
                      ...about,
                      const SizedBox(height: 18),
                      ...table,
                      const SizedBox(height: 14),
                      ...more,
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({required this.today, required this.hijri});

  final DateTime today;
  final HijriDate? hijri;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const IconBadge(Icons.calendar_today_outlined),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hijri case final hijri?)
                    Text(
                      hijri.label(l10n),
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  Text(
                    DateFormat.yMMMMEEEEd(l10n.localeName).format(today),
                    style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Side by side, or as a list when large text would not fit.
class _Shortcuts extends ConsumerWidget {
  const _Shortcuts({required this.evening});

  /// From Asr on, the evening dhikr is offered instead of the morning's.
  final bool evening;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final brightness = Theme.of(context).brightness;
    final dhikr = evening ? DhikrCategory.evening : DhikrCategory.morning;
    final daily = DhikrCategory.daily.color(brightness);
    final hasDhikr =
        ref.watch(dhikrProvider).value?.any((d) => d.category == dhikr) ??
        false;
    final links = [
      if (hasDhikr)
        (
          dhikr.icon,
          dhikr.color(brightness),
          evening ? l10n.eveningDhikr : l10n.morningDhikr,
          '/dhikr/${dhikr.name}',
        ),
      (Icons.fingerprint, null, l10n.tasbih, '/dhikr/tasbih'),
      (
        Icons.calendar_month_outlined,
        daily,
        l10n.monthlyTimetable,
        '/prayer/month',
      ),
    ];
    if (MediaQuery.textScalerOf(context).scale(16) > 19) {
      return Card(
        child: Column(
          children: [
            for (final (icon, color, title, path) in links)
              LinkTile(
                icon: icon,
                color: color,
                title: title,
                onTap: () => context.go(path),
              ),
          ],
        ),
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          for (final (icon, color, title, path) in links)
            Expanded(
              child: Card(
                child: InkWell(
                  onTap: () => context.go(path),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 16,
                    ),
                    child: Column(
                      children: [
                        IconBadge(icon, color: color),
                        const SizedBox(height: 10),
                        // One word to a line; a long one shrinks instead of
                        // breaking.
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            title.replaceFirst(' ', '\n'),
                            semanticsLabel: title,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FridayCard extends ConsumerWidget {
  const _FridayCard({required this.place, required this.day});

  final Place place;
  final PrayerDay day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final masjid = ref.watch(masjidsProvider).selected;
    final khutbah = masjid == null ? null : khutbahTime(masjid, day, place);
    final jumuah = masjid == null
        ? null
        : iqamahTime(masjid, DayTime.dhuhr, day, place);
    final times = [
      if (khutbah != null)
        '${l10n.khutbah} ${place.formatTime(context, khutbah)}',
      if (jumuah != null)
        '${l10n.jumuahPrayer} ${place.formatTime(context, jumuah)}',
    ];
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.secondaryContainer,
      child: LinkTile(
        icon: Icons.event,
        title: l10n.todayIsFriday,
        subtitle: Text(times.isEmpty ? l10n.openFriday : times.join('\n')),
        onTap: () => context.go('/friday'),
      ),
    );
  }
}
