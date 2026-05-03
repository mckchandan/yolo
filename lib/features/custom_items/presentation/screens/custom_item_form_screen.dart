import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/custom_item_model.dart';
import '../../providers/custom_items_provider.dart';

class CustomItemFormScreen extends ConsumerStatefulWidget {
  const CustomItemFormScreen({super.key});

  @override
  ConsumerState<CustomItemFormScreen> createState() =>
      _CustomItemFormScreenState();
}

class _CustomItemFormScreenState extends ConsumerState<CustomItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  bool _submitToCommunity = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final item = CustomItemModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _titleController.text.trim(),
      description: _descController.text.trim(),
      submittedToCommunity: _submitToCommunity,
      moderationStatus:
          _submitToCommunity ? ModerationStatus.pending : ModerationStatus.none,
      createdAt: DateTime.now(),
    );
    ref.read(customItemsNotifierProvider.notifier).add(item);
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Your Own')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: 'Title *'),
              textCapitalization: TextCapitalization.sentences,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Title is required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Suggest to community'),
              subtitle: const Text(
                  'We\'ll review it and may add it to the public catalog.'),
              value: _submitToCommunity,
              onChanged: (v) => setState(() => _submitToCommunity = v),
              contentPadding: EdgeInsets.zero,
            ),
            const SizedBox(height: 32),
            FilledButton(onPressed: _save, child: const Text('Save')),
          ],
        ),
      ),
    );
  }
}
