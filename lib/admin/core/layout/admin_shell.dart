import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../features/auth/providers/auth_provider.dart';
import '../routing/admin_routes.dart';

class AdminShell extends ConsumerWidget {
  final Widget child;
  const AdminShell({super.key, required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final loc = GoRouterState.of(context).matchedLocation;
    final user = ref.watch(authStateProvider).valueOrNull;

    final destinations = [
      (
        icon: Icons.dashboard_outlined,
        activeIcon: Icons.dashboard,
        label: 'Dashboard',
        path: AdminRoutes.dashboard
      ),
      (
        icon: Icons.category_outlined,
        activeIcon: Icons.category,
        label: 'Categories',
        path: AdminRoutes.categories
      ),
      (
        icon: Icons.inbox_outlined,
        activeIcon: Icons.inbox,
        label: 'Submissions',
        path: AdminRoutes.submissions
      ),
      (
        icon: Icons.people_outline,
        activeIcon: Icons.people,
        label: 'Users',
        path: AdminRoutes.users
      ),
      (
        icon: Icons.upload_file_outlined,
        activeIcon: Icons.upload_file,
        label: 'CSV Import',
        path: AdminRoutes.csvImport
      ),
    ];

    int selectedIndex = destinations.indexWhere(
      (d) => loc == d.path || loc.startsWith('${d.path}/'),
    );
    if (selectedIndex < 0) selectedIndex = 0;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(Icons.bolt_rounded, color: cs.primary, size: 22),
            const SizedBox(width: 6),
            Text('YOLO Admin',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        actions: [
          if (user != null) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
              child: Chip(
                avatar: CircleAvatar(
                  backgroundImage: user.photoURL != null
                      ? NetworkImage(user.photoURL!)
                      : null,
                  child: user.photoURL == null
                      ? Text(
                          (user.email ?? 'A')[0].toUpperCase(),
                          style: const TextStyle(fontSize: 12),
                        )
                      : null,
                ),
                label: Text(user.email ?? 'Admin',
                    style: const TextStyle(fontSize: 12)),
              ),
            ),
            IconButton(
              onPressed: () async {
                await ref.read(authRepositoryProvider).signOut();
                if (context.mounted) context.go(AdminRoutes.login);
              },
              icon: const Icon(Icons.logout_outlined),
              tooltip: 'Sign out',
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: Row(
        children: [
          NavigationRail(
            selectedIndex: selectedIndex,
            onDestinationSelected: (i) => context.go(destinations[i].path),
            destinations: destinations
                .map(
                  (d) => NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.activeIcon),
                    label: Text(d.label),
                  ),
                )
                .toList(),
            leading: const SizedBox(height: 8),
          ),
          VerticalDivider(
            thickness: 1,
            width: 1,
            color: cs.outlineVariant.withValues(alpha: 0.4),
          ),
          Expanded(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1400),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
