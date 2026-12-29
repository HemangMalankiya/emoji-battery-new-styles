import 'dart:convert';
import 'package:flutter/material.dart';

class PlacedSticker {
  final String emoji;
  final double x; // 0.05..0.95
  final double y; // 0.15..0.85
  final double size; // sp/dp 12..28

  const PlacedSticker({
    required this.emoji,
    this.x = 0.5,
    this.y = 0.5,
    this.size = 16,
  });

  PlacedSticker copyWith({String? emoji, double? x, double? y, double? size}) => PlacedSticker(
        emoji: emoji ?? this.emoji,
        x: (x ?? this.x).clamp(0.05, 0.95),
        y: (y ?? this.y).clamp(0.15, 0.85),
        size: (size ?? this.size).clamp(12, 28),
      );

  Map<String, dynamic> toJson() => {'emoji': emoji, 'x': x, 'y': y, 'size': size};

  factory PlacedSticker.fromJson(Map<String, dynamic> j) => PlacedSticker(
        emoji: (j['emoji'] as String?) ?? '✨',
        x: ((j['x'] as num?)?.toDouble() ?? 0.5).clamp(0.05, 0.95),
        y: ((j['y'] as num?)?.toDouble() ?? 0.5).clamp(0.15, 0.85),
        size: ((j['size'] as num?)?.toDouble() ?? 16).clamp(12, 28),
      );
}

class StatusBarConfig {
  final bool enabled;
  final String stickerAsset;
  final int batterySizeDp;
  final bool showPercent;
  final int pctColor;
  final double pctSizeSp;

  // Background
  final bool bgUseTheme;
  final bool bgUseGradient;
  final String bgThemeId;
  final int bgColor;
  final int bgEndColor;
  final double bgAlpha;
  final String? bgImagePath;

  // Emoji & Animated Live Buddy
  final bool emojiOn;
  final String emoji;
  final double emojiSizeSp;
  final bool moodFollows;
  final bool gentleBounce;
  final bool liveOn;
  final String livePackId;
  final double liveSpeed;
  final double liveSizeSp;
  final List<PlacedSticker> stickers;

  // Clock & Date
  final bool clockOn;
  final bool clock24;
  final int clockColor;
  final double clockSizeSp;
  final bool dateOn;
  final String dateFormat;

  // System Icons
  final int sysIconColor;
  final double sysIconSizeSp;
  final bool showSignal;
  final bool showWifi;
  final bool showBluetooth;
  final bool showRinger;
  final bool showAlarm;
  final bool showHotspot;
  final bool showNotifIcons;
  final Map<String, int> iconColors;

  // Bar Layout
  final int barHeightDp;
  final int leftMarginDp;
  final int rightMarginDp;

  const StatusBarConfig({
    this.enabled = false,
    this.stickerAsset = 'assets/stickers/kitty/01.webp',
    this.batterySizeDp = 24,
    this.showPercent = true,
    this.pctColor = 0xFFFFFFFF,
    this.pctSizeSp = 12.0,
    this.bgUseTheme = true,
    this.bgUseGradient = true,
    this.bgThemeId = 'ocean_teal',
    this.bgColor = 0xFF0E7C7B,
    this.bgEndColor = 0xFF095256,
    this.bgAlpha = 0.96,
    this.bgImagePath,
    this.emojiOn = true,
    this.emoji = '😊',
    this.emojiSizeSp = 14.0,
    this.moodFollows = true,
    this.gentleBounce = true,
    this.liveOn = false,
    this.livePackId = 'sparkle',
    this.liveSpeed = 1.0,
    this.liveSizeSp = 15.0,
    this.stickers = const [],
    this.clockOn = true,
    this.clock24 = false,
    this.clockColor = 0xFFFFFFFF,
    this.clockSizeSp = 12.0,
    this.dateOn = false,
    this.dateFormat = 'd MMM',
    this.sysIconColor = 0xFFFFFFFF,
    this.sysIconSizeSp = 12.0,
    this.showSignal = true,
    this.showWifi = true,
    this.showBluetooth = false,
    this.showRinger = false,
    this.showAlarm = false,
    this.showHotspot = false,
    this.showNotifIcons = true,
    this.iconColors = const {},
    this.barHeightDp = 32,
    this.leftMarginDp = 14,
    this.rightMarginDp = 14,
  });

  static const StatusBarConfig defaults = StatusBarConfig();

  Color get bgColorObj => Color(bgColor);
  Color get bgEndColorObj => Color(bgEndColor);
  Color get clockColorObj => Color(clockColor);
  Color get pctColorObj => Color(pctColor);
  Color get sysIconColorObj => Color(sysIconColor);

  Color colorForIcon(String key) => Color(iconColors[key] ?? sysIconColor);

  StatusBarConfig copyWith({
    bool? enabled,
    String? stickerAsset,
    int? batterySizeDp,
    bool? showPercent,
    int? pctColor,
    double? pctSizeSp,
    bool? bgUseTheme,
    bool? bgUseGradient,
    String? bgThemeId,
    int? bgColor,
    int? bgEndColor,
    double? bgAlpha,
    String? bgImagePath,
    bool clearBgImage = false,
    bool? emojiOn,
    String? emoji,
    double? emojiSizeSp,
    bool? moodFollows,
    bool? gentleBounce,
    bool? liveOn,
    String? livePackId,
    double? liveSpeed,
    double? liveSizeSp,
    List<PlacedSticker>? stickers,
    bool? clockOn,
    bool? clock24,
    int? clockColor,
    double? clockSizeSp,
    bool? dateOn,
    String? dateFormat,
    int? sysIconColor,
    double? sysIconSizeSp,
    bool? showSignal,
    bool? showWifi,
    bool? showBluetooth,
    bool? showRinger,
    bool? showAlarm,
    bool? showHotspot,
    bool? showNotifIcons,
    Map<String, int>? iconColors,
    int? barHeightDp,
    int? leftMarginDp,
    int? rightMarginDp,
  }) {
    return StatusBarConfig(
      enabled: enabled ?? this.enabled,
      stickerAsset: stickerAsset ?? this.stickerAsset,
      batterySizeDp: batterySizeDp ?? this.batterySizeDp,
      showPercent: showPercent ?? this.showPercent,
      pctColor: pctColor ?? this.pctColor,
      pctSizeSp: pctSizeSp ?? this.pctSizeSp,
      bgUseTheme: bgUseTheme ?? this.bgUseTheme,
      bgUseGradient: bgUseGradient ?? this.bgUseGradient,
      bgThemeId: bgThemeId ?? this.bgThemeId,
      bgColor: bgColor ?? this.bgColor,
      bgEndColor: bgEndColor ?? this.bgEndColor,
      bgAlpha: bgAlpha ?? this.bgAlpha,
      bgImagePath: clearBgImage ? null : (bgImagePath ?? this.bgImagePath),
      emojiOn: emojiOn ?? this.emojiOn,
      emoji: emoji ?? this.emoji,
      emojiSizeSp: emojiSizeSp ?? this.emojiSizeSp,
      moodFollows: moodFollows ?? this.moodFollows,
      gentleBounce: gentleBounce ?? this.gentleBounce,
      liveOn: liveOn ?? this.liveOn,
      livePackId: livePackId ?? this.livePackId,
      liveSpeed: liveSpeed ?? this.liveSpeed,
      liveSizeSp: liveSizeSp ?? this.liveSizeSp,
      stickers: stickers ?? this.stickers,
      clockOn: clockOn ?? this.clockOn,
      clock24: clock24 ?? this.clock24,
      clockColor: clockColor ?? this.clockColor,
      clockSizeSp: clockSizeSp ?? this.clockSizeSp,
      dateOn: dateOn ?? this.dateOn,
      dateFormat: dateFormat ?? this.dateFormat,
      sysIconColor: sysIconColor ?? this.sysIconColor,
      sysIconSizeSp: sysIconSizeSp ?? this.sysIconSizeSp,
      showSignal: showSignal ?? this.showSignal,
      showWifi: showWifi ?? this.showWifi,
      showBluetooth: showBluetooth ?? this.showBluetooth,
      showRinger: showRinger ?? this.showRinger,
      showAlarm: showAlarm ?? this.showAlarm,
      showHotspot: showHotspot ?? this.showHotspot,
      showNotifIcons: showNotifIcons ?? this.showNotifIcons,
      iconColors: iconColors ?? this.iconColors,
      barHeightDp: barHeightDp ?? this.barHeightDp,
      leftMarginDp: leftMarginDp ?? this.leftMarginDp,
      rightMarginDp: rightMarginDp ?? this.rightMarginDp,
    );
  }

  Map<String, dynamic> toJson() => {
        'enabled': enabled,
        'stickerAsset': stickerAsset,
        'batterySizeDp': batterySizeDp,
        'showPercent': showPercent,
        'pctColor': pctColor,
        'pctSizeSp': pctSizeSp,
        'bgUseTheme': bgUseTheme,
        'bgUseGradient': bgUseGradient,
        'bgThemeId': bgThemeId,
        'bgColor': bgColor,
        'bgEndColor': bgEndColor,
        'bgAlpha': bgAlpha,
        'bgImagePath': bgImagePath,
        'emojiOn': emojiOn,
        'emoji': emoji,
        'emojiSizeSp': emojiSizeSp,
        'moodFollows': moodFollows,
        'gentleBounce': gentleBounce,
        'liveOn': liveOn,
        'livePackId': livePackId,
        'liveSpeed': liveSpeed,
        'liveSizeSp': liveSizeSp,
        'stickers': stickers.map((s) => s.toJson()).toList(),
        'clockOn': clockOn,
        'clock24': clock24,
        'clockColor': clockColor,
        'clockSizeSp': clockSizeSp,
        'dateOn': dateOn,
        'dateFormat': dateFormat,
        'sysIconColor': sysIconColor,
        'sysIconSizeSp': sysIconSizeSp,
        'showSignal': showSignal,
        'showWifi': showWifi,
        'showBluetooth': showBluetooth,
        'showRinger': showRinger,
        'showAlarm': showAlarm,
        'showHotspot': showHotspot,
        'showNotifIcons': showNotifIcons,
        'iconColors': iconColors,
        'barHeightDp': barHeightDp,
        'leftMarginDp': leftMarginDp,
        'rightMarginDp': rightMarginDp,
      };

  String encode() => jsonEncode(toJson());

  factory StatusBarConfig.fromJson(Map<String, dynamic> j) {
    final rawColors = (j['iconColors'] as Map?) ?? {};
    final iconColors = <String, int>{};
    rawColors.forEach((k, v) {
      if (v is int) iconColors[k.toString()] = v;
    });
    final rawStickers = (j['stickers'] as List?) ?? [];
    final stickers = rawStickers
        .whereType<Map>()
        .map((e) => PlacedSticker.fromJson(Map<String, dynamic>.from(e)))
        .take(8)
        .toList();
    return StatusBarConfig(
      enabled: (j['enabled'] as bool?) ?? false,
      stickerAsset: (j['stickerAsset'] as String?) ?? 'assets/stickers/kitty/01.webp',
      batterySizeDp: (j['batterySizeDp'] as num?)?.toInt() ?? 24,
      showPercent: (j['showPercent'] as bool?) ?? true,
      pctColor: (j['pctColor'] as num?)?.toInt() ?? 0xFFFFFFFF,
      pctSizeSp: (j['pctSizeSp'] as num?)?.toDouble() ?? 12.0,
      bgUseTheme: (j['bgUseTheme'] as bool?) ?? true,
      bgUseGradient: (j['bgUseGradient'] as bool?) ?? true,
      bgThemeId: (j['bgThemeId'] as String?) ?? 'ocean_teal',
      bgColor: (j['bgColor'] as num?)?.toInt() ?? 0xFF0E7C7B,
      bgEndColor: (j['bgEndColor'] as num?)?.toInt() ?? 0xFF095256,
      bgAlpha: (j['bgAlpha'] as num?)?.toDouble() ?? 0.96,
      bgImagePath: j['bgImagePath'] as String?,
      emojiOn: (j['emojiOn'] as bool?) ?? true,
      emoji: (j['emoji'] as String?) ?? '😊',
      emojiSizeSp: (j['emojiSizeSp'] as num?)?.toDouble() ?? 14.0,
      moodFollows: (j['moodFollows'] as bool?) ?? true,
      gentleBounce: (j['gentleBounce'] as bool?) ?? true,
      liveOn: (j['liveOn'] as bool?) ?? false,
      livePackId: (j['livePackId'] as String?) ?? 'sparkle',
      liveSpeed: (j['liveSpeed'] as num?)?.toDouble() ?? 1.0,
      liveSizeSp: (j['liveSizeSp'] as num?)?.toDouble() ?? 15.0,
      stickers: stickers,
      clockOn: (j['clockOn'] as bool?) ?? true,
      clock24: (j['clock24'] as bool?) ?? false,
      clockColor: (j['clockColor'] as num?)?.toInt() ?? 0xFFFFFFFF,
      clockSizeSp: (j['clockSizeSp'] as num?)?.toDouble() ?? 12.0,
      dateOn: (j['dateOn'] as bool?) ?? false,
      dateFormat: (j['dateFormat'] as String?) ?? 'd MMM',
      sysIconColor: (j['sysIconColor'] as num?)?.toInt() ?? 0xFFFFFFFF,
      sysIconSizeSp: (j['sysIconSizeSp'] as num?)?.toDouble() ?? 12.0,
      showSignal: (j['showSignal'] as bool?) ?? true,
      showWifi: (j['showWifi'] as bool?) ?? true,
      showBluetooth: (j['showBluetooth'] as bool?) ?? false,
      showRinger: (j['showRinger'] as bool?) ?? false,
      showAlarm: (j['showAlarm'] as bool?) ?? false,
      showHotspot: (j['showHotspot'] as bool?) ?? false,
      showNotifIcons: (j['showNotifIcons'] as bool?) ?? true,
      iconColors: iconColors,
      barHeightDp: (j['barHeightDp'] as num?)?.toInt() ?? 32,
      leftMarginDp: (j['leftMarginDp'] as num?)?.toInt() ?? 14,
      rightMarginDp: (j['rightMarginDp'] as num?)?.toInt() ?? 14,
    );
  }
}

class SavedLook {
  final String id;
  final String name;
  final DateTime createdAt;
  final StatusBarConfig config;

  const SavedLook({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.config,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'config': config.toJson(),
      };

  factory SavedLook.fromJson(Map<String, dynamic> j) => SavedLook(
        id: (j['id'] as String?) ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: (j['name'] as String?) ?? 'My Look',
        createdAt: DateTime.tryParse((j['createdAt'] as String?) ?? '') ?? DateTime.now(),
        config: StatusBarConfig.fromJson(Map<String, dynamic>.from((j['config'] as Map?) ?? {})),
      );
}
