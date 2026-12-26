import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../widgets/app_logo.dart';
import 'auth_screen.dart';

/// 1. Splash Screen — Obsidian luxury opening with animated ticking gold dial.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _navTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..forward();

    _navTimer = Timer(const Duration(milliseconds: 2600), _goToAuth);
  }

  void _goToAuth() {
    if (_navigated || !mounted) return;
    _navigated = true;
    _navTimer?.cancel();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, _, _) => const AuthScreen(),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _goToAuth,
      child: Scaffold(
        backgroundColor: AppColors.obsidian,
        body: Stack(
          children: [
            // Ambient radial gold glow behind the dial
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, -0.15),
                    radius: 0.72,
                    colors: [
                      AppColors.gold.withValues(alpha: 0.16),
                      AppColors.obsidian,
                    ],
                  ),
                ),
              ),
            ),

            // Center animated watch dial and wordmark
            Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final fade = CurvedAnimation(
                    parent: _controller,
                    curve: const Interval(0.0, 0.55, curve: Curves.easeOut),
                  ).value;
                  final slide = (1 - fade) * 18;
                  final progress = _controller.value;

                  return Opacity(
                    opacity: fade,
                    child: Transform.translate(
                      offset: Offset(0, slide),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedWatchDial(size: 118, progress: progress),
                          const SizedBox(height: 30),
                          const Text(
                            'AURELIUS',
                            style: TextStyle(
                              fontFamily: 'Georgia',
                              fontSize: 34,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 8,
                              color: AppColors.onDarkPrimary,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'GENÈVE  •  EST. 1894',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 4,
                              color: AppColors.gold,
                            ),
                          ),
                          const SizedBox(height: 44),
                          // Hairline golden loading bar
                          SizedBox(
                            width: 140,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: LinearProgressIndicator(
                                value: progress,
                                minHeight: 2,
                                backgroundColor: AppColors.darkHairline,
                                valueColor: const AlwaysStoppedAnimation<Color>(
                                  AppColors.gold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Subtle bottom motto
            const Positioned(
              bottom: 36,
              left: 0,
              right: 0,
              child: Text(
                'TIMELESS PRECISION  •  TAP TO ENTER',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 2.2,
                  color: AppColors.onDarkSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
