import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_widgets.dart';
import '../../core/labels.dart';
import '../../domain/masjid.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../masjid/masjid_providers.dart';
import 'prayer_providers.dart';

class ChoosePlace extends StatelessWidget {
  const ChoosePlace({super.key, required this.tab});

  /// The tab to open the picker in, such as `/home`.
  final String tab;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              const IconBadge(Icons.location_on_outlined, size: 96),
              const SizedBox(height: 24),
              Text(l10n.chooseLocationWhy, textAlign: TextAlign.center),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => context.go('$tab/place'),
                child: Text(l10n.chooseLocation, textAlign: TextAlign.center),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The masjid in use; tap to switch or add one.
class MasjidCard extends ConsumerWidget {
  const MasjidCard({super.key, required this.tab});

  final String tab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final masjid = ref.watch(masjidsProvider).selected;
    return Card(
      child: LinkTile(
        icon: Icons.mosque_outlined,
        title: masjid?.name ?? l10n.addMasjid,
        subtitle: masjid == null ? Text(l10n.addMasjidWhy) : null,
        trailing: Icon(masjid == null ? Icons.add : Icons.swap_horiz),
        onTap: () => context.go('$tab/masjids'),
      ),
    );
  }
}

/// Today's adhan and, once a masjid is saved, iqamah times.
class TodayTable extends ConsumerWidget {
  const TodayTable({super.key, required this.place});

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(prayerSettingsProvider);
    final now = ref.watch(minuteProvider);
    final day = calculatePrayerDay(place.clock(now), place, settings);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Column(
            children: [
              const SizedBox(height: 8),
              if (masjid != null) const _TableHeader(),
              for (final time in DayTime.values)
                _TimeRow(
                  icon: time.icon,
                  label: time.labelOn(l10n, friday: day.isFriday),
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
              const SizedBox(height: 8),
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
      ],
    );
  }
}

/// Lays out a row as name, adhan and (with a masjid) iqamah. Long words and
/// large text shrink to fit instead of breaking.
class _Columns extends StatelessWidget {
  const _Columns({this.icon, required this.name, required this.times});

  final Widget? icon;
  final Widget name;
  final List<Widget> times;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      // Large text needs the room.
      if (icon case final icon? when !isLargeText(context))
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 12),
          child: icon,
        ),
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
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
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
    required this.icon,
    required this.label,
    required this.note,
    required this.adhan,
    required this.iqamah,
    required this.iqamahTooEarly,
    required this.showIqamah,
    required this.isNext,
    required this.isPrayer,
  });

  final IconData icon;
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
        margin: const EdgeInsets.symmetric(horizontal: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isNext ? scheme.secondaryContainer : null,
          borderRadius: BorderRadius.circular(18),
        ),
        child: _Columns(
          icon: IconBadge(
            icon,
            size: 38,
            filled: isNext,
            color: isPrayer ? null : scheme.secondary,
          ),
          name: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, style: style),
              ),
              if (isNext)
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l10n.nextPrayer, style: small),
                ),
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
