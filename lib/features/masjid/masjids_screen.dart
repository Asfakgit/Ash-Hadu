import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../domain/masjid.dart';
import '../../l10n/app_localizations.dart';
import 'masjid_editor.dart';
import 'masjid_providers.dart';

/// Saved masjids: tap one to use its iqamah times.
class MasjidsScreen extends ConsumerWidget {
  const MasjidsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final masjids = ref.watch(masjidsProvider);
    void open([Masjid? masjid]) => Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => MasjidEditor(masjid: masjid)),
    );
    return AppPage(
      title: l10n.masjids,
      body: PageList(
        children: [
          if (masjids.items.isEmpty)
            EmptyMessage(icon: Icons.mosque_outlined, text: l10n.addMasjidWhy)
          else
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: RadioGroup<String>(
                groupValue: masjids.selected?.id,
                onChanged: (id) =>
                    ref.read(masjidsProvider.notifier).select(id!),
                child: Column(
                  children: [
                    for (final masjid in masjids.items)
                      RadioListTile(
                        value: masjid.id,
                        title: Text(masjid.name),
                        secondary: IconButton(
                          icon: const Icon(Icons.edit_outlined),
                          tooltip: '${l10n.editMasjid}: ${masjid.name}',
                          onPressed: () => open(masjid),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          FilledButton.icon(
            onPressed: open,
            icon: const Icon(Icons.add),
            label: Text(l10n.addMasjid),
          ),
        ],
      ),
    );
  }
}
