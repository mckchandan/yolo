import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../features/items/data/models/item_model.dart';

// Expected columns (0-indexed):
// 0  category_slug
// 1  topic_slug
// 2  title
// 3  description
// 4  image_url
// 5  tags (pipe-separated)
// 6  difficulty
// 7  cost_inr
// 8  duration_days
// 9  country
// 10 region

class _CsvRow {
  final int rowNum;
  final String categorySlug;
  final String topicSlug;
  final String title;
  final String description;
  final String imageUrl;
  final List<String> tags;
  final Difficulty? difficulty;
  final double? costInr;
  final int? durationDays;
  final String country;
  final String region;
  final List<String> errors;

  bool get hasError => errors.isNotEmpty;

  const _CsvRow({
    required this.rowNum,
    required this.categorySlug,
    required this.topicSlug,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.tags,
    required this.difficulty,
    required this.costInr,
    required this.durationDays,
    required this.country,
    required this.region,
    required this.errors,
  });
}

class CsvImportScreen extends ConsumerStatefulWidget {
  const CsvImportScreen({super.key});

  @override
  ConsumerState<CsvImportScreen> createState() => _CsvImportScreenState();
}

class _CsvImportScreenState extends ConsumerState<CsvImportScreen> {
  List<_CsvRow>? _rows;
  bool _loading = false;
  int _committed = 0;

  Future<void> _pickFile() async {
    setState(() {
      _loading = true;
      _rows = null;
      _committed = 0;
    });
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv'],
        withData: true,
      );
      if (result == null || result.files.isEmpty) {
        setState(() => _loading = false);
        return;
      }
      final bytes = result.files.first.bytes;
      if (bytes == null) {
        setState(() => _loading = false);
        return;
      }
      final csvStr = String.fromCharCodes(bytes);
      final table = const CsvToListConverter(eol: '\n').convert(csvStr);
      // Skip header row
      final dataRows = table.length > 1 ? table.sublist(1) : table;
      final rows = <_CsvRow>[];
      for (int i = 0; i < dataRows.length; i++) {
        final r = dataRows[i];
        final errors = <String>[];
        if (r.length < 11) {
          errors.add('Only ${r.length} columns (expected 11)');
        }

        String cell(int idx) => r.length > idx ? r[idx].toString().trim() : '';

        final catSlug = cell(0);
        final topicSlug = cell(1);
        final title = cell(2);
        final desc = cell(3);
        final imgUrl = cell(4);
        final tagsRaw = cell(5);
        final diffStr = cell(6).toLowerCase();
        final costStr = cell(7);
        final durStr = cell(8);
        final country = cell(9);
        final region = cell(10);

        if (catSlug.isEmpty) errors.add('category_slug is empty');
        if (topicSlug.isEmpty) errors.add('topic_slug is empty');
        if (title.isEmpty) errors.add('title is empty');

        final diff = switch (diffStr) {
          'easy' => Difficulty.easy,
          'moderate' => Difficulty.moderate,
          'challenging' => Difficulty.challenging,
          'epic' => Difficulty.epic,
          _ => null,
        };
        if (diffStr.isNotEmpty && diff == null) {
          errors.add(
              'Invalid difficulty "$diffStr" (easy|moderate|challenging|epic)');
        }

        double? cost;
        if (costStr.isNotEmpty) {
          cost = double.tryParse(costStr);
          if (cost == null) errors.add('Invalid cost_inr "$costStr"');
        }

        int? dur;
        if (durStr.isNotEmpty) {
          dur = int.tryParse(durStr);
          if (dur == null) errors.add('Invalid duration_days "$durStr"');
        }

        rows.add(_CsvRow(
          rowNum: i + 2,
          categorySlug: catSlug,
          topicSlug: topicSlug,
          title: title,
          description: desc,
          imageUrl: imgUrl,
          tags: tagsRaw.isNotEmpty
              ? tagsRaw.split('|').map((t) => t.trim()).toList()
              : [],
          difficulty: diff,
          costInr: cost,
          durationDays: dur,
          country: country,
          region: region,
          errors: errors,
        ));
      }
      setState(() => _rows = rows);
    } finally {
      setState(() => _loading = false);
    }
  }

  Future<void> _commit() async {
    final rows = _rows;
    if (rows == null) return;
    final validRows = rows.where((r) => !r.hasError).toList();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Import'),
        content: Text('Import ${validRows.length} valid item(s)?\n'
            '${rows.length - validRows.length} row(s) with errors will be skipped.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Import'),
          ),
        ],
      ),
    );
    if (ok != true) return;

    // In mock mode we just count — real implementation writes to Firestore
    setState(() => _committed = validRows.length);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$_committed item(s) imported successfully.'),
          backgroundColor: Colors.green[700],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final rows = _rows;
    final hasErrors = rows?.any((r) => r.hasError) ?? false;
    final validCount = rows?.where((r) => !r.hasError).length ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('CSV Import',
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(
            'Upload a CSV file to bulk-import items. '
            'Expected columns: category_slug, topic_slug, title, description, '
            'image_url, tags (pipe-separated), difficulty, cost_inr, '
            'duration_days, country, region.',
            style: TextStyle(
                fontSize: 13, color: cs.onSurface.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 20),

          // Upload button
          Row(
            children: [
              FilledButton.icon(
                onPressed: _loading ? null : _pickFile,
                icon: _loading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.upload_file_outlined, size: 16),
                label: const Text('Choose CSV File'),
              ),
              if (rows != null) ...[
                const SizedBox(width: 16),
                Chip(
                  label: Text('${rows.length} rows parsed'),
                  backgroundColor: cs.surfaceContainerLow,
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text('$validCount valid'),
                  backgroundColor: Colors.green[50],
                  side: BorderSide(color: Colors.green[200]!, width: 0.5),
                ),
                if (hasErrors)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Chip(
                      label: Text('${rows.length - validCount} errors'),
                      backgroundColor: cs.errorContainer,
                      side: BorderSide(
                          color: cs.error.withValues(alpha: 0.3), width: 0.5),
                    ),
                  ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: validCount == 0 ? null : _commit,
                  icon: const Icon(Icons.check_circle_outline, size: 16),
                  label: Text('Commit $validCount item(s)'),
                ),
              ],
            ],
          ),

          if (rows != null) ...[
            const SizedBox(height: 20),

            // Validation table
            Card(
              child: SizedBox(
                height: 520,
                child: SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: DataTable(
                    headingRowHeight: 44,
                    dataRowMinHeight: 44,
                    dataRowMaxHeight: 80,
                    columnSpacing: 16,
                    columns: const [
                      DataColumn(label: Text('Row')),
                      DataColumn(label: Text('Title')),
                      DataColumn(label: Text('Category')),
                      DataColumn(label: Text('Topic')),
                      DataColumn(label: Text('Difficulty')),
                      DataColumn(label: Text('Status')),
                    ],
                    rows: rows.map((r) {
                      return DataRow(
                        color: r.hasError
                            ? WidgetStateProperty.all(
                                cs.errorContainer.withValues(alpha: 0.3))
                            : null,
                        cells: [
                          DataCell(Text('${r.rowNum}')),
                          DataCell(
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(r.title.isEmpty ? '(empty)' : r.title,
                                    style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        color:
                                            r.title.isEmpty ? cs.error : null)),
                              ],
                            ),
                          ),
                          DataCell(Text(r.categorySlug)),
                          DataCell(Text(r.topicSlug)),
                          DataCell(Text(r.difficulty?.name ?? '—')),
                          DataCell(
                            r.hasError
                                ? Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: r.errors
                                        .map((e) => Text(
                                              '• $e',
                                              style: TextStyle(
                                                  fontSize: 11,
                                                  color: cs.error),
                                            ))
                                        .toList(),
                                  )
                                : Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.check_circle,
                                          size: 16, color: Colors.green[600]),
                                      const SizedBox(width: 4),
                                      Text('OK',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.green[600])),
                                    ],
                                  ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),
            ),
          ],

          if (_committed > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green[700], size: 20),
                  const SizedBox(width: 8),
                  Text(
                    '$_committed item(s) imported successfully.',
                    style: TextStyle(
                        color: Colors.green[800], fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
