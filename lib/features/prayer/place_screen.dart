import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/app_page.dart';
import '../../core/app_widgets.dart';
import '../../domain/place.dart';
import '../../l10n/app_localizations.dart';
import '../../services/location_service.dart';
import 'prayer_providers.dart';

/// Pick a town from the list, or use GPS once.
class PlaceScreen extends ConsumerStatefulWidget {
  const PlaceScreen({super.key});

  @override
  ConsumerState<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends ConsumerState<PlaceScreen> {
  String _query = '';
  bool _locating = false;
  LocationProblem? _problem;

  void _choose(Place place) {
    ref.read(placeProvider.notifier).set(place);
    context.pop();
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _problem = null;
    });
    LocationProblem? problem;
    try {
      final position = await ref.read(locationServiceProvider).locate();
      final districts = await ref.read(districtsProvider.future);
      if (mounted) {
        _choose(gpsPlace(position.latitude, position.longitude, districts));
      }
      return;
    } on LocationException catch (e) {
      problem = e.problem;
    } on Exception {
      problem = LocationProblem.notFound;
    }
    if (mounted) {
      setState(() {
        _locating = false;
        _problem = problem;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final english = l10n.localeName == 'en';
    final query = _query.trim().toLowerCase();
    bool matches(String ml, String en) =>
        ml.contains(query) || en.toLowerCase().contains(query);

    final sections = [
      for (final d in ref.watch(districtsProvider).value ?? const <District>[])
        (
          name: english ? d.en : d.ml,
          // A matching district shows all of its towns.
          towns: matches(d.ml, d.en)
              ? d.towns
              : d.towns.where((t) => matches(t.townMl!, t.townEn!)).toList(),
        ),
    ].where((s) => s.towns.isNotEmpty).toList();

    return AppPage(
      title: l10n.chooseLocation,
      body: PageList(
        children: [
          FilledButton.icon(
            onPressed: _locating ? null : _locate,
            icon: _locating
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location),
            label: Text(_locating ? l10n.findingLocation : l10n.useGps),
          ),
          if (_problem case final problem?) _ProblemCard(problem: problem),
          const SizedBox(height: 16),
          TextField(
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              labelText: l10n.searchTown,
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          if (sections.isEmpty && query.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.noTownFound, textAlign: TextAlign.center),
            ),
          for (final section in sections) ...[
            Padding(
              padding: const EdgeInsets.only(top: 24, bottom: 10),
              child: SectionHeading(section.name),
            ),
            Card(
              child: Column(
                children: [
                  for (final (index, town) in section.towns.indexed) ...[
                    if (index > 0) const Divider(indent: 16, endIndent: 16),
                    ListTile(
                      title: Text(english ? town.townEn! : town.townMl!),
                      trailing: const Icon(Icons.chevron_right, size: 20),
                      onTap: () => _choose(town),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProblemCard extends ConsumerWidget {
  const _ProblemCard({required this.problem});

  final LocationProblem problem;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Card(
      margin: const EdgeInsets.only(top: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(switch (problem) {
              LocationProblem.serviceOff => l10n.locationServiceOff,
              LocationProblem.denied ||
              LocationProblem.deniedForever => l10n.locationDenied,
              LocationProblem.notFound => l10n.locationNotFound,
            }),
            if (problem == LocationProblem.serviceOff ||
                problem == LocationProblem.deniedForever)
              TextButton(
                onPressed: () =>
                    ref.read(locationServiceProvider).openSettings(problem),
                child: Text(l10n.openPhoneSettings),
              ),
          ],
        ),
      ),
    );
  }
}
