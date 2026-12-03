import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skycast/core/router/app_router.dart';
import 'package:skycast/core/widgets/state_message.dart';
import 'package:skycast/features/cities/presentation/providers/cities_providers.dart';

/// Reorder (drag) and remove (swipe, with Undo) saved cities.
class ManageCitiesPage extends ConsumerWidget {
  const ManageCitiesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cities = ref.watch(savedCitiesProvider);
    final notifier = ref.read(savedCitiesProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Your cities')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.search),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add city'),
      ),
      body: cities.isEmpty
          ? StateMessage(
              icon: Icons.location_city_rounded,
              title: 'No saved cities',
              message: 'Add cities to swipe between them on the home screen.',
              actionLabel: 'Add city',
              onAction: () => context.push(AppRoutes.search),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 96),
              itemCount: cities.length,
              buildDefaultDragHandles: false,
              onReorder: notifier.reorder,
              itemBuilder: (context, i) {
                final city = cities[i];
                return Dismissible(
                  key: ValueKey(city),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    color: Theme.of(context).colorScheme.errorContainer,
                    child: const Icon(Icons.delete_outline_rounded),
                  ),
                  onDismissed: (_) {
                    notifier.remove(city);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text('${city.name} removed'),
                          action: SnackBarAction(
                            label: 'Undo',
                            onPressed: () => notifier.insertAt(i, city),
                          ),
                        ),
                      );
                  },
                  child: ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(city.name),
                    subtitle: Text(city.subtitle),
                    trailing: ReorderableDragStartListener(
                      index: i,
                      child: const Icon(Icons.drag_handle_rounded),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
