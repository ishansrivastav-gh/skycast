import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skycast/core/errors/failure.dart';
import 'package:skycast/core/utils/debouncer.dart';
import 'package:skycast/core/widgets/state_message.dart';
import 'package:skycast/features/cities/domain/entities/city.dart';
import 'package:skycast/features/cities/presentation/providers/cities_providers.dart';
import 'package:skycast/features/settings/presentation/settings_providers.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final Debouncer _debouncer = Debouncer();

  @override
  void dispose() {
    _debouncer.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() {}); // Updates the clear button.
    _debouncer.run(() {
      if (!mounted) return;
      ref.read(searchQueryProvider.notifier).state = value.trim();
    });
  }

  Future<void> _select(City city) async {
    final useLocation = ref.read(settingsProvider).useDeviceLocation;
    final index = await ref.read(savedCitiesProvider.notifier).add(city);
    await ref.read(recentSearchesProvider.notifier).add(city);
    ref.read(selectedPageProvider.notifier).state =
        index + (useLocation ? 1 : 0);
    if (mounted) context.pop();
  }

  Future<void> _useLocation() async {
    await ref.read(settingsProvider.notifier).setUseDeviceLocation(true);
    ref.read(selectedPageProvider.notifier).state = 0;
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final query = ref.watch(searchQueryProvider);
    final useLocation =
        ref.watch(settingsProvider.select((s) => s.useDeviceLocation));

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            key: const Key('search_field'),
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: (v) {
              _debouncer.cancel();
              ref.read(searchQueryProvider.notifier).state = v.trim();
            },
            decoration: InputDecoration(
              hintText: 'Search city (e.g. Chennai)',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _controller.clear();
                        _onChanged('');
                      },
                    ),
            ),
          ),
        ),
      ),
      body: query.length < 2
          ? _RecentAndLocation(
              showLocationTile: !useLocation,
              onUseLocation: _useLocation,
              onSelect: _select,
            )
          : _Results(onSelect: _select),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.onSelect});

  final ValueChanged<City> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final results = ref.watch(searchResultsProvider);
    final saved = ref.watch(savedCitiesProvider);

    return results.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => StateMessage(
        icon: Icons.wifi_off_rounded,
        title: 'Search failed',
        message: e is Failure ? e.message : 'Please try again.',
        actionLabel: 'Retry',
        onAction: () => ref.invalidate(searchResultsProvider),
      ),
      data: (cities) {
        if (cities.isEmpty) {
          return const StateMessage(
            icon: Icons.location_searching_rounded,
            title: 'No cities found',
            message: 'Check the spelling or try a nearby bigger city.',
          );
        }
        return ListView.separated(
          itemCount: cities.length,
          separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, i) {
            final city = cities[i];
            final isSaved = saved.contains(city);
            return ListTile(
              leading: const CircleAvatar(child: Icon(Icons.location_city)),
              title: Text(city.name),
              subtitle: Text(city.subtitle),
              trailing: isSaved
                  ? const Icon(Icons.check_circle_rounded)
                  : const Icon(Icons.add_rounded),
              onTap: () => onSelect(city),
            );
          },
        );
      },
    );
  }
}

class _RecentAndLocation extends ConsumerWidget {
  const _RecentAndLocation({
    required this.showLocationTile,
    required this.onUseLocation,
    required this.onSelect,
  });

  final bool showLocationTile;
  final VoidCallback onUseLocation;
  final ValueChanged<City> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider).items;
    final theme = Theme.of(context);

    return ListView(
      children: [
        if (showLocationTile)
          ListTile(
            leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primaryContainer,
              child: const Icon(Icons.my_location_rounded),
            ),
            title: const Text('Use my current location'),
            subtitle: const Text('Shows weather wherever you are'),
            onTap: onUseLocation,
          ),
        if (recent.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 4),
            child: Row(
              children: [
                Text('Recent searches', style: theme.textTheme.titleSmall),
                const Spacer(),
                TextButton(
                  onPressed: () =>
                      ref.read(recentSearchesProvider.notifier).clear(),
                  child: const Text('Clear'),
                ),
              ],
            ),
          ),
          for (final city in recent)
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: Text(city.name),
              subtitle: Text(city.subtitle),
              trailing: IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.close_rounded),
                onPressed: () =>
                    ref.read(recentSearchesProvider.notifier).remove(city),
              ),
              onTap: () => onSelect(city),
            ),
        ] else
          const Padding(
            padding: EdgeInsets.only(top: 48),
            child: StateMessage(
              icon: Icons.search_rounded,
              title: 'Find a city',
              message: 'Type at least 2 letters to search worldwide.',
            ),
          ),
      ],
    );
  }
}
