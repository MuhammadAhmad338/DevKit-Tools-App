import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.child});
  final Widget child;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation;
  late final Animation<double> scale;
  Timer? timer;
  bool complete = false;

  @override
  void initState() {
    super.initState();
    animation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    scale = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
    animation.forward();
    timer = Timer(const Duration(milliseconds: 1350), () {
      if (mounted) setState(() => complete = true);
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: const Duration(milliseconds: 350),
    switchInCurve: Curves.easeOut,
    switchOutCurve: Curves.easeIn,
    child: complete
        ? KeyedSubtree(key: const ValueKey('app'), child: widget.child)
        : Scaffold(
            key: const ValueKey('splash'),
            backgroundColor: AppTheme.brand,
            body: Center(
              child: FadeTransition(
                opacity: animation,
                child: ScaleTransition(
                  scale: scale,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _SplashMark(),
                      SizedBox(height: 20),
                      Text(
                        'DevKit Tools',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -.6,
                        ),
                      ),
                      SizedBox(height: 7),
                      Text(
                        'Build faster. Anywhere.',
                        style: TextStyle(
                          color: Color(0xFFDBEAFE),
                          fontSize: 14,
                          letterSpacing: .3,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
  );
}

class _SplashMark extends StatelessWidget {
  const _SplashMark();

  @override
  Widget build(BuildContext context) => Container(
    width: 84,
    height: 84,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 28,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: const Icon(LucideIcons.terminal, color: AppTheme.brand, size: 46),
  );
}
