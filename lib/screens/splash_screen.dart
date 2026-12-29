import 'dart:async';
import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import 'intro_screen.dart';
import 'language_screen.dart';
import 'main_shell.dart';

class SplashScreen extends StatefulWidget {
  final AppState state;
  const SplashScreen({super.key, required this.state});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
    _navTimer = Timer(const Duration(milliseconds: 1900), _goNext);
  }

  void _goNext() {
    if (!mounted) return;
    final Widget destination;
    if (!widget.state.introSeen) {
      destination = IntroScreen(state: widget.state);
    } else if (!widget.state.langSelected) {
      destination = LanguageScreen(state: widget.state, isFirstRun: true);
    } else {
      destination = MainShell(state: widget.state);
    }
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => destination,
        transitionsBuilder: (_, anim, _, child) => FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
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
    final s = AppStrings.of(context, widget.state.languageCode);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final disableMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: isDark ? AppTokens.darkBg : AppTokens.lightBg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s24, vertical: AppTokens.s20),
          child: Column(
            children: [
              const Spacer(flex: 2),
              ScaleTransition(
                scale: disableMotion
                    ? const AlwaysStoppedAnimation(1.0)
                    : CurvedAnimation(
                        parent: _controller,
                        curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
                      ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(36),
                  child: Image.asset(
                    'assets/images/splash_hero.jpg',
                    width: 240,
                    height: 240,
                    fit: BoxFit.cover,
                    semanticLabel: 'Emoji Battery New Styles mascot illustration',
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.s24),
              Text(
                s.tr('app_name'),
                style: theme.textTheme.displaySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppTokens.s8),
              Text(
                s.tr('splash_tagline'),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(flex: 3),
              AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.rPill),
                    child: SizedBox(
                      width: 148,
                      height: 6,
                      child: LinearProgressIndicator(
                        value: disableMotion ? 0.85 : _controller.value,
                        backgroundColor: theme.colorScheme.surfaceContainerHighest,
                        color: theme.colorScheme.secondary,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppTokens.s12),
              if (!widget.state.isPro)
                Text(
                  s.tr('splash_ads_note'),
                  style: theme.textTheme.bodySmall,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
