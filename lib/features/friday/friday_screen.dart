import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../core/labels.dart';
import '../../core/settings_widgets.dart';
import '../../core/unverified_banner.dart';
import '../../domain/alerts.dart';
import '../../domain/friday.dart';
import '../../domain/sourced_text.dart';
import '../../l10n/app_localizations.dart';
import '../alerts/alert_providers.dart';
import 'friday_providers.dart';
import 'share_card.dart';

class FridayScreen extends ConsumerWidget {
  const FridayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final friday = ref.watch(upcomingFridayProvider);
    final done = ref.watch(fridayTasksProvider);
    final hadiths = ref.watch(hadithsProvider).value;
    final alerts = ref.watch(alertSettingsProvider);
    return AppPage(
      title: l10n.tabFriday,
      body: PageList(
        children: [
          SettingsSection(
            title: l10n.fridayChecklist,
            children: [
              Text(DateFormat.yMMMMEEEEd(l10n.localeName).format(friday)),
              const SizedBox(height: 12),
              Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: LinearProgressIndicator(
                      value: done.length / FridayTask.values.length,
                    ),
                  ),
                  Text(
                    '${done.length}/${FridayTask.values.length}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              for (final task in FridayTask.values)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  title: Text(task.label(l10n)),
                  value: done.contains(task),
                  onChanged: (_) =>
                      ref.read(fridayTasksProvider.notifier).toggle(task),
                ),
            ],
          ),
          Card(
            margin: const EdgeInsets.only(bottom: 16),
            child: LinkTile(
              icon: alerts.friday.icon,
              title: l10n.fridayReminder,
              subtitle: Text(
                alerts.friday == AlertMode.off
                    ? alerts.friday.label(l10n)
                    : formatMinuteOfDay(context, alerts.fridayMinute),
              ),
              onTap: () => context.go('/friday/alerts'),
            ),
          ),
          if (hadiths != null && hadiths.isEmpty)
            EmptyMessage(
              icon: Icons.menu_book_outlined,
              text: l10n.hadithsSoon,
            ),
          for (final hadith in hadiths ?? const <SourcedText>[])
            _HadithCard(key: ValueKey(hadith.id), hadith: hadith),
        ],
      ),
    );
  }
}

class _HadithCard extends StatelessWidget {
  const _HadithCard({super.key, required this.hadith});

  final SourcedText hadith;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!hadith.verified) const UnverifiedBanner(),
            ArabicPanel(hadith.arabic),
            const SizedBox(height: 12),
            if (hadith.transliteration.isNotEmpty) ...[
              Text(
                hadith.transliteration,
                style: TextStyle(color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 8),
            ],
            Text(hadith.meaning),
            const SizedBox(height: 8),
            Text(
              l10n.source(hadith.reference),
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton.icon(
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.shareImage),
                onPressed: () => showSharePreview(context, hadith),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
