import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/labels.dart';
import '../../domain/hijri_date.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import 'day_widgets.dart';
import 'prayer_providers.dart';

/// Adhan times for every day of a month.
class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key});

  @override
  ConsumerState<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends ConsumerState<MonthScreen> {
  /// Months away from the current one.
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = ref.watch(placeProvider);
    if (place == null) {
      return AppPage(
        title: l10n.monthlyTimetable,
        body: const ChoosePlace(tab: '/prayer'),
      );
    }
    final today = place.clock(ref.watch(minuteProvider));
    final month = DateTime.utc(today.year, today.month + _offset);
    final settings = ref.watch(prayerSettingsProvider);
    return AppPage(
      title: l10n.monthlyTimetable,
      actions: [
        if (_offset != 0)
          IconButton(
            icon: const Icon(Icons.today),
            tooltip: l10n.currentMonth,
            onPressed: () => setState(() => _offset = 0),
          ),
      ],
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              _MonthHeader(
                month: month,
                place: place,
                hijriAdjustment: settings.hijriAdjustment,
                onMove: (by) => setState(() => _offset += by),
              ),
              Expanded(
                child: _MonthTable(
                  // A new month starts from its own scroll position.
                  key: ValueKey(month),
                  month: month,
                  today: today,
                  place: place,
                  settings: settings,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

int _daysIn(DateTime month) => DateTime.utc(month.year, month.month + 1, 0).day;

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.month,
    required this.place,
    required this.hijriAdjustment,
    required this.onMove,
  });

  final DateTime month;
  final Place place;
  final int hijriAdjustment;
  final ValueChanged<int> onMove;

  /// The Hijri months this month covers, such as "Rajab – Sha'ban 1448".
  String? _hijriMonths(AppLocalizations l10n) {
    final first = hijriDate(month, adjustment: hijriAdjustment);
    final last = hijriDate(
      DateTime.utc(month.year, month.month, _daysIn(month)),
      adjustment: hijriAdjustment,
    );
    if (first == null || last == null) return null;
    final names = l10n.hijriMonths.split('|');
    final (from, to) = (names[first.month - 1], names[last.month - 1]);
    if (first.year != last.year) {
      return '$from ${first.year} – $to ${last.year}';
    }
    return first.month == last.month
        ? '$from ${first.year}'
        : '$from – $to ${last.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final hijri = _hijriMonths(l10n);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          IconButton.filledTonal(
            icon: const Icon(Icons.chevron_left),
            tooltip: l10n.previousMonth,
            onPressed: () => onMove(-1),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  DateFormat('MMMM y', l10n.localeName).format(month),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                for (final line in [?hijri, place.label(l10n)])
                  Text(
                    line,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          IconButton.filledTonal(
            icon: const Icon(Icons.chevron_right),
            tooltip: l10n.nextMonth,
            onPressed: () => onMove(1),
          ),
        ],
      ),
    );
  }
}

class _MonthTable extends StatefulWidget {
  const _MonthTable({
    super.key,
    required this.month,
    required this.today,
    required this.place,
    required this.settings,
  });

  final DateTime month;
  final DateTime today;
  final Place place;
  final PrayerSettings settings;

  @override
  State<_MonthTable> createState() => _MonthTableState();
}

class _MonthTableState extends State<_MonthTable> {
  ScrollController? _scroll;

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  bool get _isCurrentMonth =>
      widget.today.year == widget.month.year &&
      widget.today.month == widget.month.month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // Large text makes the table wider than the screen; it then scrolls
    // sideways instead of shrinking the times.
    final scaler = MediaQuery.textScalerOf(context);
    final cell = scaler.scale(13) / 13 * 48;
    final rowHeight = scaler.scale(13) / 13 * 44;
    _scroll ??= ScrollController(
      // Today a few rows down, so that the previous days are visible too.
      initialScrollOffset: _isCurrentMonth
          ? math.max(0, widget.today.day - 4) * rowHeight
          : 0,
    );
    final bold = TextStyle(
      fontSize: 12,
      color: scheme.primary,
      fontWeight: FontWeight.bold,
    );
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: SizedBox(
          width: math.max(
            box.maxWidth,
            cell * (DayTime.values.length + _dateFlex / _timeFlex),
          ),
          child: Column(
            children: [
              Container(
                color: scheme.surfaceContainer,
                height: rowHeight,
                child: _Cells([
                  Text(l10n.dateColumn, style: bold),
                  for (final time in DayTime.values)
                    Text(
                      time == DayTime.sunrise
                          ? l10n.sunriseShort
                          : time.label(l10n),
                      style: bold,
                    ),
                ]),
              ),
              Expanded(
                child: ListView.builder(
                  controller: _scroll,
                  itemExtent: rowHeight,
                  itemCount: _daysIn(widget.month),
                  itemBuilder: (context, index) => _DayRow(
                    day: calculatePrayerDay(
                      DateTime.utc(
                        widget.month.year,
                        widget.month.month,
                        index + 1,
                      ),
                      widget.place,
                      widget.settings,
                    ),
                    place: widget.place,
                    hijriAdjustment: widget.settings.hijriAdjustment,
                    isToday: _isCurrentMonth && widget.today.day == index + 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({
    required this.day,
    required this.place,
    required this.hijriAdjustment,
    required this.isToday,
  });

  final PrayerDay day;
  final Place place;
  final int hijriAdjustment;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = isToday ? scheme.onSecondaryContainer : scheme.onSurface;
    final style = TextStyle(
      fontSize: 13,
      color: color,
      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
    );
    final hijri = hijriDate(day.date, adjustment: hijriAdjustment);
    return Semantics(
      container: true,
      explicitChildNodes: false,
      label: [
        DateFormat.MMMMEEEEd(l10n.localeName).format(day.date),
        for (final time in DayTime.values)
          '${time.labelOn(l10n, friday: day.isFriday)} '
              '${place.formatTime(context, day[time])}',
      ].join(', '),
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isToday
                ? scheme.secondaryContainer
                : day.isFriday
                ? scheme.primary.withValues(alpha: 0.1)
                : null,
            border: Border(
              bottom: BorderSide(
                color: scheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          child: _Cells([
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${day.date.day} '
                  '${DateFormat.E(l10n.localeName).format(day.date)}',
                  style: style.copyWith(
                    fontSize: 12,
                    fontWeight: day.isFriday || isToday
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                ),
                if (hijri != null)
                  Text(
                    '${hijri.day}',
                    style: TextStyle(
                      fontSize: 11,
                      color: color.withValues(alpha: 0.7),
                    ),
                  ),
              ],
            ),
            for (final time in DayTime.values)
              Text(place.formatShortTime(context, day[time]), style: style),
          ]),
        ),
      ),
    );
  }
}

const _dateFlex = 3;
const _timeFlex = 2;

/// A wider date column and equal time columns, whose contents shrink to fit rather than wrap.
class _Cells extends StatelessWidget {
  const _Cells(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final (index, child) in children.indexed)
        Expanded(
          flex: index == 0 ? _dateFlex : _timeFlex,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 3),
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        ),
    ],
  );
}
