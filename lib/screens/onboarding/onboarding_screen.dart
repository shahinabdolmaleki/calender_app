import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:calender_io/utils/app_theme.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(color: AppTheme.primaryPurple, borderRadius: BorderRadius.circular(10)),
                    child: const Icon(Icons.calendar_today_rounded, color: Colors.white, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Text('Calender.io', style: theme.textTheme.titleMedium),
                  const Spacer(),
                  Container(width: 28, height: 3, decoration: BoxDecoration(color: theme.colorScheme.outline, borderRadius: BorderRadius.circular(2))),
                ],
              ),
            ).animate().fadeIn(duration: 400.ms),

            Expanded(
              child: Stack(
                children: [
                  Positioned(
                    right: 0, bottom: 100,
                    child: Container(
                      width: 220, height: 280,
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2E1F6B) : const Color(0xFFE8E0FF),
                        borderRadius: const BorderRadius.only(topLeft: Radius.circular(120), bottomLeft: Radius.circular(60)),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        Text('Welcome!', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppTheme.primaryPurple))
                            .animate().fadeIn(delay: 200.ms),
                        const SizedBox(height: 8),
                        Text("It's Time to\nOrganize your\nDay!",
                            style: theme.textTheme.displayLarge?.copyWith(height: 1.2))
                            .animate().fadeIn(delay: 300.ms).slideX(begin: -0.2),
                        const SizedBox(height: 24),
                        Expanded(
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: Image.asset('assets/images/onboarding_woman.png', fit: BoxFit.cover, width: double.infinity),
                              ),
                              Positioned(
                                bottom: 16,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20)),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.chevron_left, color: Colors.white, size: 20),
                                      const SizedBox(width: 8),
                                      _dot(true), const SizedBox(width: 4),
                                      _dot(false), const SizedBox(width: 4),
                                      _dot(false),
                                      const SizedBox(width: 8),
                                      const Icon(Icons.chevron_right, color: Colors.white, size: 20),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ).animate().fadeIn(delay: 400.ms).scale(begin: const Offset(0.95, 0.95)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton(
                onPressed: () => Navigator.of(context).pushReplacementNamed('/home'),
                child: const Text('Get Started'),
              ).animate().fadeIn(delay: 600.ms).slideY(begin: 0.3),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dot(bool active) => Container(
    width: active ? 20 : 6, height: 6,
    decoration: BoxDecoration(color: active ? Colors.white : Colors.white54, borderRadius: BorderRadius.circular(3)),
  );
}
