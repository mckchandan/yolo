import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/routing/app_router.dart';

class OnboardingInterestsScreen extends ConsumerStatefulWidget {
  const OnboardingInterestsScreen({super.key});

  @override
  ConsumerState<OnboardingInterestsScreen> createState() =>
      _OnboardingInterestsScreenState();
}

class _OnboardingInterestsScreenState
    extends ConsumerState<OnboardingInterestsScreen> {
  final Set<String> _selected = {};

  static const _categories = [
    (slug: 'adventure', label: 'Adventure', emoji: '🏔️'),
    (slug: 'travel', label: 'Travel', emoji: '✈️'),
    (slug: 'food', label: 'Food & Drink', emoji: '🍜'),
    (slug: 'culture', label: 'Culture', emoji: '🎭'),
    (slug: 'skills', label: 'Skills', emoji: '🎯'),
    (slug: 'wellness', label: 'Wellness', emoji: '🧘'),
    (slug: 'sports', label: 'Sports', emoji: '⚽'),
    (slug: 'music', label: 'Music & Arts', emoji: '🎵'),
    (slug: 'nature', label: 'Nature', emoji: '🌿'),
    (slug: 'social', label: 'Social', emoji: '🤝'),
  ];

  bool get _canProceed => _selected.length >= 3;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 48),
              Text(
                'What gets you\nexcited?',
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontFamily: 'Fraunces',
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Pick at least 3. We\'ll personalise your feed.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 2.4,
                  ),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final cat = _categories[index];
                    final selected = _selected.contains(cat.slug);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            _selected.remove(cat.slug);
                          } else {
                            _selected.add(cat.slug);
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: selected
                              ? colorScheme.primaryContainer
                              : colorScheme.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                          border: selected
                              ? Border.all(color: colorScheme.primary, width: 2)
                              : null,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(cat.emoji,
                                style: const TextStyle(fontSize: 20)),
                            const SizedBox(width: 8),
                            Text(
                              cat.label,
                              style: TextStyle(
                                fontWeight: selected
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                color: selected
                                    ? colorScheme.onPrimaryContainer
                                    : colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),
              AnimatedOpacity(
                opacity: _canProceed ? 1.0 : 0.4,
                duration: const Duration(milliseconds: 200),
                child: FilledButton(
                  onPressed:
                      _canProceed ? () => context.go(AppRoutes.home) : null,
                  child: const Text('Get Started'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
