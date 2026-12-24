import 'package:material_ui/material_ui.dart';

import 'arabic_text.dart';
import 'geometric_pattern.dart';

/// Whether the text is so large that words need the room of the decorations.
bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(16) > 21;

/// An icon on a soft tint of its colour, or in white on the full colour.
class IconBadge extends StatelessWidget {
  const IconBadge(
    this.icon, {
    super.key,
    this.color,
    this.filled = false,
    this.size = 44,
  });

  final IconData icon;

  /// The theme's primary colour if null.
  final Color? color;
  final bool filled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = this.color ?? scheme.primary;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: filled ? color : color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(
          icon,
          size: size * 0.52,
          color: filled ? scheme.onPrimary : color,
        ),
      ),
    );
  }
}

/// A row that leads somewhere: badge, title, and optionally a line below.
class LinkTile extends StatelessWidget {
  const LinkTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.color,
    this.trailing = const Icon(Icons.chevron_right),
  });

  final IconData icon;
  final Color? color;
  final String title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final large = isLargeText(context);
    return ListTile(
      contentPadding: EdgeInsets.symmetric(
        horizontal: large ? 10 : 16,
        vertical: 6,
      ),
      horizontalTitleGap: large ? 10 : 16,
      leading: IconBadge(icon, color: color, size: large ? 34 : 44),
      title: Text(title),
      subtitle: subtitle,
      trailing: trailing,
      onTap: onTap,
    );
  }
}

/// A heading above a card or a group of cards.
class SectionHeading extends StatelessWidget {
  const SectionHeading(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const StarMark(),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    ],
  );
}

/// A value between a minus and a plus button.
class StepButtons extends StatelessWidget {
  const StepButtons({
    super.key,
    required this.value,
    required this.lessTooltip,
    required this.moreTooltip,
    required this.onLess,
    required this.onMore,
  });

  final Widget value;
  final String lessTooltip;
  final String moreTooltip;

  /// Null at the end of the range.
  final VoidCallback? onLess;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.filledTonal(
        icon: const Icon(Icons.remove),
        tooltip: lessTooltip,
        onPressed: onLess,
      ),
      Flexible(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: value,
        ),
      ),
      IconButton.filledTonal(
        icon: const Icon(Icons.add),
        tooltip: moreTooltip,
        onPressed: onMore,
      ),
    ],
  );
}

/// Arabic on a panel of its own, apart from the translation.
class ArabicPanel extends StatelessWidget {
  const ArabicPanel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainer,
      borderRadius: BorderRadius.circular(18),
    ),
    child: ArabicText(text, textAlign: TextAlign.center),
  );
}

/// A centred message where a page has nothing to list.
class EmptyMessage extends StatelessWidget {
  const EmptyMessage({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(28),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconBadge(icon, size: 72),
        const SizedBox(height: 16),
        Text(text, textAlign: TextAlign.center),
      ],
    ),
  );
}
