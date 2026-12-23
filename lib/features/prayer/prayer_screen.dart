import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/labels.dart';
import '../../domain/masjid.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../masjid/masjid_providers.dart';
import 'prayer_providers.dart';

class PrayerScreen extends ConsumerWidget {
  const PrayerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final place = ref.watch(placeProvider);
    return AppPage(
      title: l10n.tabPrayer,
      actions: [
        IconButton(
          icon: const Icon(Icons.tune),
          tooltip: l10n.prayerSettings,
          onPressed: () => context.go('/prayer/settings'),
        ),
      ],
      body: place == null ? const _ChoosePlace() : _Today(place: place),
    );
  }
}

class _ChoosePlace extends StatelessWidget {
  const _ChoosePlace();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.location_on_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(l10n.chooseLocationWhy, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.go('/prayer/place'),
              child: Text(l10n.chooseLocation, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(prayerSettingsProvider);
    final now = ref.watch(minuteProvider);
    final today = place.clock(now);
    final day = calculatePrayerDay(today, place, settings);
    final next = nextPrayer(now, place, settings);
    final masjid = ref.watch(masjidsProvider).selected;
    final iqamah = {
      if (masjid != null)
        for (final time in DayTime.values)
          time: iqamahTime(masjid, time, day, place),
    };
    final khutbah = masjid == null ? null : khutbahTime(masjid, day, place);
    final iqamahTooEarly = iqamah.entries.any(
      (e) => e.value?.isBefore(day[e.key]) ?? false,
    );
    String? format(DateTime? instant) =>
        instant == null ? null : place.formatTime(context, instant);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.location_on_outlined),
            title: Text(place.label(l10n)),
            subtitle: Text(
              DateFormat.yMMMMEEEEd(l10n.localeName).format(today),
            ),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => context.go('/prayer/place'),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.mosque_outlined),
            title: Text(masjid?.name ?? l10n.addMasjid),
            subtitle: masjid == null ? Text(l10n.addMasjidWhy) : null,
            trailing: Icon(masjid == null ? Icons.add : Icons.swap_horiz),
            onTap: () => context.go('/prayer/masjids'),
          ),
        ),
        const SizedBox(height: 8),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              if (masjid != null) const _TableHeader(),
              for (final time in DayTime.values)
                _TimeRow(
                  label: time == DayTime.dhuhr && day.isFriday
                      ? l10n.jumuah
                      : time.label(l10n),
                  note: time == DayTime.dhuhr && khutbah != null
                      ? '${l10n.khutbah} ${format(khutbah)}'
                      : null,
                  adhan: format(day[time])!,
                  iqamah: format(iqamah[time]),
                  iqamahTooEarly: iqamah[time]?.isBefore(day[time]) ?? false,
                  showIqamah: masjid != null,
                  isNext: time == next.prayer && day[time] == next.at,
                  isPrayer: time.isPrayer,
                ),
            ],
          ),
        ),
        if (iqamahTooEarly)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Text(
              l10n.iqamahBeforeAdhan,
              textAlign: TextAlign.center,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            settings.method.label(l10n),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}

/// Lays out a row as name, adhan and (with a masjid) iqamah. Long words and
/// large text shrink to fit instead of breaking.
class _Columns extends StatelessWidget {
  const _Columns({required this.name, required this.times});

  final Widget name;
  final List<Widget> times;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 5, child: name),
      for (final time in times)
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsetsDirectional.only(start: 8),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: time,
            ),
          ),
        ),
    ],
  );
}

class _TableHeader extends StatelessWidget {
  const _TableHeader();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(
      color: Theme.of(context).colorScheme.primary,
      fontWeight: FontWeight.bold,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
      child: _Columns(
        name: const SizedBox.shrink(),
        times: [
          Text(l10n.adhan, style: style),
          Text(l10n.iqamah, style: style),
        ],
      ),
    );
  }
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.note,
    required this.adhan,
    required this.iqamah,
    required this.iqamahTooEarly,
    required this.showIqamah,
    required this.isNext,
    required this.isPrayer,
  });

  final String label;
  final String? note;
  final String adhan;
  final String? iqamah;
  final bool iqamahTooEarly;
  final bool showIqamah;
  final bool isNext;
  final bool isPrayer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = isNext
        ? scheme.onSecondaryContainer
        : scheme.onSurface.withValues(alpha: isPrayer ? 1 : 0.7);
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
      color: color,
      fontWeight: isNext ? FontWeight.bold : FontWeight.normal,
    );
    final small = TextStyle(fontSize: 12, color: color);
    return MergeSemantics(
      child: Container(
        color: isNext ? scheme.secondaryContainer : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: _Columns(
          name: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: style),
              ),
              if (isNext) Text(l10n.nextPrayer, style: small),
              if (note case final note?) Text(note, style: small),
            ],
          ),
          times: [
            Text(adhan, style: style),
            if (showIqamah)
              isPrayer
                  ? Text(
                      iqamah ?? '—',
                      style: iqamahTooEarly
                          ? style?.copyWith(color: scheme.error)
                          : style,
                      semanticsLabel: '${l10n.iqamah} ${iqamah ?? l10n.notSet}',
                    )
                  : const SizedBox.shrink(),
          ],
        ),
      ),
    );
  }
}
