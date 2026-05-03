import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/leaderboard_entry_model.dart';
import '../../../core/data/mock_data.dart';

final leaderboardEntriesProvider =
    FutureProvider.family<List<LeaderboardEntryModel>, String>(
        (ref, boardKey) async {
  await Future.delayed(const Duration(milliseconds: 400));
  return MockData.leaderboard;
});
