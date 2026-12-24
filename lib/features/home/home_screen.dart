import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/geometric_pattern.dart';
import '../../core/labels.dart';
import '../../core/theme.dart';
import '../../domain/hijri_date.dart';
import '../../domain/masjid.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../alerts/alerts_screen.dart';
import '../masjid/masjid_providers.dart';
import '../prayer/day_widgets.dart';
import '../prayer/prayer_providers.dart';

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
              child: VoicesCard(),
            ),
          ],
        ),
      );
    }
    final settings = ref.watch(prayerSettingsProvider);
    final now = ref.watch(minuteProvider);
    final today = place.clock(now);
    final day = calculatePrayerDay(today, place, settings);
    return AppPage(
      title: l10n.appName,
      showLogo: true,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AlertsOffCard(),
          _Dates(
            today: today,
            hijri: hijriDate(today, adjustment: settings.hijriAdjustment),
          ),
          const SizedBox(height: 12),
          _NextPrayerCard(place: place, next: nextPrayer(now, place, settings)),
          if (day.isFriday) ...[
            const SizedBox(height: 8),
            _FridayCard(place: place, day: day),
          ],
          const VoicesCard(),
          const SizedBox(height: 8),
          TodayTable(place: place),
          const SizedBox(height: 8),
          const MasjidCard(tab: '/home'),
        ],
      ),
    );
  }
}

class _Dates extends StatelessWidget {
  const _Dates({required this.today, required this.hijri});

  final DateTime today;
  final HijriDate? hijri;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      children: [
        if (hijri case final hijri?)
          Text(
            hijri.label(l10n),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        Text(
          DateFormat.yMMMMEEEEd(l10n.localeName).format(today),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({required this.place, required this.next});

  final Place place;
  final ({DayTime prayer, DateTime at}) next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final friday = place.clock(next.at).weekday == DateTime.friday;
    return Card(
      color: AppColors.green,
      clipBehavior: Clip.antiAlias,
      child: GeometricPattern(
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: AppColors.cream),
          textAlign: TextAlign.center,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(place.label(l10n)),
                const SizedBox(height: 8),
                Text(
                  next.prayer.labelOn(l10n, friday: friday),
                  style: text.headlineMedium?.copyWith(
                    color: AppColors.cream,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  place.formatTime(context, next.at),
                  style: text.titleLarge?.copyWith(color: AppColors.cream),
                ),
                const SizedBox(height: 12),
                Text(l10n.timeLeft),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Countdown(until: next.at),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hours, minutes and seconds until [until], updated every second while its
/// tab is visible.
class _Countdown extends ConsumerStatefulWidget {
  const _Countdown({required this.until});

  final DateTime until;

  @override
  ConsumerState<_Countdown> createState() => _CountdownState();
}

class _CountdownState extends ConsumerState<_Countdown> {
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    _timer = TickerMode.valuesOf(context).enabled
        ? Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}))
        : null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = widget.until.difference(ref.watch(clockProvider)());
    // Round up, so that it reaches zero exactly at the prayer time.
    final seconds = left.isNegative ? 0 : (left.inMilliseconds / 1000).ceil();
    String two(int n) => n.toString().padLeft(2, '0');
    return Text(
      '${two(seconds ~/ 3600)}:${two(seconds ~/ 60 % 60)}:${two(seconds % 60)}',
      style: Theme.of(context).textTheme.displaySmall?.copyWith(
        color: AppColors.gold,
        fontWeight: FontWeight.bold,
        fontFeatures: const [FontFeature.tabularFigures()],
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
      child: ListTile(
        textColor: scheme.onSecondaryContainer,
        iconColor: scheme.onSecondaryContainer,
        leading: const Icon(Icons.event),
        title: Text(
          l10n.todayIsFriday,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(times.isEmpty ? l10n.openFriday : times.join('\n')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.go('/friday'),
      ),
    );
  }
}
