import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/models/catalog_data.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import '../widgets/ad_banner_slot.dart';
import '../widgets/common_widgets.dart';
import '../widgets/live_status_bar_preview.dart';
import '../widgets/reward_gate.dart';
import 'paywall_screen.dart';
import 'saved_screen.dart';
import 'setup_screen.dart';

class HomeScreen extends StatelessWidget {
  final AppState state;
  final VoidCallback onOpenGallery;
  final ValueChanged<int> onOpenStudio;

  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenGallery,
    required this.onOpenStudio,
  });

  Future<void> _toggleOverlay(BuildContext context, bool value) async {
    if (value && !state.overlayStatus.accessibilityEnabled) {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => SetupScreen(state: state)),
      );
      await state.refreshOverlayStatus();
      if (!state.overlayStatus.accessibilityEnabled) return;
    }
    await state.updateConfig(state.config.copyWith(enabled: value));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context, state.languageCode);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final a11yReady = state.overlayStatus.accessibilityEnabled;
    final featured = [
      for (final cat in state.stickerCategories)
        if (cat.id == 'divine') ...cat.items,
      for (final cat in state.stickerCategories)
        if (cat.id == 'superheroes') ...cat.items,
      if (state.stickerCategories.isNotEmpty)
        ...state.stickerCategories.first.items.take(6),
    ];

    final quickItems = [
      (tab: 0, icon: Icons.battery_charging_full_rounded, title: s.tr('tab_battery'), desc: s.tr('desc_battery'), bg: scheme.primaryContainer, fg: scheme.primary),
      (tab: 1, icon: Icons.mood_rounded, title: s.tr('tab_emoji'), desc: s.tr('desc_emoji'), bg: scheme.secondaryContainer, fg: scheme.secondary),
      (tab: 2, icon: Icons.palette_outlined, title: s.tr('tab_background'), desc: s.tr('desc_background'), bg: AppTokens.lightAmberContainer, fg: AppTokens.lightAmberText),
      (tab: 3, icon: Icons.wifi_rounded, title: s.tr('tab_icons'), desc: s.tr('desc_icons'), bg: scheme.surfaceContainerHighest, fg: scheme.onSurface),
      (tab: 4, icon: Icons.dashboard_customize_outlined, title: s.tr('tab_layout'), desc: s.tr('desc_layout'), bg: scheme.secondaryContainer, fg: scheme.secondary),
    ];

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: RefreshIndicator(
            onRefresh: state.refreshOverlayStatus,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppTokens.s16, AppTokens.s12, AppTokens.s16, AppTokens.s32),
              children: [
                // Header row with smaller, crisp single-line app name beside icon
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: Image.asset('assets/images/app_icon.jpg', width: 38, height: 38, fit: BoxFit.cover),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.tr('app_name'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w800,
                              height: 1.15,
                            ),
                          ),
                          Text(
                            s.tr('home_subtitle'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: s.tr('saved_looks'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => SavedScreen(state: state)),
                      ),
                      icon: const Icon(Icons.bookmark_outline_rounded),
                    ),
                    if (!state.isPro)
                      InkWell(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                        ),
                        borderRadius: BorderRadius.circular(AppTokens.rPill),
                        child: ProBadge(label: s.tr('pro_badge'), compact: true),
                      ),
                  ],
                ),

                const SizedBox(height: AppTokens.s16),

                // Live Interactive Status Bar Preview
                LiveStatusBarPreview(
                  config: state.config,
                  snapshot: state.overlayStatus.snapshot,
                  onTap: () => onOpenStudio(0),
                  hintText: s.tr('preview_hint'),
                ),

                const SizedBox(height: AppTokens.s16),

                // Master Enable/Disable Switch Card
                Card(
                  child: SwitchListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    value: state.config.enabled && a11yReady,
                    onChanged: (v) => _toggleOverlay(context, v),
                    secondary: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: (state.config.enabled && a11yReady)
                            ? scheme.secondaryContainer
                            : scheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        (state.config.enabled && a11yReady)
                            ? Icons.visibility_rounded
                            : Icons.visibility_off_outlined,
                        color: (state.config.enabled && a11yReady)
                            ? scheme.secondary
                            : scheme.onSurfaceVariant,
                      ),
                    ),
                    title: Text(s.tr('show_overlay'), style: theme.textTheme.titleMedium),
                    subtitle: Text(
                      (state.config.enabled && a11yReady)
                          ? s.tr('overlay_active')
                          : '${s.tr('overlay_inactive')} · Preview works without permission',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ),

                // Gentle Setup Banner (never blocks testing/preview!)
                if (!a11yReady) ...[
                  const SizedBox(height: AppTokens.s12),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(AppTokens.rCard),
                      border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.shield_outlined, color: scheme.primary),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.tr('setup_needed_title'),
                                style: theme.textTheme.titleSmall?.copyWith(color: scheme.onPrimaryContainer),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                s.tr('setup_needed_desc'),
                                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onPrimaryContainer),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => SetupScreen(state: state)),
                          ),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                          ),
                          child: Text(s.tr('setup_btn')),
                        ),
                      ],
                    ),
                  ),
                ],

                // Quick Customize Section
                SectionHeader(title: s.tr('quick_customize')),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: quickItems.length,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 220,
                    mainAxisExtent: 78,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemBuilder: (context, i) {
                    final item = quickItems[i];
                    return Material(
                      color: scheme.surface,
                      borderRadius: BorderRadius.circular(AppTokens.rCard),
                      child: InkWell(
                        onTap: () => onOpenStudio(item.tab),
                        borderRadius: BorderRadius.circular(AppTokens.rCard),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppTokens.rCard),
                            border: Border.all(color: scheme.outline),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: item.bg,
                                  borderRadius: BorderRadius.circular(11),
                                ),
                                child: Icon(item.icon, size: 20, color: item.fg),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      item.desc,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // One subtle inline banner ad between cards (auto-hidden for Pro users)
                if (!state.isPro) ...[
                  const SizedBox(height: AppTokens.s16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: AdBannerSlot(isPro: state.isPro),
                  ),
                ],

                // Featured & Divine Stickers Horizontal Strip (Rewarded ad + internet required for free users!)
                if (featured.isNotEmpty) ...[
                  SectionHeader(
                    title: s.tr('featured_stickers'),
                    actionLabel: s.tr('see_all'),
                    onAction: onOpenGallery,
                  ),
                  SizedBox(
                    height: 88,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: featured.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final asset = featured[i];
                        final selected = state.config.stickerAsset == asset;
                        final needsReward = !state.isPro && !state.isItemUnlocked(asset);
                        return InkWell(
                          onTap: () async {
                            final ok = await RewardGate.ensureUnlocked(
                              context,
                              state: state,
                              itemKey: asset,
                            );
                            if (!ok || !context.mounted) return;
                            await state.updateConfig(state.config.copyWith(stickerAsset: asset));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(s.tr('applied_success')), duration: const Duration(seconds: 1)),
                              );
                            }
                          },
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 82,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: selected ? scheme.secondaryContainer : scheme.surface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: selected ? scheme.secondary : scheme.outline,
                                width: selected ? 2 : 1,
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(child: Image.asset(asset, fit: BoxFit.contain)),
                                if (needsReward)
                                  const Positioned(
                                    right: -4,
                                    top: -4,
                                    child: Icon(Icons.play_circle_fill_rounded, size: 16, color: AppTokens.lightAmber),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                // Responsive Pro Upgrade Card (hidden for Pro users)
                if (!state.isPro) ...[
                  const SizedBox(height: AppTokens.s24),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isCompact = constraints.maxWidth < 340;
                      final padH = isCompact ? 14.0 : 20.0;
                      final padV = isCompact ? 16.0 : 20.0;
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                            ),
                            child: Stack(
                              children: [
                                Positioned.fill(
                                  child: Image.asset(
                                    'assets/images/pro_banner.jpg',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: isCompact ? 128 : 140,
                                    minWidth: double.infinity,
                                  ),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(horizontal: padH, vertical: padV),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.black.withValues(alpha: 0.62),
                                          Colors.black.withValues(alpha: 0.25),
                                          Colors.transparent,
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        FractionallySizedBox(
                                          widthFactor: isCompact ? 0.85 : 0.72,
                                          child: Text(
                                            s.tr('pro_title'),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleLarge?.copyWith(
                                              color: Colors.white,
                                              fontSize: isCompact ? 18 : 20,
                                              height: 1.2,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        FractionallySizedBox(
                                          widthFactor: isCompact ? 0.88 : 0.76,
                                          child: Text(
                                            s.tr('upgrade_sub'),
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                              color: Colors.white.withValues(alpha: 0.92),
                                              fontSize: isCompact ? 12.5 : 13.5,
                                              height: 1.3,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        Container(
                                          constraints: const BoxConstraints(minHeight: 38),
                                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFF5B041),
                                            borderRadius: BorderRadius.circular(AppTokens.rPill),
                                          ),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                const Icon(
                                                  Icons.workspace_premium_rounded,
                                                  size: 16,
                                                  color: Color(0xFF2B1B00),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  s.tr('upgrade_pro'),
                                                  maxLines: 1,
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w800,
                                                    color: Color(0xFF2B1B00),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
                const SizedBox(height: AppTokens.s16),
                Text(
                  '${state.allStickers.length} stickers · ${CatalogData.scenicThemes.length} themes · ${CatalogData.livePacks.length} animated packs',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
