import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/admin_providers.dart';
import '../../../shared/widgets/admin_widgets.dart';
import '../../../../features/topics/data/models/topic_model.dart';

class TopicsScreen extends ConsumerWidget {
  final String categoryId;
  const TopicsScreen({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topics = ref.watch(adminTopicsProvider(categoryId));
    final categories = ref.watch(adminCategoriesProvider);
    final cat = categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => categories.isNotEmpty
          ? categories.first
          : throw StateError('no categories'),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AdminBreadcrumb(crumbs: [
            (label: 'Categories', onTap: () => context.go('/admin/categories')),
            (label: cat.name, onTap: null),
          ]),
          const SizedBox(height: 16),
          Row(
            children: [
              Text('Topics',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _showTopicDialog(context, ref, categoryId),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('New Topic'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: SizedBox(
              height: 520,
              child: DataTable2(
                columnSpacing: 16,
                horizontalMargin: 16,
                headingRowHeight: 44,
                dataRowHeight: 56,
                columns: const [
                  DataColumn2(label: Text('Name'), size: ColumnSize.L),
                  DataColumn2(label: Text('ID / Slug'), size: ColumnSize.M),
                  DataColumn2(
                      label: Text('Items'), size: ColumnSize.S, numeric: true),
                  DataColumn2(label: Text('Premium'), size: ColumnSize.S),
                  DataColumn2(label: Text('Active'), size: ColumnSize.S),
                  DataColumn2(label: Text('Actions'), size: ColumnSize.M),
                ],
                rows: topics.map((topic) {
                  return DataRow2(
                    cells: [
                      DataCell(Text(topic.name,
                          style: const TextStyle(fontWeight: FontWeight.w500))),
                      DataCell(Text(topic.id,
                          style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6)))),
                      DataCell(Text('${topic.itemCount}')),
                      DataCell(AdminToggle(
                        value: topic.isPremium,
                        onChanged: (_) => ref
                            .read(adminTopicsProvider(categoryId).notifier)
                            .togglePremium(topic.id),
                      )),
                      DataCell(AdminToggle(
                        value: topic.isActive,
                        onChanged: (v) => ref
                            .read(adminTopicsProvider(categoryId).notifier)
                            .update(_withActive(topic, v)),
                      )),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            tooltip: 'Edit',
                            onPressed: () => _showTopicDialog(
                                context, ref, categoryId, topic),
                          ),
                          IconButton(
                            icon: Icon(Icons.checklist_outlined,
                                color: Theme.of(context).colorScheme.primary,
                                size: 18),
                            tooltip: 'View Items',
                            onPressed: () => context.go(
                                '/admin/categories/$categoryId/topics/${topic.id}/items'),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline,
                                size: 18,
                                color: Theme.of(context).colorScheme.error),
                            tooltip: 'Delete',
                            onPressed: () => _confirmDelete(
                                context, ref, topic.id, topic.name),
                          ),
                        ],
                      )),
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

  TopicModel _withActive(TopicModel t, bool v) => TopicModel(
        id: t.id,
        categoryId: t.categoryId,
        name: t.name,
        description: t.description,
        coverImageUrl: t.coverImageUrl,
        isPremium: t.isPremium,
        order: t.order,
        itemCount: t.itemCount,
        isActive: v,
      );

  Future<void> _showTopicDialog(
      BuildContext context, WidgetRef ref, String catId,
      [TopicModel? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final descCtrl = TextEditingController(text: existing?.description ?? '');
    final slugCtrl = TextEditingController(text: existing?.id ?? '');
    bool premium = existing?.isPremium ?? false;
    final formKey = GlobalKey<FormState>();

    nameCtrl.addListener(() {
      if (existing == null) {
        slugCtrl.text = nameCtrl.text
            .toLowerCase()
            .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
            .replaceAll(RegExp(r'^-|-$'), '');
      }
    });

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: Text(existing == null ? 'New Topic' : 'Edit Topic'),
          content: SizedBox(
            width: 440,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Name *'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: slugCtrl,
                    decoration: const InputDecoration(
                        labelText: 'ID / Slug *',
                        helperText: 'lowercase-kebab-case, unique'),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? 'Required' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descCtrl,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 2,
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile.adaptive(
                    value: premium,
                    onChanged: (v) => setSt(() => premium = v),
                    title: const Text('Premium topic'),
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final model = TopicModel(
                  id: existing?.id ?? slugCtrl.text.trim(),
                  categoryId: catId,
                  name: nameCtrl.text.trim(),
                  description: descCtrl.text.trim(),
                  coverImageUrl: existing?.coverImageUrl ?? '',
                  isPremium: premium,
                  order: existing?.order ?? 0,
                  itemCount: existing?.itemCount ?? 0,
                  isActive: existing?.isActive ?? true,
                );
                if (existing == null) {
                  ref.read(adminTopicsProvider(catId).notifier).add(model);
                } else {
                  ref.read(adminTopicsProvider(catId).notifier).update(model);
                }
                Navigator.pop(ctx);
              },
              child: Text(existing == null ? 'Create' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext ctx2, WidgetRef ref, String id, String name) async {
    final ok = await showDialog<bool>(
      context: ctx2,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Topic'),
        content: Text('Delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: ctx2.mounted
                    ? Theme.of(ctx2).colorScheme.error
                    : Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      ref.read(adminTopicsProvider(categoryId).notifier).remove(id);
    }
  }
}
