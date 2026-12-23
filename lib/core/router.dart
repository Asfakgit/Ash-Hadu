import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/alerts/alerts_screen.dart';
import '../domain/dhikr.dart';
import '../features/dhikr/dhikr_list_screen.dart';
import '../features/dhikr/dhikr_screen.dart';
import '../features/dhikr/tasbih_screen.dart';
import '../features/friday/friday_screen.dart';
import '../features/home/home_screen.dart';
import '../features/masjid/masjids_screen.dart';
import '../features/prayer/month_screen.dart';
import '../features/prayer/place_screen.dart';
import '../features/prayer/prayer_screen.dart';
import '../features/prayer/prayer_settings_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/app_shell.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          _branch('/home', const HomeScreen(), const {
            'place': PlaceScreen(),
            'masjids': MasjidsScreen(),
            'alerts': AlertsScreen(),
          }),
          _branch('/prayer', const PrayerScreen(), const {
            'place': PlaceScreen(),
            'masjids': MasjidsScreen(),
            'settings': PrayerSettingsScreen(),
            'month': MonthScreen(),
          }),
          _branch('/dhikr', const DhikrScreen(), {
            'tasbih': const TasbihScreen(),
            'favourites': const DhikrListScreen(),
            for (final category in DhikrCategory.values)
              category.name: DhikrListScreen(category: category),
          }),
          _branch('/friday', const FridayScreen(), const {
            'alerts': AlertsScreen(),
          }),
          _branch('/settings', const SettingsScreen(), const {
            'place': PlaceScreen(),
            'masjids': MasjidsScreen(),
            'prayer': PrayerSettingsScreen(),
            'alerts': AlertsScreen(),
          }),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _branch(
  String path,
  Widget screen, [
  Map<String, Widget> children = const {},
]) => StatefulShellBranch(
  routes: [
    GoRoute(
      path: path,
      builder: (_, _) => screen,
      routes: [
        for (final MapEntry(:key, :value) in children.entries)
          GoRoute(path: key, builder: (_, _) => value),
      ],
    ),
  ],
);
