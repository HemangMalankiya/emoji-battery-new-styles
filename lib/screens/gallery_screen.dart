import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/ads_service.dart';
import '../core/services/app_state.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/live_status_bar_preview.dart';
import '../widgets/reward_gate.dart';
import 'category_screen.dart';
import 'paywall_screen.dart';

class GalleryScreen extends StatefulWidget {
  final AppState state;
  final VoidCallback onOpenStudio;

  const GalleryScreen({
    super.key,
    required this.state,
    required this.onOpenStudio,
  });

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  String _filter = 'All';
  String _query = '';

  static const _filters = ['All', 'Divine', 'Superheroes', 'Favourites', 'Popular', 'Animals', 'Fantasy', 'Festive', 'Nature'];

  String _filterLabel(AppStrings s, String f) => switch (f) {
        'All' => s.tr('filter_all'),
        'Favourites' => s.tr('favourites'),
        'Popular' => s.tr('filter_popular'),
        'Animals' => s.tr('filter_animals'),
        'Fantasy' => s.tr('filter_fantasy'),
        'Festive' => s.tr('filter_festive'),
        'Nature' => s.tr('filter_nature'),
        _ => f,
      };

  void _openPreviewSheet(String assetPath) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StickerPreviewSheet(
        state: widget.state,
        assetPath: assetPath,
        onCustomize: () {
          Navigator.of(ctx).pop();
          widget.onOpenStudio();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context, widget.state.languageCode);
    final theme = Theme.of(context);
    final q = _query.trim().toLowerCase();

    final cats = widget.state.stickerCategories.where((c) {
      if (_filter != 'All' && _filter != 'Favourites' && c.group != _filter) return false;
      if (q.isEmpty) return true;
      return c.title.toLowerCase().contains(q) || c.group.toLowerCase().contains(q);
    }).toList();

    return SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s16, AppTokens.s12, AppTokens.s16, AppTokens.s12),
            child: Text(s.tr('gallery_title'), style: theme.textTheme.headlineMedium),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s16),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: s.tr('search_stickers'),
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: theme.colorScheme.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.colorScheme.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide(color: theme.colorScheme.outline),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTokens.s12),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s16),
              scrollDirection: Axis.horizontal,
              itemCount: _filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final f = _filters[i];
                final selected = _filter == f;
                return ChoiceChip(
                  label: Text(_filterLabel(s, f)),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = f),
                );
              },
            ),
          ),
          const SizedBox(height: AppTokens.s8),
          Expanded(
            child: _filter == 'Favourites'
                ? _buildFavourites(s)
                : cats.isEmpty
                    ? EmptyStateView(icon: Icons.search_off_rounded, title: s.tr('search_stickers'))
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(AppTokens.s16, 0, AppTokens.s16, AppTokens.s24),
                        itemCount: cats.length,
                        itemBuilder: (context, idx) {
                          final cat = cats[idx];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SectionHeader(
                                title: cat.title,
                                actionLabel: s.tr('see_all'),
                                onAction: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => CategoryScreen(
                                      state: widget.state,
                                      category: cat,
                                      onCustomize: widget.onOpenStudio,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 96,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: cat.items.length,
                                  separatorBuilder: (_, _) => const SizedBox(width: 10),
                                  itemBuilder: (context, i) {
                                    final asset = cat.items[i];
                                    return StickerTile(
                                      state: widget.state,
                                      assetPath: asset,
                                      onTap: () => _openPreviewSheet(asset),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavourites(AppStrings s) {
    final favs = widget.state.favourites.toList();
    if (favs.isEmpty) {
      return EmptyStateView(
        icon: Icons.favorite_border_rounded,
        title: s.tr('no_favourites'),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(AppTokens.s16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 120,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
      ),
      itemCount: favs.length,
      itemBuilder: (context, i) => StickerTile(
        state: widget.state,
        assetPath: favs[i],
        onTap: () => _openPreviewSheet(favs[i]),
      ),
    );
  }
}

class StickerTile extends StatelessWidget {
  final AppState state;
  final String assetPath;
  final VoidCallback onTap;

  const StickerTile({
    super.key,
    required this.state,
    required this.assetPath,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isLocked = !state.isPro && !state.isItemUnlocked(assetPath);
    final isActive = state.config.stickerAsset == assetPath;
    final isFav = state.favourites.contains(assetPath);

    return Material(
      color: isActive ? scheme.secondaryContainer : scheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 88,
          height: 88,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isActive ? scheme.secondary : scheme.outline,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              Positioned.fill(child: Image.asset(assetPath, fit: BoxFit.contain)),
              if (isLocked)
                Positioned(
                  right: -2,
                  top: -2,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: AppTokens.lightAmberContainer,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow_rounded, size: 12, color: AppTokens.lightAmberText),
                  ),
                ),
              if (isFav)
                const Positioned(
                  left: -2,
                  top: -2,
                  child: Icon(Icons.favorite_rounded, size: 14, color: AppTokens.lightPrimaryBright),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class StickerPreviewSheet extends StatelessWidget {
  final AppState state;
  final String assetPath;
  final VoidCallback onCustomize;

  const StickerPreviewSheet({
    super.key,
    required this.state,
    required this.assetPath,
    required this.onCustomize,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        final s = AppStrings.of(context, state.languageCode);
        final unlocked = state.isPro || state.isItemUnlocked(assetPath);
        final isFav = state.favourites.contains(assetPath);
        final previewCfg = state.config.copyWith(stickerAsset: assetPath);

        return SafeArea(
          child: Center(
            heightFactor: 1.0,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.all(AppTokens.s20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    LiveStatusBarPreview(
                      config: previewCfg,
                      snapshot: state.overlayStatus.snapshot,
                    ),
                    const SizedBox(height: AppTokens.s20),
                    Row(
                      children: [
                        Image.asset(assetPath, width: 72, height: 72, fit: BoxFit.contain),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!unlocked) const ProBadge(label: 'AD / PRO'),
                              const SizedBox(height: 4),
                              Text(
                                unlocked ? s.tr('try_look') : s.tr('watch_ad_unlock'),
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              if (!unlocked)
                                Text(
                                  'Internet required for free unlock',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: () => state.toggleFavourite(assetPath),
                          icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded),
                          color: isFav ? AppTokens.lightPrimaryBright : null,
                          tooltip: s.tr('favourites'),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.s20),
                    if (!unlocked) ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () async {
                            final ok = await RewardGate.ensureUnlocked(
                              context,
                              state: state,
                              itemKey: assetPath,
                            );
                            if (ok) {
                              await state.updateConfig(previewCfg);
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            }
                          },
                          icon: const Icon(Icons.play_circle_outline_rounded),
                          label: Text(s.tr('watch_ad_unlock')),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => PaywallScreen(state: state)),
                            );
                          },
                          icon: const Icon(Icons.workspace_premium_rounded),
                          label: Text(s.tr('unlock_pro')),
                        ),
                      ),
                    ] else ...[
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: () async {
                            await state.updateConfig(previewCfg);
                            await AdsService.instance.maybeShowInterstitial(isPro: state.isPro);
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(s.tr('applied_success'))),
                              );
                            }
                          },
                          child: Text(s.tr('try_look')),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () async {
                            await state.updateConfig(previewCfg);
                            onCustomize();
                          },
                          child: Text(s.tr('edit_in_studio')),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
