import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/labels.dart';
import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import 'day_widgets.dart';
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
      body: place == null
          ? const ChoosePlace(tab: '/prayer')
          : _Today(place: place),
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = place.clock(ref.watch(minuteProvider));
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
        const MasjidCard(tab: '/prayer'),
        const SizedBox(height: 8),
        TodayTable(place: place),
        const SizedBox(height: 8),
        Card(
          child: ListTile(
            leading: const Icon(Icons.calendar_month_outlined),
            title: Text(l10n.monthlyTimetable),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/prayer/month'),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text(
            ref.watch(prayerSettingsProvider).method.label(l10n),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }
}
