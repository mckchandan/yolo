import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../done/providers/done_provider.dart';

class DoneTab extends ConsumerWidget {
  const DoneTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final doneList = ref.watch(doneNotifierProvider);
    final totalScore =
        doneList.fold(0.0, (sum, item) => sum + item.rarityScoreAtCompletion);

    return Scaffold(
      appBar: AppBar(title: const Text('Done')),
      body: doneList.isEmpty
          ? const _EmptyDone()
          : Column(
              children: [
                // Aggregate stats card
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _StatCell(label: 'Done', value: '${doneList.length}'),
                          _StatCell(
                              label: 'Points',
                              value: totalScore.toStringAsFixed(1)),
                          const _StatCell(label: 'Rank', value: '—'),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: doneList.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final item = doneList[i];
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: item.thumbnailUrl.isNotEmpty
                              ? Image.network(item.thumbnailUrl,
                                  width: 56, height: 56, fit: BoxFit.cover)
                              : const SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: Icon(Icons.check_circle)),
                        ),
                        title: Text(item.title),
                        subtitle: Text(
                          'Earned ${item.rarityScoreAtCompletion.toStringAsFixed(1)} pts',
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        trailing: const Icon(Icons.emoji_events_outlined),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _StatCell extends StatelessWidget {
  final String label;
  final String value;

  const _StatCell({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: Theme.of(context)
                .textTheme
                .headlineMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        Text(label, style: Theme.of(context).textTheme.labelMedium),
      ],
    );
  }
}

class _EmptyDone extends StatelessWidget {
  const _EmptyDone();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.check_circle_outline,
              size: 80,
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text('Nothing done yet',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            'Mark an experience as done to\nearn rarity points.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context)
                  .colorScheme
                  .onSurface
                  .withValues(alpha: 0.6),
            ),
          ),
        ],
      ),
    );
  }
}
