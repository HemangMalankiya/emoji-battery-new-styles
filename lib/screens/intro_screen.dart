import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import '../widgets/ad_banner_slot.dart';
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
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s16, vertical: AppTokens.s4),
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

            // 3 swipeable responsive intro slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _page = index),
                itemBuilder: (context, index) {
                  final item = _pages[index];
                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final compact = constraints.maxHeight < 460;
                      return Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s24),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxWidth: compact ? 220 : 320,
                                    maxHeight: compact ? 170 : 250,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(24),
                                    child: Image.asset(
                                      item.image,
                                      fit: BoxFit.contain,
                                      semanticLabel: s.tr(item.titleKey),
                                    ),
                                  ),
                                ),
                                SizedBox(height: compact ? AppTokens.s16 : AppTokens.s24),
                                Text(
                                  s.tr(item.titleKey),
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontSize: compact ? 20 : 22,
                                  ),
                                ),
                                const SizedBox(height: AppTokens.s12),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 340),
                                  child: Text(
                                    s.tr(item.descKey),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: compact ? 13 : 14.5,
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
              padding: const EdgeInsets.fromLTRB(AppTokens.s24, AppTokens.s8, AppTokens.s24, AppTokens.s12),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Row(
                  children: [
                    Row(
                      children: List.generate(_pages.length, (i) {
                        final active = i == _page;
                        return AnimatedContainer(
                          duration: AppTokens.fast,
                          margin: const EdgeInsets.only(right: 8),
                          height: 8,
                          width: active ? 24 : 8,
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
                        minimumSize: const Size(48, 46),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Banner Ad slot on all 3 intro screens (hidden for Pro users)
            AdBannerSlot(isPro: widget.state.isPro),
          ],
        ),
      ),
    );
  }
}
