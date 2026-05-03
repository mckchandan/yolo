import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import '../../providers/auth_provider.dart';
import '../../../../core/routing/app_router.dart';

class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _pageController = PageController();
  int _currentPage = 0;
  bool _loading = false;

  final _onboardingPages = const [
    _OnboardingPage(
      headline: 'You only live once.',
      subtext:
          'Make every moment count with experiences worth remembering for a lifetime.',
      imageUrl:
          'https://images.unsplash.com/photo-1506905925346-21bda4d32df4?w=1200',
    ),
    _OnboardingPage(
      headline: 'Discover what\'s worth doing.',
      subtext:
          'Curated bucket-list experiences across adventure, travel, food, culture and more.',
      imageUrl:
          'https://images.unsplash.com/photo-1488085061387-422e29b40080?w=1200',
    ),
    _OnboardingPage(
      headline: 'Track your one wild life.',
      subtext:
          'Mark experiences done, earn rarity points, and climb the leaderboard.',
      imageUrl:
          'https://images.unsplash.com/photo-1469474968028-56623f02e42e?w=1200',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _signInWithGoogle() async {
    setState(() => _loading = true);
    try {
      await ref.read(authRepositoryProvider).signInWithGoogle();
      if (mounted) context.go(AppRoutes.onboardingName);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Sign-in failed: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showDataPrivacySheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Why we need your data',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            const Text(
                'We use your Google profile (name and photo) only to personalise '
                'your YOLO experience. We never sell your data. You can delete '
                'your account anytime from the Profile screen.'),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Got it'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isLastPage = _currentPage == _onboardingPages.length - 1;

    return Scaffold(
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (i) => setState(() => _currentPage = i),
            itemCount: _onboardingPages.length,
            itemBuilder: (context, index) => _onboardingPages[index],
          ),
          // Skip button
          if (!isLastPage)
            SafeArea(
              child: Align(
                alignment: Alignment.topRight,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextButton(
                    onPressed: () {
                      _pageController.jumpToPage(_onboardingPages.length - 1);
                    },
                    child: Text('Skip',
                        style: TextStyle(color: colorScheme.onPrimary)),
                  ),
                ),
              ),
            ),
          // Bottom controls
          SafeArea(
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SmoothPageIndicator(
                      controller: _pageController,
                      count: _onboardingPages.length,
                      effect: WormEffect(
                        dotColor: Colors.white.withValues(alpha: 0.4),
                        activeDotColor: Colors.white,
                        dotHeight: 8,
                        dotWidth: 8,
                      ),
                    ),
                    const SizedBox(height: 24),
                    if (isLastPage) ...[
                      _SocialSignInButton(
                        onPressed: _loading ? null : _signInWithGoogle,
                        loading: _loading,
                        label: 'Continue with Google',
                        iconPath: 'G', // placeholder
                        color: Colors.white,
                        textColor: Colors.black87,
                      ),
                      const SizedBox(height: 12),
                      // Apple Sign-In (iOS requirement)
                      _SocialSignInButton(
                        onPressed: null,
                        loading: false,
                        label: 'Continue with Apple',
                        iconPath: '',
                        color: Colors.black,
                        textColor: Colors.white,
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _showDataPrivacySheet,
                        child: Text(
                          'Why do you need my data?',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            decoration: TextDecoration.underline,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ] else
                      FilledButton(
                        onPressed: () {
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeInOut,
                          );
                        },
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: colorScheme.primary,
                        ),
                        child: const Text('Next'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  final String headline;
  final String subtext;
  final String imageUrl;

  const _OnboardingPage({
    required this.headline,
    required this.subtext,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(imageUrl, fit: BoxFit.cover),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.85),
              ],
              stops: const [0.4, 1.0],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 180),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headline,
                style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontFamily: 'Fraunces',
                    ),
              ),
              const SizedBox(height: 12),
              Text(
                subtext,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SocialSignInButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final bool loading;
  final String label;
  final String iconPath;
  final Color color;
  final Color textColor;

  const _SocialSignInButton({
    required this.onPressed,
    required this.loading,
    required this.label,
    required this.iconPath,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: textColor,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: loading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: textColor,
                ),
              )
            : Text(label,
                style:
                    TextStyle(fontWeight: FontWeight.w600, color: textColor)),
      ),
    );
  }
}
