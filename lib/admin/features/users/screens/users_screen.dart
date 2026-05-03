import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/admin_providers.dart';
import '../../../shared/widgets/admin_widgets.dart';

class UsersScreen extends ConsumerWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final users = ref.watch(filteredUsersProvider);
    final query = ref.watch(adminUserSearchProvider);
    final cs = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Users',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(width: 8),
              Text('(read-only)',
                  style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface.withValues(alpha: 0.4))),
              const Spacer(),
              SizedBox(
                width: 280,
                child: TextField(
                  decoration: const InputDecoration(
                    hintText: 'Search by name or email…',
                    prefixIcon: Icon(Icons.search, size: 18),
                    isDense: true,
                  ),
                  onChanged: (v) =>
                      ref.read(adminUserSearchProvider.notifier).state = v,
                  controller: TextEditingController(text: query)
                    ..selection = TextSelection.collapsed(offset: query.length),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: SizedBox(
              height: 560,
              child: DataTable2(
                columnSpacing: 16,
                horizontalMargin: 16,
                headingRowHeight: 44,
                dataRowHeight: 52,
                columns: const [
                  DataColumn2(label: Text('Name'), size: ColumnSize.L),
                  DataColumn2(label: Text('Email'), size: ColumnSize.L),
                  DataColumn2(label: Text('City'), size: ColumnSize.M),
                  DataColumn2(label: Text('Plan'), size: ColumnSize.S),
                  DataColumn2(
                      label: Text('Done'), size: ColumnSize.S, numeric: true),
                  DataColumn2(
                      label: Text('Saved'), size: ColumnSize.S, numeric: true),
                  DataColumn2(
                      label: Text('Score'), size: ColumnSize.S, numeric: true),
                ],
                rows: users.map((user) {
                  return DataRow2(
                    cells: [
                      DataCell(Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: cs.primaryContainer,
                            child: Text(
                              user.displayName[0].toUpperCase(),
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: cs.onPrimaryContainer),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(user.displayName,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontWeight: FontWeight.w500)),
                          ),
                        ],
                      )),
                      DataCell(Text(user.email,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              color: cs.onSurface.withValues(alpha: 0.7)))),
                      DataCell(Text(user.city)),
                      DataCell(user.isPremium
                          ? StatusBadge(
                              label: 'Premium', color: Colors.amber[700]!)
                          : StatusBadge(
                              label: 'Free',
                              color: cs.onSurface.withValues(alpha: 0.4))),
                      DataCell(Text('${user.doneCount}')),
                      DataCell(Text('${user.savedCount}')),
                      DataCell(Text(user.score.toStringAsFixed(1))),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
