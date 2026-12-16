import 'dart:async';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'auth.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      Navigator.push(
          context,
          PageRouteBuilder(
              pageBuilder: (_, __, ___) => const OnboardingScreen(),
              transitionsBuilder: (_, a, __, c) =>
                  FadeTransition(opacity: a, child: c)));
    });
  }

  @override
  Widget build(BuildContext context) => const Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(child: LogoWordmark(size: 54)));
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;

  static const pages = [
    (
      'cheer',
      'Your Next Interview, Your Best Performance.',
      'Practice real interview scenarios, build your confidence, and get ready to stand out.'
    ),
    (
      'shrug',
      'Explore. Practice. Improve.',
      'Choose your career path and practice with realistic AI-powered interviews tailored to your field.'
    ),
    (
      'hero',
      'Turn Practice Into Confidence.',
      'Get personalized feedback after every interview, track your progress, and turn your weaknesses into strengths.'
    ),
  ];

  void _finish() => Navigator.push(
      context, MaterialPageRoute(builder: (_) => const AuthLandingScreen()));

  @override
  Widget build(BuildContext context) {
    final last = page == pages.length - 1;
    return Scaffold(
      body: AppBackground(
        child: SafeArea(
          child: Column(children: [
            SizedBox(
              height: 56,
              child: Row(children: [
                const SizedBox(width: 8),
                if (page > 0)
                  IconButton(
                      onPressed: () => controller.previousPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut),
                      icon: const Icon(Icons.chevron_left_rounded, size: 34))
                else
                  const SizedBox(width: 48),
                const Spacer(),
                if (!last)
                  TextButton(
                      onPressed: _finish,
                      child: Text('Skip',
                          style: AppText.body(18, color: AppColors.green))),
                const SizedBox(width: 12),
              ]),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => page = i),
                itemBuilder: (_, i) {
                  final p = pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(children: [
                      Expanded(
                          flex: 5,
                          child: Center(child: Mascot(p.$1, height: 330))),
                      Text(p.$2,
                          textAlign: TextAlign.center,
                          style: AppText.heading(34, color: AppColors.green)),
                      const SizedBox(height: 22),
                      Text(p.$3,
                          textAlign: TextAlign.center, style: AppText.body(19)),
                      const Spacer(flex: 1),
                    ]),
                  );
                },
              ),
            ),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < pages.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == page
                          ? AppColors.green
                          : const Color(0xFFD9D9D9)),
                ),
            ]),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: last
                  ? PillButton(
                      label: 'Get Started',
                      icon: Icons.arrow_forward,
                      onTap: _finish)
                  : PillButton(
                      label: 'Next',
                      onTap: () => controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut)),
            ),
            const SizedBox(height: 28),
          ]),
        ),
      ),
    );
  }
}
