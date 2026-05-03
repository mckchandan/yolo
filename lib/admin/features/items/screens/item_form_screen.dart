import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';
import '../../../core/providers/admin_providers.dart';
import '../../../../features/items/data/models/item_model.dart';

class ItemFormScreen extends ConsumerStatefulWidget {
  final String categoryId;
  final String topicId;
  final String? itemId; // null = new

  const ItemFormScreen({
    super.key,
    required this.categoryId,
    required this.topicId,
    this.itemId,
  });

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TabController _tabCtrl;

  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _costCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _tagCtrl = TextEditingController();

  Difficulty _difficulty = Difficulty.easy;
  final List<String> _tags = [];
  final List<String> _imageUrls = [];
  bool _isActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);

    if (widget.itemId != null) {
      final items =
          ref.read(adminItemsProvider((widget.categoryId, widget.topicId)));
      final existing = items.firstWhere(
        (i) => i.id == widget.itemId,
        orElse: () => throw StateError('Item not found'),
      );
      _titleCtrl.text = existing.title;
      _descCtrl.text = existing.description;
      _costCtrl.text = existing.estimatedCostInr?.toString() ?? '';
      _durationCtrl.text = existing.estimatedDurationDays?.toString() ?? '';
      _difficulty = existing.difficulty;
      _tags.addAll(existing.tags);
      _imageUrls.addAll(existing.imageUrls);
      _isActive = existing.isActive;
    }
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _costCtrl.dispose();
    _durationCtrl.dispose();
    _tagCtrl.dispose();
    super.dispose();
  }

  void _addTag(String tag) {
    final t = tag.trim().toLowerCase();
    if (t.isNotEmpty && !_tags.contains(t)) {
      setState(() => _tags.add(t));
    }
    _tagCtrl.clear();
  }

  void _addImageUrl(String url) {
    final u = url.trim();
    if (u.isNotEmpty && !_imageUrls.contains(u)) {
      setState(() => _imageUrls.add(u));
    }
  }

  Future<void> _save({bool addAnother = false}) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final notifier = ref
        .read(adminItemsProvider((widget.categoryId, widget.topicId)).notifier);
    final isNew = widget.itemId == null;
    final id = isNew ? const Uuid().v4() : widget.itemId!;

    final model = ItemModel(
      id: id,
      categoryId: widget.categoryId,
      topicId: widget.topicId,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      imageUrls: _imageUrls,
      thumbnailUrl: _imageUrls.isNotEmpty ? _imageUrls.first : '',
      tags: _tags,
      difficulty: _difficulty,
      estimatedCostInr:
          _costCtrl.text.isNotEmpty ? double.tryParse(_costCtrl.text) : null,
      estimatedDurationDays: _durationCtrl.text.isNotEmpty
          ? int.tryParse(_durationCtrl.text)
          : null,
      isActive: _isActive,
    );

    if (isNew) {
      notifier.add(model);
    } else {
      notifier.update(model);
    }

    setState(() => _saving = false);

    if (!mounted) return;
    if (addAnother) {
      // Reset form for a new item
      _titleCtrl.clear();
      _descCtrl.clear();
      _costCtrl.clear();
      _durationCtrl.clear();
      setState(() {
        _tags.clear();
        _imageUrls.clear();
        _difficulty = Difficulty.easy;
      });
    } else {
      context.go(
          '/admin/categories/${widget.categoryId}/topics/${widget.topicId}/items');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.itemId == null;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(isNew ? 'New Item' : 'Edit Item'),
        actions: [
          if (!isNew)
            TextButton.icon(
              onPressed: _saving ? null : () => _save(),
              icon: const Icon(Icons.save_outlined, size: 16),
              label: const Text('Save'),
            ),
          if (isNew)
            TextButton.icon(
              onPressed: _saving ? null : () => _save(addAnother: true),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Save & Add Another'),
            ),
          const SizedBox(width: 4),
          FilledButton(
            onPressed: _saving ? null : () => _save(),
            child: const Text('Save'),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Left: fields ──────────────────────────────────────────
            Expanded(
              flex: 3,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    TextFormField(
                      controller: _titleCtrl,
                      decoration: const InputDecoration(labelText: 'Title *'),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 16),

                    // Description (markdown)
                    Text('Description (Markdown)',
                        style: Theme.of(context).textTheme.labelMedium),
                    const SizedBox(height: 6),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(
                            color: cs.outline.withValues(alpha: 0.5)),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          TabBar(
                            controller: _tabCtrl,
                            tabs: const [
                              Tab(text: 'Write'),
                              Tab(text: 'Preview')
                            ],
                            labelPadding:
                                const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          const Divider(height: 1),
                          SizedBox(
                            height: 240,
                            child: TabBarView(
                              controller: _tabCtrl,
                              children: [
                                TextFormField(
                                  controller: _descCtrl,
                                  maxLines: null,
                                  expands: true,
                                  decoration: const InputDecoration(
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.all(12),
                                    hintText: 'Write markdown here…',
                                  ),
                                  onChanged: (_) => setState(() {}),
                                ),
                                Markdown(
                                  data: _descCtrl.text,
                                  padding: const EdgeInsets.all(12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Difficulty + Cost + Duration row
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<Difficulty>(
                            initialValue: _difficulty,
                            decoration:
                                const InputDecoration(labelText: 'Difficulty'),
                            items: Difficulty.values
                                .map((d) => DropdownMenuItem(
                                    value: d,
                                    child: Text(d.name.replaceFirst(
                                        d.name[0], d.name[0].toUpperCase()))))
                                .toList(),
                            onChanged: (v) => setState(() => _difficulty = v!),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _costCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(
                                labelText: 'Cost (₹)', prefixText: '₹ '),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _durationCtrl,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            decoration: const InputDecoration(
                                labelText: 'Duration (days)',
                                suffixText: 'days'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Tags
                    Text('Tags',
                        style: Theme.of(context).textTheme.labelMedium),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final tag in _tags)
                          Chip(
                            label:
                                Text(tag, style: const TextStyle(fontSize: 12)),
                            onDeleted: () => setState(() => _tags.remove(tag)),
                            visualDensity: VisualDensity.compact,
                          ),
                        SizedBox(
                          width: 160,
                          child: TextField(
                            controller: _tagCtrl,
                            decoration: const InputDecoration(
                              hintText: 'Add tag…',
                              isDense: true,
                            ),
                            onSubmitted: _addTag,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Active toggle
                    SwitchListTile.adaptive(
                      value: _isActive,
                      onChanged: (v) => setState(() => _isActive = v),
                      title: const Text('Active (visible in app)'),
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                    ),
                  ],
                ),
              ),
            ),

            const VerticalDivider(width: 1),

            // ── Right: images ─────────────────────────────────────────
            Expanded(
              flex: 2,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Images',
                        style: Theme.of(context)
                            .textTheme
                            .titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(
                      'First image is used as thumbnail.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: cs.onSurface.withValues(alpha: 0.5)),
                    ),
                    const SizedBox(height: 12),

                    // URL input
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            decoration: const InputDecoration(
                              hintText: 'Paste image URL…',
                              prefixIcon: Icon(Icons.link_outlined, size: 16),
                            ),
                            onSubmitted: _addImageUrl,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    if (_imageUrls.isEmpty)
                      Container(
                        height: 120,
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: cs.outline.withValues(alpha: 0.3),
                              style: BorderStyle.solid),
                          borderRadius: BorderRadius.circular(8),
                          color: cs.surfaceContainerLow,
                        ),
                        child: Center(
                          child: Text('No images added',
                              style: TextStyle(
                                  color: cs.onSurface.withValues(alpha: 0.4),
                                  fontSize: 13)),
                        ),
                      )
                    else
                      ReorderableListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _imageUrls.length,
                        onReorder: (oldIdx, newIdx) {
                          setState(() {
                            if (newIdx > oldIdx) newIdx -= 1;
                            final url = _imageUrls.removeAt(oldIdx);
                            _imageUrls.insert(newIdx, url);
                          });
                        },
                        itemBuilder: (ctx, i) => Card(
                          key: ValueKey(_imageUrls[i]),
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            dense: true,
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Image.network(
                                _imageUrls[i],
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.broken_image, size: 48),
                              ),
                            ),
                            title: Text(
                              _imageUrls[i],
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12),
                            ),
                            subtitle: i == 0
                                ? const Text('Thumbnail',
                                    style: TextStyle(fontSize: 10))
                                : null,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.drag_handle, size: 16),
                                const SizedBox(width: 4),
                                IconButton(
                                  icon: Icon(Icons.delete_outline,
                                      size: 16, color: cs.error),
                                  onPressed: () =>
                                      setState(() => _imageUrls.removeAt(i)),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
