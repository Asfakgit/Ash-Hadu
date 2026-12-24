import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/labels.dart';
import '../../core/theme.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../prayer/prayer_providers.dart';

/// The colours of the sky through the day, dark enough for cream text.
enum _Sky {
  night(Color(0xFF06131B), Color(0xFF123A36)),
  dawn(Color(0xFF14263F), Color(0xFF80503F)),
  day(Color(0xFF0B3F44), Color(0xFF1B6A55)),
  afternoon(Color(0xFF12403B), Color(0xFF7D5A24)),
  dusk(Color(0xFF1B2145), Color(0xFF84403A));

  const _Sky(this.top, this.bottom);

  final Color top;
  final Color bottom;

  bool get hasStars => this == night || this == dawn || this == dusk;

  static _Sky at(DateTime now, PrayerDay day) {
    for (final (time, sky) in [
      (DayTime.isha, night),
      (DayTime.maghrib, dusk),
      (DayTime.asr, afternoon),
      (DayTime.sunrise, _Sky.day),
      (DayTime.fajr, dawn),
    ]) {
      if (!now.isBefore(day[time])) return sky;
    }
    return night;
  }
}

/// The top of Home: the next prayer and the time left, under a sky that
/// follows the time of day.
class SkyHeader extends StatelessWidget {
  const SkyHeader({
    super.key,
    required this.place,
    required this.now,
    required this.day,
    required this.next,
  });

  final Place place;
  final DateTime now;
  final PrayerDay day;
  final ({DayTime prayer, DateTime at}) next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final friday = place.clock(next.at).weekday == DateTime.friday;
    final sky = _Sky.at(now, day);
    return AnnotatedRegion(
      value: SystemUiOverlayStyle.light,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
        child: CustomPaint(
          painter: _SkyPainter(
            sky: sky,
            top: MediaQuery.paddingOf(context).top + _barHeight,
            marker: _markerPosition(now, day),
            stops: [
              for (final time in DayTime.values)
                if (time.isPrayer) _dayPosition(day[time], day),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: DefaultTextStyle.merge(
              style: const TextStyle(color: AppColors.cream),
              textAlign: TextAlign.center,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Bar(place: place),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 62, 24, 92),
                    child: Column(
                      children: [
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            next.prayer.labelOn(l10n, friday: friday),
                            style: text.headlineLarge?.copyWith(
                              color: AppColors.cream,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          place.formatTime(context, next.at),
                          style: text.titleLarge?.copyWith(
                            color: AppColors.cream,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(l10n.timeLeft),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _Countdown(until: next.at),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _barHeight = 64.0;

  static double _dayPosition(DateTime at, PrayerDay day) {
    final fajr = day[DayTime.fajr];
    return at.difference(fajr).inSeconds /
        day[DayTime.isha].difference(fajr).inSeconds;
  }

  /// How far the sun has moved from Fajr to Isha, or the moon from Isha to
  /// Fajr, taking the other night to be as long.
  static double _markerPosition(DateTime now, PrayerDay day) {
    final position = _dayPosition(now, day);
    if (position >= 0 && position < 1) return position;
    final isha = day[DayTime.isha];
    const wholeDay = Duration(days: 1);
    final night = wholeDay - isha.difference(day[DayTime.fajr]);
    final since = now.isBefore(isha)
        ? now.difference(isha.subtract(wholeDay))
        : now.difference(isha);
    return (since.inSeconds / night.inSeconds).clamp(0, 1).toDouble();
  }
}

/// Logo, name, and the place, which can be changed here.
class _Bar extends StatelessWidget {
  const _Bar({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: SkyHeader._barHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            const AppLogo(size: 36),
            const SizedBox(width: 10),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l10n.appName,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Flexible(
              flex: 2,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Tooltip(
                  message: l10n.chooseLocation,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.cream,
                      backgroundColor: Colors.white.withValues(alpha: 0.13),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      minimumSize: const Size(48, 40),
                      shape: const StadiumBorder(),
                    ),
                    onPressed: () => context.go('/home/place'),
                    icon: const Icon(Icons.location_on_outlined, size: 18),
                    label: Text(
                      place.label(l10n),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
          ],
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
      style: Theme.of(context).textTheme.displayMedium?.copyWith(
        color: AppColors.lightGold,
        fontWeight: FontWeight.bold,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  const _SkyPainter({
    required this.sky,
    required this.top,
    required this.marker,
    required this.stops,
  });

  final _Sky sky;

  /// Where the sun's path begins, below the bar.
  final double top;

  /// Of the sun or moon along its path, from 0 to 1.
  final double marker;

  /// Of the five prayers along the sun's path.
  final List<double> stops;

  static const _pathHeight = 84.0;

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawRect(
      all,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [sky.top, sky.bottom],
        ).createShader(all),
    );
    if (sky.hasStars) _stars(canvas, size);
    _sunPath(canvas, size);
    _skyline(canvas, size);
  }

  void _stars(Canvas canvas, Size size) {
    // The same stars every time.
    final random = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < size.width / 7; i++) {
      final at = Offset(
        random.nextDouble() * size.width,
        random.nextDouble() * size.height * 0.75,
      );
      paint.color = Colors.white.withValues(
        alpha: 0.12 + random.nextDouble() * 0.38,
      );
      canvas.drawCircle(at, 0.5 + random.nextDouble() * 0.9, paint);
    }
  }

  void _sunPath(Canvas canvas, Size size) {
    final radius = math.min(size.width / 2 - 26, 340.0);
    final centre = Offset(size.width / 2, top + 14 + _pathHeight);
    Offset at(double position) {
      final angle = math.pi * (1 + position);
      return centre +
          Offset(math.cos(angle) * radius, math.sin(angle) * _pathHeight);
    }

    final oval = Rect.fromCenter(
      center: centre,
      width: radius * 2,
      height: _pathHeight * 2,
    );
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.5
      ..color = AppColors.cream.withValues(alpha: 0.28);
    canvas.drawArc(oval, math.pi, math.pi, false, line);
    canvas.drawArc(
      oval,
      math.pi,
      math.pi * marker,
      false,
      line
        ..strokeWidth = 2.5
        ..color = AppColors.lightGold.withValues(alpha: 0.85),
    );
    final night = sky == _Sky.night;
    if (!night) {
      for (final stop in stops) {
        canvas.drawCircle(
          at(stop),
          3.5,
          Paint()
            ..color = stop <= marker ? AppColors.lightGold : AppColors.cream,
        );
      }
    }
    final centreOfMarker = at(marker);
    canvas.drawCircle(
      centreOfMarker,
      26,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.lightGold.withValues(alpha: 0.5),
            AppColors.lightGold.withValues(alpha: 0),
          ],
        ).createShader(Rect.fromCircle(center: centreOfMarker, radius: 26)),
    );
    final disc = Path()
      ..addOval(Rect.fromCircle(center: centreOfMarker, radius: 11));
    canvas.drawPath(
      night
          ? Path.combine(
              PathOperation.difference,
              disc,
              Path()..addOval(
                Rect.fromCircle(
                  center: centreOfMarker + const Offset(5, -4),
                  radius: 9.5,
                ),
              ),
            )
          : disc,
      Paint()..color = AppColors.lightGold,
    );
  }

  /// A masjid between coconut palms.
  void _skyline(Canvas canvas, Size size) {
    final ground = size.height;
    final far = Paint()..color = Colors.black.withValues(alpha: 0.16);
    final near = Paint()..color = Colors.black.withValues(alpha: 0.34);
    // Low hills behind.
    final hills = Path()..moveTo(0, ground);
    for (var x = 0.0; x <= size.width + 8; x += 8) {
      hills.lineTo(
        x,
        ground - 30 - 9 * math.sin(x / 61) - 6 * math.sin(x / 23 + 1),
      );
    }
    canvas.drawPath(hills..lineTo(size.width, ground), far);

    final middle = size.width / 2;
    canvas.drawRect(Rect.fromLTRB(0, ground - 9, size.width, ground), near);
    final masjid = Path()
      ..addRect(Rect.fromLTRB(middle - 62, ground - 34, middle + 62, ground));
    _dome(masjid, Offset(middle, ground - 34), 25);
    _dome(masjid, Offset(middle - 43, ground - 34), 12);
    _dome(masjid, Offset(middle + 43, ground - 34), 12);
    for (final side in [-1, 1]) {
      final x = middle + side * 76;
      masjid
        ..addRect(Rect.fromLTRB(x - 4, ground - 62, x + 4, ground))
        ..addRect(Rect.fromLTRB(x - 6.5, ground - 50, x + 6.5, ground - 47));
      _dome(masjid, Offset(x, ground - 62), 5);
    }
    canvas.drawPath(masjid, near);

    for (final (offset, height, lean) in [
      (-142.0, 50.0, -9.0),
      (-118.0, 36.0, 6.0),
      (128.0, 44.0, 8.0),
      (156.0, 56.0, -7.0),
      (-262.0, 46.0, 8.0),
      (274.0, 40.0, -8.0),
      (-420.0, 54.0, -8.0),
      (438.0, 48.0, 9.0),
    ]) {
      _palm(canvas, Offset(middle + offset, ground - 6), height, lean, near);
    }
  }

  /// A pointed dome standing on [base], with a finial.
  void _dome(Path path, Offset base, double radius) {
    final height = radius * 1.35;
    path
      ..moveTo(base.dx - radius, base.dy)
      ..cubicTo(
        base.dx - radius * 1.25,
        base.dy - height * 0.62,
        base.dx - radius * 0.35,
        base.dy - height * 0.8,
        base.dx,
        base.dy - height,
      )
      ..cubicTo(
        base.dx + radius * 0.35,
        base.dy - height * 0.8,
        base.dx + radius * 1.25,
        base.dy - height * 0.62,
        base.dx + radius,
        base.dy,
      )
      ..close()
      ..addRect(
        Rect.fromLTRB(
          base.dx - 0.8,
          base.dy - height - radius * 0.35,
          base.dx + 0.8,
          base.dy - height + 1,
        ),
      );
  }

  void _palm(
    Canvas canvas,
    Offset foot,
    double height,
    double lean,
    Paint fill,
  ) {
    final crown = foot + Offset(lean, -height);
    final stroke = Paint()
      ..color = fill.color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2.6;
    canvas.drawPath(
      Path()
        ..moveTo(foot.dx, foot.dy)
        ..quadraticBezierTo(foot.dx, foot.dy - height / 2, crown.dx, crown.dy),
      stroke,
    );
    final leaves = Path();
    for (final (dx, dy) in [
      (-17.0, 7.0),
      (-16.0, -3.0),
      (-8.0, -11.0),
      (8.0, -11.0),
      (16.0, -3.0),
      (17.0, 7.0),
    ]) {
      final tip = crown + Offset(dx, dy);
      leaves
        ..moveTo(crown.dx, crown.dy)
        ..quadraticBezierTo(
          crown.dx + dx * 0.55,
          crown.dy + dy - 9,
          tip.dx,
          tip.dy,
        )
        ..quadraticBezierTo(
          crown.dx + dx * 0.5,
          crown.dy + dy - 3,
          crown.dx,
          crown.dy,
        );
    }
    canvas.drawPath(leaves, fill);
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      old.sky != sky || old.top != top || old.marker != marker;
}
