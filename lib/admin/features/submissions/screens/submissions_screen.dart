import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/data/admin_mock_data.dart';
import '../../../core/providers/admin_providers.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../shared/widgets/admin_widgets.dart';

class SubmissionsScreen extends ConsumerStatefulWidget {
  const SubmissionsScreen({super.key});

  @override
  ConsumerState<SubmissionsScreen> createState() => _SubmissionsScreenState();
}

class _SubmissionsScreenState extends ConsumerState<SubmissionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final all = ref.watch(adminSubmissionsProvider);
    final pending =
        all.where((s) => s.status == SubmissionStatus.pending).toList();
    final approved =
        all.where((s) => s.status == SubmissionStatus.approved).toList();
    final rejected =
        all.where((s) => s.status == SubmissionStatus.rejected).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
          child: Row(
            children: [
              Text('Community Submissions',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(width: 12),
              if (pending.isNotEmpty)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange[700],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('${pending.length}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600)),
                ),
            ],
          ),
        ),
        TabBar(
          controller: _tabCtrl,
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 0),
          tabs: [
            Tab(text: 'Pending (${pending.length})'),
            Tab(text: 'Approved (${approved.length})'),
            Tab(text: 'Rejected (${rejected.length})'),
          ],
        ),
        const Divider(height: 1),
        Expanded(
          child: TabBarView(
            controller: _tabCtrl,
            children: [
              _SubmissionList(
                  submissions: pending, status: SubmissionStatus.pending),
              _SubmissionList(
                  submissions: approved, status: SubmissionStatus.approved),
              _SubmissionList(
                  submissions: rejected, status: SubmissionStatus.rejected),
            ],
          ),
        ),
      ],
    );
  }
}

class _SubmissionList extends ConsumerWidget {
  final List<AdminSubmission> submissions;
  final SubmissionStatus status;
  const _SubmissionList({required this.submissions, required this.status});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (submissions.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined,
                size: 48,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.3)),
            const SizedBox(height: 8),
            Text('No ${status.name} submissions',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.4))),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: submissions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, i) => _SubmissionCard(sub: submissions[i]),
    );
  }
}

class _SubmissionCard extends ConsumerWidget {
  final AdminSubmission sub;
  const _SubmissionCard({required this.sub});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final (statusLabel, statusColor) = switch (sub.status) {
      SubmissionStatus.pending => ('Pending', Colors.orange[700]!),
      SubmissionStatus.approved => ('Approved', Colors.green[700]!),
      SubmissionStatus.rejected => ('Rejected', cs.error),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            if (sub.imageUrl.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  sub.imageUrl,
                  width: 96,
                  height: 96,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 96,
                    height: 96,
                    color: cs.surfaceContainerLow,
                    child: const Icon(Icons.image, size: 32),
                  ),
                ),
              )
            else
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.image, size: 32),
              ),
            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(sub.title,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600, fontSize: 15)),
                      ),
                      const SizedBox(width: 8),
                      StatusBadge(label: statusLabel, color: statusColor),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(sub.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurface.withValues(alpha: 0.7))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    children: [
                      _MetaChip(
                          icon: Icons.person_outline,
                          label: sub.userDisplayName),
                      if (sub.suggestedCategoryId != null)
                        _MetaChip(
                            icon: Icons.category_outlined,
                            label: sub.suggestedCategoryId!),
                      _MetaChip(
                          icon: Icons.schedule_outlined,
                          label: _relativeTime(sub.createdAt)),
                    ],
                  ),
                  if (sub.reviewNotes != null) ...[
                    const SizedBox(height: 6),
                    Text('Reject note: ${sub.reviewNotes}',
                        style: TextStyle(fontSize: 12, color: cs.error)),
                  ],
                ],
              ),
            ),

            // Actions (only for pending)
            if (sub.status == SubmissionStatus.pending) ...[
              const SizedBox(width: 16),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton.icon(
                    onPressed: () => _showApproveDialog(context, ref),
                    icon: const Icon(Icons.check, size: 14),
                    label: const Text('Approve'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green[600],
                    ),
                  ),
                  const SizedBox(height: 6),
                  OutlinedButton.icon(
                    onPressed: () => _showRejectDialog(context, ref),
                    icon: const Icon(Icons.close, size: 14),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: cs.error,
                      side: BorderSide(color: cs.error.withValues(alpha: 0.5)),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _relativeTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return '${diff.inMinutes}m ago';
  }

  Future<void> _showApproveDialog(BuildContext context, WidgetRef ref) async {
    final categories = ref.read(adminCategoriesProvider);
    String? catId = sub.suggestedCategoryId;
    String? topicId = sub.suggestedTopicId;
    final user = ref.read(authStateProvider).valueOrNull;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSt) => AlertDialog(
          title: const Text('Approve Submission'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('"${sub.title}"',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: catId,
                  decoration:
                      const InputDecoration(labelText: 'Assign Category *'),
                  items: categories
                      .map((c) =>
                          DropdownMenuItem(value: c.id, child: Text(c.name)))
                      .toList(),
                  onChanged: (v) => setSt(() {
                    catId = v;
                    topicId = null;
                  }),
                ),
                const SizedBox(height: 12),
                if (catId != null)
                  DropdownButtonFormField<String>(
                    initialValue: topicId,
                    decoration:
                        const InputDecoration(labelText: 'Assign Topic'),
                    items: [
                      const DropdownMenuItem(
                          value: null, child: Text('— select topic —')),
                      ...ref.read(adminTopicsProvider(catId!)).map((t) =>
                          DropdownMenuItem(value: t.id, child: Text(t.name))),
                    ],
                    onChanged: (v) => setSt(() => topicId = v),
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.green[600]),
              onPressed: catId == null
                  ? null
                  : () {
                      ref
                          .read(adminSubmissionsProvider.notifier)
                          .approve(sub.id, reviewedBy: user?.email ?? 'admin');
                      Navigator.pop(ctx);
                    },
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showRejectDialog(BuildContext context, WidgetRef ref) async {
    final notesCtrl = TextEditingController();
    final user = ref.read(authStateProvider).valueOrNull;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reject Submission'),
        content: SizedBox(
          width: 440,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('"${sub.title}"',
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              TextFormField(
                controller: notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                    labelText: 'Rejection notes (required)',
                    hintText: 'Explain why this was rejected…'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () {
              if (notesCtrl.text.trim().isEmpty) return;
              ref.read(adminSubmissionsProvider.notifier).reject(
                    sub.id,
                    notes: notesCtrl.text.trim(),
                    reviewedBy: user?.email ?? 'admin',
                  );
              Navigator.pop(ctx);
            },
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _MetaChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon,
            size: 13,
            color:
                Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
        const SizedBox(width: 4),
        Text(label,
            style: TextStyle(
                fontSize: 12,
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.6))),
      ],
    );
  }
}
