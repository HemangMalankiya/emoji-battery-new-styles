import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/localization/app_strings.dart';
import '../core/models/catalog_data.dart';
import '../core/models/status_bar_config.dart';
import '../core/services/ads_service.dart';
import '../core/services/app_state.dart';
import '../core/services/overlay_bridge.dart';
import '../core/theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import '../widgets/live_status_bar_preview.dart';
import '../widgets/reward_gate.dart';
import 'paywall_screen.dart';

class StudioScreen extends StatefulWidget {
  final AppState state;
  final int initialTab;

  const StudioScreen({
    super.key,
    required this.state,
    this.initialTab = 0,
  });

  @override
  State<StudioScreen> createState() => _StudioScreenState();
}

class _StudioScreenState extends State<StudioScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  String _emojiCat = 'Mood';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: widget.initialTab.clamp(0, 4));
  }

  @override
  void didUpdateWidget(covariant StudioScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTab != widget.initialTab && widget.initialTab >= 0 && widget.initialTab < 5) {
      _tabController.animateTo(widget.initialTab);
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _saveLookDialog() async {
    final s = AppStrings.of(context, widget.state.languageCode);
    final controller = TextEditingController(text: 'Look ${widget.state.savedLooks.length + 1}');
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('save_look')),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: InputDecoration(
            labelText: 'Name',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: Text(s.tr('cancel'))),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(controller.text), child: Text(s.tr('save_look'))),
        ],
      ),
    );
    controller.dispose();
    if (name == null || !mounted) return;
    final ok = await widget.state.saveCurrentLook(name);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(s.tr('saved_success'))));
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => PaywallScreen(state: widget.state)));
    }
  }

  Future<void> _confirmReset() async {
    final s = AppStrings.of(context, widget.state.languageCode);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(s.tr('reset_title')),
        content: Text(s.tr('reset_msg')),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: Text(s.tr('cancel'))),
          FilledButton(onPressed: () => Navigator.of(ctx).pop(true), child: Text(s.tr('reset'))),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.state.resetConfig();
    }
  }

  Future<void> _pickBgPhoto() async {
    try {
      final picker = ImagePicker();
      final img = await picker.pickImage(source: ImageSource.gallery, maxWidth: 1080);
      if (img != null) {
        final persisted = await OverlayBridge.persistBgImage(img.path);
        final stablePath = persisted ?? img.path;
        await widget.state.updateConfig(
          widget.state.config.copyWith(bgImagePath: stablePath, bgUseTheme: false),
        );
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context, widget.state.languageCode);
    final theme = Theme.of(context);
    final cfg = widget.state.config;

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              // Top Header + Live Preview (pinned!)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppTokens.s16, AppTokens.s12, AppTokens.s16, AppTokens.s8),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            s.tr('nav_studio'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.headlineSmall,
                          ),
                        ),
                        IconButton(
                          onPressed: _confirmReset,
                          tooltip: s.tr('reset'),
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                        OutlinedButton.icon(
                          onPressed: _saveLookDialog,
                          icon: const Icon(Icons.bookmark_add_outlined, size: 17),
                          label: Text(s.tr('save_look')),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(44, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                        ),
                        const SizedBox(width: 6),
                        FilledButton(
                          onPressed: () async {
                            await widget.state.updateConfig(cfg);
                            await AdsService.instance.maybeShowInterstitial(isPro: widget.state.isPro);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(s.tr('applied_success'))),
                              );
                            }
                          },
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(44, 38),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          child: Text(s.tr('apply')),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.s12),
                    LiveStatusBarPreview(
                      config: cfg,
                      snapshot: widget.state.overlayStatus.snapshot,
                      interactive: true,
                      hintText: cfg.stickers.isNotEmpty ? s.tr('preview_hint') : null,
                      onStickersChanged: (next) =>
                          widget.state.updateConfig(cfg.copyWith(stickers: next)),
                    ),
                  ],
                ),
              ),

              // 5 Editor Tabs
              TabBar(
                controller: _tabController,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [
                  Tab(text: s.tr('tab_battery')),
                  Tab(text: s.tr('tab_emoji')),
                  Tab(text: s.tr('tab_background')),
                  Tab(text: s.tr('tab_icons')),
                  Tab(text: s.tr('tab_layout')),
                ],
              ),
              const Divider(height: 1),

              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildBatteryTab(s, cfg),
                    _buildEmojiTab(s, cfg),
                    _buildThemeTab(s, cfg),
                    _buildIconsTab(s, cfg),
                    _buildLayoutTab(s, cfg),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBatteryTab(AppStrings s, StatusBarConfig cfg) {
    final stickers = [
      for (final c in widget.state.stickerCategories)
        if (c.id == 'divine') ...c.items,
      for (final c in widget.state.stickerCategories)
        if (c.id == 'superheroes') ...c.items,
      ...widget.state.allStickers.where((p) => !p.contains('/divine/') && !p.contains('/superheroes/')).take(16),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppTokens.s16),
      children: [
        Text(s.tr('featured_stickers'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppTokens.s12),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: stickers.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) {
              final asset = stickers[i];
              final selected = cfg.stickerAsset == asset;
              final scheme = Theme.of(context).colorScheme;
              return InkWell(
                onTap: () async {
                  final ok = await RewardGate.ensureUnlocked(
                    context,
                    state: widget.state,
                    itemKey: asset,
                  );
                  if (!ok) return;
                  await widget.state.updateConfig(cfg.copyWith(stickerAsset: asset));
                },
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: 72,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: selected ? scheme.secondaryContainer : scheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? scheme.secondary : scheme.outline,
                      width: selected ? 2 : 1,
                    ),
                  ),
                  child: Image.asset(asset, fit: BoxFit.contain),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppTokens.s20),
        SliderRow(
          label: s.tr('size'),
          value: cfg.batterySizeDp.toDouble(),
          min: 18,
          max: 36,
          valueText: '${cfg.batterySizeDp} dp',
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(batterySizeDp: v.round())),
        ),
        const SizedBox(height: AppTokens.s8),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.tr('show_percent')),
          value: cfg.showPercent,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showPercent: v)),
        ),
        if (cfg.showPercent) ...[
          SliderRow(
            label: '${s.tr('show_percent')} · ${s.tr('size')}',
            value: cfg.pctSizeSp,
            min: 10,
            max: 17,
            valueText: '${cfg.pctSizeSp.round()} sp',
            onChanged: (v) => widget.state.updateConfig(cfg.copyWith(pctSizeSp: v)),
          ),
          const SizedBox(height: AppTokens.s8),
          Text(s.tr('text_color'), style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ColorSwatchRow(
            colors: CatalogData.fgSwatches,
            selected: cfg.pctColorObj,
            onSelected: (c) => widget.state.updateConfig(cfg.copyWith(pctColor: c.toARGB32())),
          ),
        ],
      ],
    );
  }

  Widget _buildEmojiTab(AppStrings s, StatusBarConfig cfg) {
    final emojis = CatalogData.emojiCategories[_emojiCat] ?? [];
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppTokens.s16),
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.tr('tab_emoji')),
          value: cfg.emojiOn,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(emojiOn: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.tr('mood_follows')),
          value: cfg.moodFollows,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(moodFollows: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.tr('gentle_bounce')),
          value: cfg.gentleBounce,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(gentleBounce: v)),
        ),
        SliderRow(
          label: s.tr('size'),
          value: cfg.emojiSizeSp,
          min: 11,
          max: 20,
          valueText: '${cfg.emojiSizeSp.round()} sp',
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(emojiSizeSp: v)),
        ),

        const Divider(height: 24),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.tr('live_emoji')),
          value: cfg.liveOn,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(liveOn: v)),
        ),
        if (cfg.liveOn) ...[
          SizedBox(
            height: 48,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: CatalogData.livePacks.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final pack = CatalogData.livePacks[i];
                final selected = cfg.livePackId == pack.id;
                final locked = pack.isPro && !widget.state.isItemUnlocked('live_${pack.id}');
                return ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${pack.frames.first} ${pack.name}'),
                      if (locked) ...[
                        const SizedBox(width: 4),
                        const Icon(Icons.lock_rounded, size: 13),
                      ],
                    ],
                  ),
                  selected: selected,
                  onSelected: (_) async {
                    if (locked) {
                      final ok = await RewardGate.ensureUnlocked(
                        context,
                        state: widget.state,
                        itemKey: 'live_${pack.id}',
                      );
                      if (!ok) return;
                    }
                    await widget.state.updateConfig(cfg.copyWith(livePackId: pack.id));
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SliderRow(
            label: s.tr('speed'),
            value: cfg.liveSpeed,
            min: 0.5,
            max: 2.2,
            valueText: '${cfg.liveSpeed.toStringAsFixed(1)}×',
            onChanged: (v) => widget.state.updateConfig(cfg.copyWith(liveSpeed: v)),
          ),
        ],

        const Divider(height: 24),
        Text(s.tr('placed_stickers_title'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(s.tr('place_hint'), style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 10),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: CatalogData.emojiCategories.keys.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final key = CatalogData.emojiCategories.keys.elementAt(i);
              return ChoiceChip(
                label: Text(key),
                selected: _emojiCat == key,
                onSelected: (_) => setState(() => _emojiCat = key),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: emojis.map((e) {
            return InkWell(
              onTap: () async {
                if (cfg.stickers.length >= 8) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(s.tr('max_eight'))),
                  );
                  return;
                }
                final ok = await RewardGate.ensureUnlocked(
                  context,
                  state: widget.state,
                  itemKey: 'placed_emoji_$e',
                );
                if (!ok) return;
                final x = 0.25 + (cfg.stickers.length * 0.08).clamp(0.0, 0.55);
                final list = [...cfg.stickers, PlacedSticker(emoji: e, x: x, y: 0.5, size: 16)];
                await widget.state.updateConfig(cfg.copyWith(stickers: list, emoji: e));
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scheme.outline),
                ),
                child: Text(e, style: const TextStyle(fontSize: 22)),
              ),
            );
          }).toList(),
        ),
        if (cfg.stickers.isNotEmpty) ...[
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => widget.state.updateConfig(cfg.copyWith(stickers: [])),
              icon: const Icon(Icons.delete_sweep_outlined),
              label: Text(s.tr('delete')),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildThemeTab(AppStrings s, StatusBarConfig cfg) {
    final scheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.all(AppTokens.s16),
      children: [
        Text(s.tr('scenic_themes'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppTokens.s12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: CatalogData.scenicThemes.length,
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 180,
            mainAxisExtent: 64,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
          ),
          itemBuilder: (context, i) {
            final t = CatalogData.scenicThemes[i];
            final selected = cfg.bgUseTheme && cfg.bgThemeId == t.id;
            final locked = t.isPro && !widget.state.isItemUnlocked('theme_${t.id}');
            return InkWell(
              onTap: () async {
                if (locked) {
                  final ok = await RewardGate.ensureUnlocked(
                    context,
                    state: widget.state,
                    itemKey: 'theme_${t.id}',
                  );
                  if (!ok) return;
                }
                await widget.state.updateConfig(
                  cfg.copyWith(
                    bgUseTheme: true,
                    bgThemeId: t.id,
                    bgColor: t.start.toARGB32(),
                    bgEndColor: t.end.toARGB32(),
                    bgUseGradient: true,
                    clockColor: t.fgColor.toARGB32(),
                    pctColor: t.fgColor.toARGB32(),
                    sysIconColor: t.fgColor.toARGB32(),
                    clearBgImage: true,
                  ),
                );
              },
              borderRadius: BorderRadius.circular(14),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [t.start, t.end]),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: selected ? scheme.primary : Colors.black12,
                    width: selected ? 3 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: t.fgColor, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                    ),
                    if (locked)
                      Icon(Icons.lock_rounded, size: 15, color: t.fgColor)
                    else if (selected)
                      Icon(Icons.check_circle_rounded, size: 16, color: t.fgColor),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: AppTokens.s20),
        Text(s.tr('solid_colors'), style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        ColorSwatchRow(
          colors: CatalogData.solidSwatches,
          selected: cfg.bgColorObj,
          onSelected: (c) => widget.state.updateConfig(
            cfg.copyWith(
              bgUseTheme: false,
              bgUseGradient: false,
              bgColor: c.toARGB32(),
              bgEndColor: c.toARGB32(),
              clearBgImage: true,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.s16),
        SliderRow(
          label: s.tr('opacity'),
          value: cfg.bgAlpha,
          min: 0.25,
          max: 1.0,
          valueText: '${(cfg.bgAlpha * 100).round()}%',
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(bgAlpha: v)),
        ),
        const SizedBox(height: AppTokens.s12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _pickBgPhoto,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(s.tr('pick_photo_bg')),
              ),
            ),
            if (cfg.bgImagePath != null) ...[
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () async {
                  await OverlayBridge.clearBgImage();
                  await widget.state.updateConfig(cfg.copyWith(clearBgImage: true, bgUseTheme: true));
                },
                icon: const Icon(Icons.close_rounded),
                tooltip: s.tr('clear_photo'),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildIconsTab(AppStrings s, StatusBarConfig cfg) {
    return ListView(
      padding: const EdgeInsets.all(AppTokens.s16),
      children: [
        Text(s.tr('all_icons_color'), style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        ColorSwatchRow(
          colors: CatalogData.fgSwatches,
          selected: cfg.sysIconColorObj,
          onSelected: (c) => widget.state.updateConfig(
            cfg.copyWith(sysIconColor: c.toARGB32(), iconColors: {}),
          ),
        ),
        const SizedBox(height: AppTokens.s12),
        SliderRow(
          label: s.tr('size'),
          value: cfg.sysIconSizeSp,
          min: 9,
          max: 16,
          valueText: '${cfg.sysIconSizeSp.round()} sp',
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(sysIconSizeSp: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.signal_cellular_alt_rounded),
          title: Text(s.tr('signal')),
          value: cfg.showSignal,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showSignal: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.wifi_rounded),
          title: Text(s.tr('wifi')),
          value: cfg.showWifi,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showWifi: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.bluetooth_rounded),
          title: Text(s.tr('bluetooth')),
          value: cfg.showBluetooth,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showBluetooth: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.vibration_rounded),
          title: Text(s.tr('ringer')),
          value: cfg.showRinger,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showRinger: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.alarm_rounded),
          title: Text(s.tr('alarm')),
          value: cfg.showAlarm,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showAlarm: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.wifi_tethering_rounded),
          title: Text(s.tr('hotspot')),
          value: cfg.showHotspot,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showHotspot: v)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: const Icon(Icons.notifications_outlined),
          title: Text(s.tr('notif_icons')),
          value: cfg.showNotifIcons,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(showNotifIcons: v)),
        ),
      ],
    );
  }

  Widget _buildLayoutTab(AppStrings s, StatusBarConfig cfg) {
    return ListView(
      padding: const EdgeInsets.all(AppTokens.s16),
      children: [
        SliderRow(
          label: s.tr('bar_height'),
          value: cfg.barHeightDp.toDouble().clamp(22, 64),
          min: 22,
          max: 64,
          valueText: '${cfg.barHeightDp} dp',
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(barHeightDp: v.round())),
        ),
        SliderRow(
          label: s.tr('left_margin'),
          value: cfg.leftMarginDp.toDouble().clamp(0, 100),
          min: 0,
          max: 100,
          valueText: '${cfg.leftMarginDp} dp',
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(leftMarginDp: v.round())),
        ),
        SliderRow(
          label: s.tr('right_margin'),
          value: cfg.rightMarginDp.toDouble().clamp(0, 100),
          min: 0,
          max: 100,
          valueText: '${cfg.rightMarginDp} dp',
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(rightMarginDp: v.round())),
        ),
        const Divider(height: 24),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(s.tr('show_clock')),
          value: cfg.clockOn,
          onChanged: (v) => widget.state.updateConfig(cfg.copyWith(clockOn: v)),
        ),
        if (cfg.clockOn) ...[
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.tr('clock_24')),
            value: cfg.clock24,
            onChanged: (v) => widget.state.updateConfig(cfg.copyWith(clock24: v)),
          ),
          SliderRow(
            label: '${s.tr('show_clock')} · ${s.tr('size')}',
            value: cfg.clockSizeSp,
            min: 10,
            max: 17,
            valueText: '${cfg.clockSizeSp.round()} sp',
            onChanged: (v) => widget.state.updateConfig(cfg.copyWith(clockSizeSp: v)),
          ),
          Text(s.tr('text_color'), style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          ColorSwatchRow(
            colors: CatalogData.fgSwatches,
            selected: cfg.clockColorObj,
            onSelected: (c) => widget.state.updateConfig(cfg.copyWith(clockColor: c.toARGB32())),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.tr('show_date')),
            value: cfg.dateOn,
            onChanged: (v) => widget.state.updateConfig(cfg.copyWith(dateOn: v)),
          ),
          if (cfg.dateOn) ...[
            Text(s.tr('date_format'), style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: CatalogData.dateFormats.map((fmt) {
                return ChoiceChip(
                  label: Text(fmt),
                  selected: cfg.dateFormat == fmt,
                  onSelected: (_) => widget.state.updateConfig(cfg.copyWith(dateFormat: fmt)),
                );
              }).toList(),
            ),
          ],
        ],
      ],
    );
  }
}
