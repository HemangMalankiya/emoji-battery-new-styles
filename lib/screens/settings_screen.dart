import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../core/services/overlay_bridge.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'help_screen.dart';
import 'language_screen.dart';
import 'paywall_screen.dart';
import 'saved_screen.dart';
import 'setup_screen.dart';

class SettingsScreen extends StatefulWidget {
  final AppState state;
  const SettingsScreen({super.key, required this.state});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    widget.state.refreshOverlayStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState appState) {
    if (appState == AppLifecycleState.resumed) {
      // Dynamically refresh battery optimization & permission statuses on return.
      widget.state.refreshOverlayStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _openBatteryOptimization() async {
    final opened = await OverlayBridge.openBatteryOptimizationSettings();
    if (!opened) {
      await OverlayBridge.openAppInfo();
    }
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await widget.state.refreshOverlayStatus();
  }

  void _showRateDialog(BuildContext context, AppStrings s) {
    int stars = 5;
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(s.tr('rate_us')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(s.tr('rate_prompt'), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final filled = i < stars;
                  return IconButton(
                    onPressed: () => setState(() => stars = i + 1),
                    icon: Icon(
                      filled ? Icons.star_rounded : Icons.star_border_rounded,
                      color: AppTokens.lightAmber,
                      size: 32,
                    ),
                  );
                }),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(s.tr('not_now'))),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(s.tr('thanks_rating'))),
                );
              },
              child: Text(s.tr('submit')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLicenseSheet(BuildContext context, AppStrings s) async {
    String licenseText;
    try {
      licenseText = await rootBundle.loadString('assets/stickers/LICENSE.txt');
    } catch (_) {
      licenseText = 'Character artwork: Microsoft Fluent Emoji (MIT License).';
    }
    if (!context.mounted) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (_, ctrl) => ListView(
          controller: ctrl,
          padding: const EdgeInsets.all(AppTokens.s20),
          children: [
            Text(s.tr('licenses'), style: Theme.of(ctx).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(licenseText, style: Theme.of(ctx).textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }

  void _showPolicySheet(BuildContext context, String title, String body) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(ctx).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Text(body, style: Theme.of(ctx).textTheme.bodyMedium),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final s = AppStrings.of(context, state.languageCode);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final currentLang = AppStrings.languages.firstWhere(
      (l) => l.code == state.languageCode,
      orElse: () => AppStrings.languages.first,
    );
    final batteryOptIgnored = state.overlayStatus.ignoringBatteryOptimizations;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppTokens.s16, AppTokens.s12, AppTokens.s16, AppTokens.s32),
            children: [
              Text(s.tr('settings_title'), style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppTokens.s16),

              // Pro status card
              Card(
                color: state.isPro ? scheme.secondaryContainer : scheme.surface,
                child: SettingTile(
                  icon: Icons.workspace_premium_rounded,
                  iconBg: AppTokens.lightAmberContainer,
                  iconColor: AppTokens.lightAmberText,
                  title: state.isPro ? s.tr('pro_active') : s.tr('upgrade_pro'),
                  subtitle: state.isPro ? 'All themes, stickers & ad-free unlocked' : s.tr('upgrade_sub'),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                  ),
                ),
              ),

              const SizedBox(height: AppTokens.s16),
              Card(
                child: Column(
                  children: [
                    SettingTile(
                      icon: Icons.language_rounded,
                      title: s.tr('language'),
                      subtitle: currentLang.nativeName,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => LanguageScreen(state: state)),
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.brightness_6_outlined,
                      title: s.tr('appearance'),
                      trailing: SegmentedButton<ThemeMode>(
                        showSelectedIcon: false,
                        style: const ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        segments: const [
                          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode_outlined, size: 18)),
                          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode_outlined, size: 18)),
                          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.smartphone_rounded, size: 18)),
                        ],
                        selected: {state.themeMode},
                        onSelectionChanged: (set) => state.setThemeMode(set.first),
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.bookmark_outline_rounded,
                      title: s.tr('saved_looks'),
                      subtitle: '${state.savedLooks.length} saved',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => SavedScreen(state: state)),
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.shield_outlined,
                      title: s.tr('setup_title'),
                      subtitle: state.overlayStatus.accessibilityEnabled ? s.tr('allowed') : s.tr('setup_btn'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => SetupScreen(state: state)),
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.battery_saver_rounded,
                      iconBg: batteryOptIgnored ? scheme.secondaryContainer : scheme.surfaceContainerHighest,
                      iconColor: batteryOptIgnored ? scheme.secondary : scheme.onSurface,
                      title: s.tr('battery_opt_title'),
                      subtitle: batteryOptIgnored
                          ? '${s.tr('allowed')} · Battery optimization disabled'
                          : s.tr('battery_opt_desc'),
                      trailing: batteryOptIgnored
                          ? Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: scheme.secondaryContainer,
                                borderRadius: BorderRadius.circular(AppTokens.rPill),
                              ),
                              child: Text(
                                s.tr('allowed'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: scheme.secondary,
                                ),
                              ),
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: _openBatteryOptimization,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTokens.s16),
              Card(
                child: Column(
                  children: [
                    SettingTile(
                      icon: Icons.help_outline_rounded,
                      title: s.tr('help_faq'),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => HelpScreen(state: state)),
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.star_outline_rounded,
                      title: s.tr('rate_us'),
                      onTap: () => _showRateDialog(context, s),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.share_outlined,
                      title: s.tr('share_app'),
                      onTap: () {
                        SharePlus.instance.share(
                          ShareParams(
                            text: 'Customize your status bar with Emoji Battery New Styles! Playful emoji batteries, scenic themes, and animated moods.',
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTokens.s16),
              Card(
                child: Column(
                  children: [
                    SettingTile(
                      icon: Icons.privacy_tip_outlined,
                      title: s.tr('privacy_policy'),
                      onTap: () => _showPolicySheet(
                        context,
                        s.tr('privacy_policy'),
                        'Emoji Battery New Styles keeps all your designs, favourites, and saved looks locally on your device. Accessibility permission is strictly limited to drawing your custom status bar overlay with canRetrieveWindowContent disabled. Notification access only counts active notifications and never reads text.',
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.description_outlined,
                      title: s.tr('terms_of_use'),
                      onTap: () => _showPolicySheet(
                        context,
                        s.tr('terms_of_use'),
                        'By using Emoji Battery New Styles you agree to only select background photos you own or have permission to use. Subscriptions and one-time purchases are processed securely through Google Play Billing.',
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.tune_rounded,
                      title: s.tr('ad_consent'),
                      onTap: () => _showPolicySheet(
                        context,
                        s.tr('ad_consent'),
                        'Free users see limited, non-intrusive ads served via Google Mobile Ads. Emoji Battery Pro removes all ads permanently.',
                      ),
                    ),
                    const Divider(indent: 72),
                    SettingTile(
                      icon: Icons.code_rounded,
                      title: s.tr('licenses'),
                      subtitle: 'Microsoft Fluent Emoji (MIT)',
                      onTap: () => _showLicenseSheet(context, s),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppTokens.s20),
              Center(
                child: Text('Emoji Battery New Styles v1.0.6', style: theme.textTheme.bodySmall),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
