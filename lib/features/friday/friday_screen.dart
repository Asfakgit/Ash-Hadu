import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../l10n/app_localizations.dart';

class FridayScreen extends StatelessWidget {
  const FridayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppPage(
      title: l10n.tabFriday,
      body: Center(child: Text(l10n.notBuiltYet)),
    );
  }
}
