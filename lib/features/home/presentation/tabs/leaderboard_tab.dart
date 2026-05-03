import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../leaderboard/providers/leaderboard_provider.dart';
import '../../../../../core/constants/app_constants.dart';

class LeaderboardTab extends ConsumerStatefulWidget {
  const LeaderboardTab({super.key});

  @override
  ConsumerState<LeaderboardTab> createState() => _LeaderboardTabState();
}

class _LeaderboardTabState extends ConsumerState<LeaderboardTab> {
  int _segmentIndex = 0; // 0 = Global, 1 = My City, 2 = Friends

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final boardKey =
        _segmentIndex == 0 ? AppConstants.globalLeaderboardKey : 'city-mumbai';

    final entriesAsync = ref.watch(leaderboardEntriesProvider(boardKey));

    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Global')),
                ButtonSegment(value: 1, label: Text('My City')),
                ButtonSegment(
                  value: 2,
                  label: Text('Friends'),
                ),
              ],
              selected: {_segmentIndex},
              onSelectionChanged: (s) {
                if (s.first == 2) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Friends — coming soon!')),
                  );
                  return;
                }
                setState(() => _segmentIndex = s.first);
              },
            ),
          ),
          Expanded(
            child: entriesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Error: $e')),
              data: (entries) => ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: entries.length,
                itemBuilder: (context, i) {
                  final entry = entries[i];
                  return ListTile(
                    leading: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        CircleAvatar(
                          backgroundImage: entry.photoUrl.isNotEmpty
                              ? NetworkImage(entry.photoUrl)
                              : null,
                          child: entry.photoUrl.isEmpty
                              ? Text(entry.displayName[0])
                              : null,
                        ),
                        if (i < 3)
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: i == 0
                                  ? Colors.amber
                                  : i == 1
                                      ? Colors.grey[400]
                                      : Colors.brown[300],
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white),
                            ),
                          ),
                      ],
                    ),
                    title: Text(entry.displayName),
                    subtitle: Text('${entry.doneCount} done · ${entry.city}'),
                    trailing: Text(
                      entry.score.toStringAsFixed(1),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: colorScheme.primary,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
