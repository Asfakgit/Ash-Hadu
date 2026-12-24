import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../core/labels.dart';
import '../../core/unverified_banner.dart';
import '../../domain/dhikr.dart';
import '../../l10n/app_localizations.dart';
import '../../services/vibration.dart';
import 'dhikr_providers.dart';

/// The items of one [category], or the favourites if it is null.
class DhikrListScreen extends ConsumerWidget {
  const DhikrListScreen({super.key, this.category});

  final DhikrCategory? category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(dhikrProvider).value ?? const [];
    final favourites = ref.watch(favouritesProvider);
    final items = [
      for (final dhikr in all)
        if (category == null
            ? favourites.contains(dhikr.id)
            : dhikr.category == category)
          dhikr,
    ];
    return AppPage(
      title: category?.label(l10n) ?? l10n.favourites,
      body: items.isEmpty && category == null
          ? Center(
              child: SingleChildScrollView(
                child: EmptyMessage(
                  icon: Icons.star_outline,
                  text: l10n.noFavourites,
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, box) => ListView.builder(
                padding: PageList.padding(box.maxWidth),
                itemCount: items.length,
                itemBuilder: (context, index) => _DhikrCard(
                  key: ValueKey(items[index].id),
                  dhikr: items[index],
                ),
              ),
            ),
    );
  }
}

class _DhikrCard extends ConsumerWidget {
  const _DhikrCard({super.key, required this.dhikr});

  final Dhikr dhikr;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final count = ref.watch(
      dhikrCountsProvider.select((counts) => counts[dhikr.id] ?? 0),
    );
    final counts = ref.read(dhikrCountsProvider.notifier);
    final favourite = ref.watch(favouritesProvider).contains(dhikr.id);
    final done = count >= dhikr.repeat;
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!dhikr.text.verified) const UnverifiedBanner(),
            Row(
              children: [
                Expanded(
                  child: SectionHeading(
                    l10n.localeName == 'ml' ? dhikr.titleMl : dhikr.titleEn,
                  ),
                ),
                IconButton(
                  icon: Icon(favourite ? Icons.star : Icons.star_outline),
                  color: theme.colorScheme.secondary,
                  tooltip: favourite ? l10n.removeFavourite : l10n.addFavourite,
                  onPressed: () =>
                      ref.read(favouritesProvider.notifier).toggle(dhikr.id),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ArabicPanel(dhikr.text.arabic),
            const SizedBox(height: 12),
            Text(
              dhikr.text.transliteration,
              style: TextStyle(color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 8),
            Text(dhikr.text.meaning),
            const SizedBox(height: 8),
            Text(
              l10n.source(dhikr.text.reference),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            if (dhikr.repeat > 1) ...[
              LinearProgressIndicator(value: count / dhikr.repeat),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                IconButton.filledTonal(
                  icon: const Icon(Icons.replay),
                  tooltip: l10n.reset,
                  onPressed: count == 0 ? null : () => counts.set(dhikr.id, 0),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(56),
                      disabledForegroundColor: theme.colorScheme.primary,
                    ),
                    onPressed: done
                        ? null
                        : () {
                            final now = counts.countOne(dhikr);
                            ref.read(vibrateProvider)(
                              long: now == dhikr.repeat,
                            );
                          },
                    child: FittedBox(
                      child: Text(
                        done ? l10n.done : '$count / ${dhikr.repeat}',
                        semanticsLabel: done
                            ? l10n.done
                            : '${l10n.tapToCount}, $count / ${dhikr.repeat}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
