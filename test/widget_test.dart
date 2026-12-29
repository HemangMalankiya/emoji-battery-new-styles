import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:voltmood_app/core/localization/app_strings.dart';
import 'package:voltmood_app/core/models/catalog_data.dart';
import 'package:voltmood_app/core/models/status_bar_config.dart';
import 'package:voltmood_app/core/services/app_state.dart';
import 'package:voltmood_app/core/theme/app_theme.dart';
import 'package:voltmood_app/main.dart';
import 'package:voltmood_app/screens/intro_screen.dart';
import 'package:voltmood_app/screens/language_screen.dart';
import 'package:voltmood_app/screens/main_shell.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('StatusBarConfig round-trip JSON preserves key customization fields', () {
    const original = StatusBarConfig(
      enabled: true,
      stickerAsset: 'assets/stickers/dragons/02.webp',
      batterySizeDp: 30,
      showPercent: true,
      bgThemeId: 'forest',
      liveOn: true,
      livePackId: 'rocket',
      clock24: true,
      dateOn: true,
      dateFormat: 'dd/MM',
      stickers: [PlacedSticker(emoji: '⭐', x: 0.4, y: 0.5, size: 18)],
    );
    final decoded = StatusBarConfig.fromJson(
      jsonDecode(original.encode()) as Map<String, dynamic>,
    );
    expect(decoded.enabled, isTrue);
    expect(decoded.stickerAsset, original.stickerAsset);
    expect(decoded.batterySizeDp, 30);
    expect(decoded.bgThemeId, 'forest');
    expect(decoded.liveOn, isTrue);
    expect(decoded.livePackId, 'rocket');
    expect(decoded.clock24, isTrue);
    expect(decoded.dateFormat, 'dd/MM');
    expect(decoded.stickers.length, 1);
    expect(decoded.stickers.first.emoji, '⭐');
  });

  test('Localization supports 20 languages including Gujarati and RTL Arabic', () {
    expect(AppStrings.languages.length, 20);
    expect(AppStrings.isRtlCode('ar'), isTrue);
    expect(AppStrings.isRtlCode('gu'), isFalse);
    expect(AppStrings('gu').tr('choose_language'), 'ભાષા પસંદ કરો');
    expect(AppStrings('en').tr('app_name'), 'Emoji Battery New Styles');
  });

  test('Catalog exposes 14 scenic themes and 11 live animated packs', () {
    expect(CatalogData.scenicThemes.length, 14);
    expect(CatalogData.livePacks.length, 11);
    expect(CatalogData.isStickerPro('assets/stickers/kitty/01.webp'), isFalse);
    expect(CatalogData.isStickerPro('assets/stickers/dragons/09.webp'), isTrue);
  });

  testWidgets('First-run Splash routes to 3-page IntroScreen then LanguageScreen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final state = AppState();
    addTearDown(state.dispose);
    await tester.runAsync(() => state.init(initServices: false));

    await tester.pumpWidget(VoltMoodApp(state: state));
    expect(find.text('Emoji Battery New Styles'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pumpAndSettle();

    expect(find.byType(IntroScreen), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Get started'), findsOneWidget);

    await tester.tap(find.text('Get started'));
    await tester.pumpAndSettle();
    expect(find.byType(LanguageScreen), findsOneWidget);
    expect(state.introSeen, isTrue);

    await tester.tap(find.text('Continue'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MainShell), findsOneWidget);
    expect(state.langSelected, isTrue);
  });

  testWidgets('Returning user skips Intro and Language straight to MainShell', (tester) async {
    SharedPreferences.setMockInitialValues({
      'vm_intro_seen': true,
      'vm_lang_selected': true,
      'vm_lang_code': 'gu',
    });
    final state = AppState();
    addTearDown(state.dispose);
    await tester.runAsync(() => state.init(initServices: false));

    await tester.pumpWidget(VoltMoodApp(state: state));
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(MainShell), findsOneWidget);
    expect(find.byType(IntroScreen), findsNothing);
    expect(find.byType(LanguageScreen), findsNothing);
  });

  test('Emoji Battery New Styles dark theme builds with high-contrast tokens', () {
    final theme = buildVoltMoodTheme(Brightness.dark);
    expect(theme.brightness, Brightness.dark);
    expect(theme.scaffoldBackgroundColor, AppTokens.darkBg);
    expect(theme.useMaterial3, isTrue);
  });
}
