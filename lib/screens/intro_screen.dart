import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import 'language_screen.dart';

class IntroScreen extends StatefulWidget {
  final AppState state;
  const IntroScreen({super.key, required this.state});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final PageController _pageController = PageController();
  int _page = 0;

  static const _pages = [
    (
      image: 'assets/images/intro_1.jpg',
      titleKey: 'intro_title_1',
      descKey: 'intro_desc_1',
    ),
    (
      image: 'assets/images/intro_2.jpg',
      titleKey: 'intro_title_2',
      descKey: 'intro_desc_2',
    ),
    (
      image: 'assets/images/intro_3.jpg',
      titleKey: 'intro_title_3',
      descKey: 'intro_desc_3',
    ),
  ];

  Future<void> _finish() async {
    await widget.state.completeIntro();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LanguageScreen(state: widget.state, isFirstRun: true),
      ),
    );
  }

  void _next() {
    if (_page < _pages.length - 1) {
      _pageController.nextPage(
        duration: AppTokens.normal,
        curve: AppTokens.easeOut,
      );
    } else {
      _finish();
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context, widget.state.languageCode);
    final theme = Theme.of(context);
    final isLast = _page == _pages.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with Skip button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s16, vertical: AppTokens.s8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _finish,
                    child: Text(s.tr('skip')),
                  ),
                ],
              ),
            ),

            // 3 swipeable intro slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final item = _pages[index];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxHeight < 520;
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(minHeight: constraints.maxHeight),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxWidth: 380,
                                  maxHeight: compact ? 220 : 300,
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(28),
                                  child: Image.asset(
                                    item.image,
                                    fit: BoxFit.contain,
                                    semanticLabel: s.tr(item.titleKey),
                                  ),
                                ),
                              ),
                              SizedBox(height: compact ? AppTokens.s20 : AppTokens.s32),
                              Text(
                                s.tr(item.titleKey),
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: AppTokens.s12),
                              ConstrainedBox(
                                constraints: const BoxConstraints(maxWidth: 340),
                                child: Text(
                                  s.tr(item.descKey),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyLarge?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),

            // Indicators + Next / Get Started CTA
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s24, AppTokens.s12, AppTokens.s24, AppTokens.s24),
              child: Row(
                children: [
                  Row(
                    children: List.generate(_pages.length, (i) {
                      final active = i == _page;
                      return AnimatedContainer(
                        duration: AppTokens.fast,
                        margin: const EdgeInsets.only(right: 8),
                        height: 8,
                        width: active ? 26 : 8,
                        decoration: BoxDecoration(
                          color: active ? theme.colorScheme.primary : theme.colorScheme.outline,
                          borderRadius: BorderRadius.circular(AppTokens.rPill),
                        ),
                      );
                    }),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: _next,
                    icon: Icon(
                      isLast ? Icons.check_rounded : Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                    label: Text(isLast ? s.tr('get_started') : s.tr('next')),
                    iconAlignment: IconAlignment.end,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
