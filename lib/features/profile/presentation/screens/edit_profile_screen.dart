import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController(text: 'Explorer');
  final _cityController = TextEditingController();
  String _lifeStage = '';

  static const _lifeStages = [
    'student',
    'single',
    'couple',
    'married',
    'parent'
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Save'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(labelText: 'Display Name'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _cityController,
            decoration: const InputDecoration(
                labelText: 'City', hintText: 'e.g. Mumbai'),
            textCapitalization: TextCapitalization.words,
          ),
          const SizedBox(height: 24),
          Text('Life Stage', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: _lifeStages.map((stage) {
              final selected = _lifeStage == stage;
              return ChoiceChip(
                label: Text(stage[0].toUpperCase() + stage.substring(1)),
                selected: selected,
                onSelected: (_) => setState(() => _lifeStage = stage),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
