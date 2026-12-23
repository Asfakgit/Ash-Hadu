import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/labels.dart';
import '../../core/settings_widgets.dart';
import '../../domain/masjid.dart';
import '../../domain/place.dart';
import '../../domain/prayer_calculator.dart';
import '../../l10n/app_localizations.dart';
import '../prayer/prayer_providers.dart';
import 'masjid_providers.dart';

/// Adds a masjid, or edits [masjid].
class MasjidEditor extends ConsumerStatefulWidget {
  const MasjidEditor({super.key, this.masjid});

  final Masjid? masjid;

  @override
  ConsumerState<MasjidEditor> createState() => _MasjidEditorState();
}

class _MasjidEditorState extends ConsumerState<MasjidEditor> {
  late final _name = TextEditingController(text: widget.masjid?.name);
  late final _rules = {...widget.masjid?.rules ?? defaultIqamahRules};
  late int? _khutbah = widget.masjid?.khutbah;
  late int? _jumuah = widget.masjid?.jumuah;
  bool _nameMissing = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _changed =>
      _name.text.trim() != (widget.masjid?.name ?? '') ||
      !mapEquals(_rules, widget.masjid?.rules ?? defaultIqamahRules) ||
      _khutbah != widget.masjid?.khutbah ||
      _jumuah != widget.masjid?.jumuah;

  bool get _fridayOrderWrong => switch ((_khutbah, _jumuah)) {
    (final khutbah?, final jumuah?) => khutbah >= jumuah,
    _ => false,
  };

  void _save() {
    final name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _nameMissing = true);
      return;
    }
    if (_fridayOrderWrong) return;
    ref
        .read(masjidsProvider.notifier)
        .save(
          Masjid(
            id:
                widget.masjid?.id ??
                DateTime.now().microsecondsSinceEpoch.toString(),
            name: name,
            rules: _rules,
            khutbah: _khutbah,
            jumuah: _jumuah,
          ),
        );
    Navigator.of(context).pop();
  }

  Future<bool> _confirm(String question, String yes, String no) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          content: Text(question),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(no),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(yes),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _delete(Masjid masjid) async {
    final l10n = AppLocalizations.of(context);
    if (await _confirm(
          l10n.deleteMasjid(masjid.name),
          l10n.delete,
          l10n.cancel,
        ) &&
        mounted) {
      ref.read(masjidsProvider.notifier).remove(masjid.id);
      Navigator.of(context).pop();
    }
  }

  Future<int?> _pickTime(int initial) async {
    final l10n = AppLocalizations.of(context);
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      helpText: l10n.chooseTime,
      cancelText: l10n.cancel,
      confirmText: l10n.ok,
      hourLabelText: l10n.hour,
      minuteLabelText: l10n.minute,
      errorInvalidText: l10n.invalidTime,
      // Flutter's Malayalam picker always uses 24 hours. The English one
      // follows the phone's setting, and its texts are replaced above.
      builder: (context, child) => Localizations.override(
        context: context,
        locale: const Locale('en'),
        child: child,
      ),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = ref.watch(placeProvider);
    final today = place == null
        ? null
        : calculatePrayerDay(
            place.clock(ref.watch(minuteProvider)),
            place,
            ref.watch(prayerSettingsProvider),
          );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final navigator = Navigator.of(context);
        if (!_changed ||
            await _confirm(
              l10n.discardChanges,
              l10n.discard,
              l10n.keepEditing,
            )) {
          if (mounted) navigator.pop();
        }
      },
      child: AppPage(
        title: widget.masjid == null ? l10n.addMasjid : l10n.editMasjid,
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: l10n.masjidName,
                errorText: _nameMissing ? l10n.nameRequired : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) {
                if (_nameMissing) setState(() => _nameMissing = false);
              },
            ),
            const SizedBox(height: 16),
            for (final prayer in defaultIqamahRules.keys)
              _RuleSection(
                prayer: prayer,
                rule: _rules[prayer]!,
                today: today,
                place: place,
                pickTime: _pickTime,
                onChanged: (rule) => setState(() => _rules[prayer] = rule),
              ),
            SettingsSection(
              title: l10n.jumuah,
              children: [
                _FridayTime(
                  label: l10n.khutbah,
                  minute: _khutbah,
                  onPick: () async {
                    final time = await _pickTime(_khutbah ?? 12 * 60 + 30);
                    if (time != null && mounted) {
                      setState(() => _khutbah = time);
                    }
                  },
                  onClear: () => setState(() => _khutbah = null),
                ),
                _FridayTime(
                  label: l10n.jumuahPrayer,
                  minute: _jumuah,
                  onPick: () async {
                    final time = await _pickTime(_jumuah ?? 13 * 60);
                    if (time != null && mounted) {
                      setState(() => _jumuah = time);
                    }
                  },
                  onClear: () => setState(() => _jumuah = null),
                ),
                if (_fridayOrderWrong) _Warning(l10n.khutbahOrder),
              ],
            ),
            FilledButton(onPressed: _save, child: Text(l10n.save)),
            if (widget.masjid case final masjid?)
              TextButton(
                onPressed: () => _delete(masjid),
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                child: Text(l10n.delete),
              ),
          ],
        ),
      ),
    );
  }
}

class _RuleSection extends StatelessWidget {
  const _RuleSection({
    required this.prayer,
    required this.rule,
    required this.today,
    required this.place,
    required this.pickTime,
    required this.onChanged,
  });

  final DayTime prayer;
  final IqamahRule rule;

  /// Null, like [place], until the user has chosen a location.
  final PrayerDay? today;
  final Place? place;
  final Future<int?> Function(int initial) pickTime;
  final ValueChanged<IqamahRule> onChanged;

  /// Today's iqamah under the current rule, as minutes after midnight.
  int _currentMinute() {
    if ((today, place) case (final day?, final place?)) {
      final at = place.clock(day[prayer]);
      final adhan = at.hour * 60 + at.minute;
      return switch (rule) {
        AfterAdhan(:final minutes) => (adhan + minutes) % (24 * 60),
        FixedTime(:final minuteOfDay) => minuteOfDay,
      };
    }
    return switch (prayer) {
      DayTime.fajr => 5 * 60 + 30,
      DayTime.asr => 16 * 60,
      DayTime.maghrib => 18 * 60 + 30,
      DayTime.isha => 20 * 60,
      _ => 13 * 60,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final name = prayer.label(l10n);
    return SettingsSection(
      title: name,
      children: [
        SegmentedButton<bool>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: false, label: SegmentLabel(l10n.afterAdhan)),
            ButtonSegment(value: true, label: SegmentLabel(l10n.fixedTime)),
          ],
          selected: {rule is FixedTime},
          onSelectionChanged: (s) => onChanged(
            s.first ? FixedTime(_currentMinute()) : defaultIqamahRules[prayer]!,
          ),
        ),
        const SizedBox(height: 8),
        switch (rule) {
          AfterAdhan(:final minutes) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline),
                tooltip: l10n.fewerMinutes(name),
                onPressed: minutes > 0
                    ? () => onChanged(AfterAdhan(minutes - 1))
                    : null,
              ),
              Flexible(child: Text(l10n.minutesAfter(minutes))),
              IconButton(
                icon: const Icon(Icons.add_circle_outline),
                tooltip: l10n.moreMinutes(name),
                onPressed: minutes < maxIqamahDelay
                    ? () => onChanged(AfterAdhan(minutes + 1))
                    : null,
              ),
            ],
          ),
          FixedTime(:final minuteOfDay) => TextButton.icon(
            icon: const Icon(Icons.schedule),
            label: Text(formatMinuteOfDay(context, minuteOfDay)),
            onPressed: () async {
              final time = await pickTime(minuteOfDay);
              if (time != null) onChanged(FixedTime(time));
            },
          ),
        },
        if ((today, place) case (final day?, final place?)) ...[
          if (iqamahTime(
                Masjid(id: '', name: '', rules: {prayer: rule}),
                prayer,
                day,
                place,
                ignoreFriday: true,
              )
              case final iqamah?)
            iqamah.isBefore(day[prayer])
                ? _Warning(
                    l10n.beforeAdhan(place.formatTime(context, day[prayer])),
                  )
                : Text(
                    l10n.todayAt(place.formatTime(context, iqamah)),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
        ],
      ],
    );
  }
}

class _FridayTime extends StatelessWidget {
  const _FridayTime({
    required this.label,
    required this.minute,
    required this.onPick,
    required this.onClear,
  });

  final String label;
  final int? minute;
  final VoidCallback onPick;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(
        minute == null ? l10n.notSet : formatMinuteOfDay(context, minute!),
      ),
      trailing: minute == null
          ? const Icon(Icons.schedule)
          : IconButton(
              icon: const Icon(Icons.close),
              tooltip: '$label: ${l10n.clear}',
              onPressed: onClear,
            ),
      onTap: onPick,
    );
  }
}

class _Warning extends StatelessWidget {
  const _Warning(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(color: Theme.of(context).colorScheme.error),
  );
}
