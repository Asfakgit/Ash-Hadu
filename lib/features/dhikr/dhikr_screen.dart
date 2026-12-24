import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../core/labels.dart';
import '../../core/theme.dart';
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
      body: PageList(
        children: [
          const _TasbihCard(),
          if (items != null && items.isEmpty)
            EmptyMessage(icon: Icons.menu_book_outlined, text: l10n.dhikrSoon),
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
                  color: category.color(Theme.of(context).brightness),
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

/// The counter, apart from the lists below it.
class _TasbihCard extends StatelessWidget {
  const _TasbihCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      child: GreenPattern(
        child: Material(
          type: MaterialType.transparency,
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            textColor: AppColors.cream,
            iconColor: AppColors.lightGold,
            leading: const Icon(Icons.touch_app_outlined, size: 36),
            title: Text(
              l10n.tasbih,
              style: const TextStyle(fontSize: 18, color: AppColors.cream),
            ),
            subtitle: Text(
              l10n.tapToCount,
              style: const TextStyle(color: AppColors.cream),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/dhikr/tasbih'),
          ),
        ),
      ),
    );
  }
}

class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.icon,
    required this.title,
    required this.path,
    this.color,
    this.done = 0,
    this.total,
  });

  final IconData icon;
  final Color? color;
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
      child: LinkTile(
        icon: icon,
        color: color,
        title: title,
        subtitle: switch (total) {
          null => null,
          final total => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.todayProgress(done, total)),
              const SizedBox(height: 6),
              LinearProgressIndicator(value: done / total, color: color),
            ],
          ),
        },
        trailing: Icon(
          total != null && done == total
              ? Icons.check_circle
              : Icons.chevron_right,
          color: total != null && done == total ? color : null,
        ),
        onTap: () => context.go('/dhikr/$path'),
      ),
    );
  }
}
