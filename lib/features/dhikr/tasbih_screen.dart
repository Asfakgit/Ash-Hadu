import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/settings_widgets.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/vibration.dart';
import 'dhikr_providers.dart';

class TasbihScreen extends ConsumerWidget {
  const TasbihScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (:count, :target) = ref.watch(tasbihProvider);
    final notifier = ref.read(tasbihProvider.notifier);
    final (shown, rounds) = target == 0 ? (count, 0) : _split(count, target);

    void tap() {
      final now = notifier.countOne();
      ref.read(vibrateProvider)(long: target != 0 && now % target == 0);
    }

    void reset() {
      notifier.setCount(0);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(l10n.counterReset),
            action: SnackBarAction(
              label: l10n.undo,
              onPressed: () => notifier.setCount(count),
            ),
          ),
        );
    }

    return AppPage(
      title: l10n.tasbih,
      actions: [
        IconButton(
          icon: const Icon(Icons.replay),
          tooltip: l10n.reset,
          onPressed: count == 0 ? null : reset,
        ),
      ],
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.target, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: [
                    for (final value in tasbihTargets)
                      ButtonSegment(
                        value: value,
                        label: SegmentLabel(
                          value == 0 ? l10n.noTarget : '$value',
                        ),
                      ),
                  ],
                  selected: {target},
                  onSelectionChanged: (s) => notifier.setTarget(s.first),
                ),
              ],
            ),
          ),
          // The whole remaining area counts, so there is no need to look.
          Expanded(
            child: Semantics(
              button: true,
              label: '${l10n.tapToCount}, $count',
              excludeSemantics: true,
              onTap: tap,
              child: InkWell(
                key: const Key('tasbih'),
                onTap: tap,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _Dial(shown: shown, target: target),
                          const SizedBox(height: 16),
                          if (target != 0) Text(l10n.rounds(rounds)),
                          Text(l10n.tapToCount),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// A finished round shows as 33, not 0, until the next tap.
  static (int, int) _split(int count, int target) {
    final rounds = count ~/ target;
    final rest = count % target;
    return (rest == 0 && count > 0 ? target : rest, rounds);
  }
}

class _Dial extends StatelessWidget {
  const _Dial({required this.shown, required this.target});

  final int shown;
  final int target;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 240,
    child: Stack(
      fit: StackFit.expand,
      children: [
        CircularProgressIndicator(
          value: target == 0 ? 1 : shown / target,
          strokeWidth: 10,
          color: AppColors.gold,
          backgroundColor: AppColors.gold.withValues(alpha: 0.2),
        ),
        Padding(
          padding: const EdgeInsets.all(44),
          child: FittedBox(
            child: Text(
              '$shown',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
