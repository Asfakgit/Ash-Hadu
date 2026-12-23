import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/labels.dart';
import '../../domain/dhikr.dart';
import '../../l10n/app_localizations.dart';
import 'dhikr_providers.dart';

class DhikrScreen extends ConsumerWidget {
  const DhikrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(dhikrProvider).value;
    final counts = ref.watch(dhikrCountsProvider);
    return AppPage(
      title: l10n.tabDhikr,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _LinkCard(
            icon: Icons.touch_app_outlined,
            title: l10n.tasbih,
            path: 'tasbih',
          ),
          if (items != null && items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(l10n.dhikrSoon, textAlign: TextAlign.center),
            ),
          if (items != null && items.isNotEmpty) ...[
            _LinkCard(
              icon: Icons.star_outline,
              title: l10n.favourites,
              path: 'favourites',
            ),
            for (final category in DhikrCategory.values)
              if (items.where((d) => d.category == category).toList()
                  case final inCategory when inCategory.isNotEmpty)
                _LinkCard(
                  icon: category.icon,
                  title: category.label(l10n),
                  path: category.name,
                  done: inCategory
                      .where((d) => (counts[d.id] ?? 0) >= d.repeat)
                      .length,
                  total: inCategory.length,
                ),
          ],
        ],
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.path,
    this.done = 0,
    this.total,
  });

  final IconData icon;
  final String title;
  final String path;
  final int done;

  /// Null if there is no daily progress to show.
  final int? total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title),
        subtitle: switch (total) {
          null => null,
          final total => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.todayProgress(done, total)),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: done / total),
            ],
          ),
        },
        trailing: Icon(
          total != null && done == total
              ? Icons.check_circle
              : Icons.chevron_right,
        ),
        onTap: () => context.go('/dhikr/$path'),
      ),
    );
  }
}
