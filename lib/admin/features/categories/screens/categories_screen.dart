import 'package:data_table_2/data_table_2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/providers/admin_providers.dart';
import '../../../shared/widgets/admin_widgets.dart';
import '../../../../features/categories/data/models/category_model.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(adminCategoriesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Categories',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              FilledButton.icon(
                onPressed: () => _showCategoryDialog(context, ref),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('New Category'),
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
                dataRowHeight: 56,
                columns: const [
                  DataColumn2(label: Text('Name'), size: ColumnSize.L),
                  DataColumn2(label: Text('Slug'), size: ColumnSize.M),
                  DataColumn2(
                      label: Text('Items'), size: ColumnSize.S, numeric: true),
                  DataColumn2(label: Text('Active'), size: ColumnSize.S),
                  DataColumn2(label: Text('Actions'), size: ColumnSize.M),
                ],
                rows: categories.map((cat) {
                  return DataRow2(
                    cells: [
                      DataCell(Row(
                        children: [
                          if (cat.coverImageUrl.isNotEmpty)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                cat.coverImageUrl,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.image, size: 36),
                              ),
                            ),
                          const SizedBox(width: 10),
                          Text(cat.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w500)),
                        ],
                      )),
                      DataCell(Text(cat.slug,
                          style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6)))),
                      DataCell(Text('${cat.itemCount}')),
                      DataCell(AdminToggle(
                        value: cat.isActive,
                        onChanged: (v) => ref
                            .read(adminCategoriesProvider.notifier)
                            .update(_toggleActive(cat, v)),
                      )),
                      DataCell(Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            tooltip: 'Edit',
                            onPressed: () =>
                                _showCategoryDialog(context, ref, cat),
                          ),
                          IconButton(
                            icon: Icon(Icons.chevron_right,
                                color: Theme.of(context).colorScheme.primary,
                                size: 18),
                            tooltip: 'View Topics',
                            onPressed: () => context
                                .go('/admin/categories/${cat.id}/topics'),
                          ),
                          IconButton(
                            icon: Icon(Icons.delete_outline,
                                size: 18,
                                color: Theme.of(context).colorScheme.error),
                            tooltip: 'Delete',
                            onPressed: () =>
                                _confirmDelete(context, ref, cat.id, cat.name),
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

  CategoryModel _toggleActive(CategoryModel cat, bool v) => CategoryModel(
        id: cat.id,
        name: cat.name,
        slug: cat.slug,
        icon: cat.icon,
        coverImageUrl: cat.coverImageUrl,
        order: cat.order,
        itemCount: cat.itemCount,
        isActive: v,
      );

  Future<void> _showCategoryDialog(BuildContext context, WidgetRef ref,
      [CategoryModel? existing]) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final slugCtrl = TextEditingController(text: existing?.slug ?? '');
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
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'New Category' : 'Edit Category'),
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
                      labelText: 'Slug *',
                      helperText: 'lowercase-kebab-case, unique'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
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
              final model = CategoryModel(
                id: existing?.id ?? slugCtrl.text.trim(),
                name: nameCtrl.text.trim(),
                slug: slugCtrl.text.trim(),
                icon: existing?.icon ?? '',
                coverImageUrl: existing?.coverImageUrl ?? '',
                order: existing?.order ?? 0,
                itemCount: existing?.itemCount ?? 0,
                isActive: existing?.isActive ?? true,
              );
              if (existing == null) {
                ref.read(adminCategoriesProvider.notifier).add(model);
              } else {
                ref.read(adminCategoriesProvider.notifier).update(model);
              }
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Create' : 'Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Delete "$name"? This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) ref.read(adminCategoriesProvider.notifier).remove(id);
  }
}
