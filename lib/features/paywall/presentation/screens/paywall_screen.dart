import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: Colors.transparent,
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.close),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 40),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                const Icon(Icons.star_rounded, size: 64, color: Colors.amber),
                const SizedBox(height: 16),
                Text(
                  'Unlock 200+\npremium experiences.',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontFamily: 'Fraunces',
                        fontWeight: FontWeight.w700,
                      ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                // Plan toggle
                _PlanToggle(),
                const SizedBox(height: 32),
                // Feature bullets
                ..._features.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle,
                            color: Theme.of(context).colorScheme.primary,
                            size: 20),
                        const SizedBox(width: 12),
                        Text(f, style: Theme.of(context).textTheme.bodyMedium),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: () {},
                  child: const Text('Start 7-day free trial'),
                ),
                const SizedBox(height: 12),
                Center(
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('Restore purchase'),
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  static const _features = [
    'Unlock all premium topics',
    'Unlimited custom bucket-list items',
    'Advanced filters (cost, duration, location)',
    'Priority community submission review',
  ];
}

class _PlanToggle extends StatefulWidget {
  @override
  State<_PlanToggle> createState() => _PlanToggleState();
}

class _PlanToggleState extends State<_PlanToggle> {
  bool _annual = true;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PlanCard(
            label: 'Monthly',
            price: '₹99',
            period: '/month',
            selected: !_annual,
            onTap: () => setState(() => _annual = false),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              _PlanCard(
                label: 'Annual',
                price: '₹499',
                period: '/year',
                badge: 'Save 58%',
                selected: _annual,
                onTap: () => setState(() => _annual = true),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String label;
  final String price;
  final String period;
  final String? badge;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.label,
    required this.price,
    required this.period,
    this.badge,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: selected
              ? colorScheme.primaryContainer
              : colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? colorScheme.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: Column(
          children: [
            if (badge != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.amber,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(badge!,
                    style: const TextStyle(
                        fontSize: 11, fontWeight: FontWeight.w700)),
              ),
            if (badge != null) const SizedBox(height: 6),
            Text(label, style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(price,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            Text(period, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      ),
    );
  }
}
