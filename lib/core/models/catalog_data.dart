import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ScenicTheme {
  final String id;
  final String name;
  final Color start;
  final Color end;
  final Color fgColor;
  final bool isPro;
  final String motif; // 'waves', 'clouds', 'stars', 'leaves', 'sun', 'aurora', 'none'

  const ScenicTheme({
    required this.id,
    required this.name,
    required this.start,
    required this.end,
    required this.fgColor,
    this.isPro = false,
    this.motif = 'none',
  });
}

class LiveEmojiPack {
  final String id;
  final String name;
  final List<String> frames;
  final bool isPro;

  const LiveEmojiPack({
    required this.id,
    required this.name,
    required this.frames,
    this.isPro = false,
  });
}

class StickerCategory {
  final String id;
  final String title;
  final String group; // Animals, Fantasy, Festive, Nature, Popular
  final List<String> items; // Flutter asset paths

  const StickerCategory({
    required this.id,
    required this.title,
    required this.group,
    required this.items,
  });
}

class CatalogData {
  CatalogData._();

  static const List<ScenicTheme> scenicThemes = [
    ScenicTheme(
      id: 'ocean_teal',
      name: 'Studio Teal',
      start: Color(0xFF0E7C7B),
      end: Color(0xFF084C52),
      fgColor: Colors.white,
      motif: 'waves',
    ),
    ScenicTheme(
      id: 'warm_coral',
      name: 'Terracotta',
      start: Color(0xFFE85D3F),
      end: Color(0xFFBA3B24),
      fgColor: Colors.white,
      motif: 'sun',
    ),
    ScenicTheme(
      id: 'sunshine',
      name: 'Golden Hour',
      start: Color(0xFFF6B93B),
      end: Color(0xFFE58E26),
      fgColor: Color(0xFF2B1B00),
      motif: 'sun',
    ),
    ScenicTheme(
      id: 'mint_breeze',
      name: 'Mint Dew',
      start: Color(0xFF81CFC7),
      end: Color(0xFF3E9E98),
      fgColor: Color(0xFF062928),
      motif: 'clouds',
    ),
    ScenicTheme(
      id: 'peach_sky',
      name: 'Peach Sky',
      start: Color(0xFFF7B79C),
      end: Color(0xFFE88D6D),
      fgColor: Color(0xFF361409),
      motif: 'clouds',
    ),
    ScenicTheme(
      id: 'midnight',
      name: 'Night Slate',
      start: Color(0xFF1D2430),
      end: Color(0xFF0F131A),
      fgColor: Color(0xFFF5F2EC),
      motif: 'stars',
    ),
    ScenicTheme(
      id: 'forest',
      name: 'Pine Forest',
      start: Color(0xFF2E5E4E),
      end: Color(0xFF1B3B31),
      fgColor: Colors.white,
      isPro: true,
      motif: 'leaves',
    ),
    ScenicTheme(
      id: 'sunset_dusk',
      name: 'Amber Sunset',
      start: Color(0xFFDC684A),
      end: Color(0xFF7A342B),
      fgColor: Colors.white,
      isPro: true,
      motif: 'sun',
    ),
    ScenicTheme(
      id: 'cloud_sky',
      name: 'Clear Sky',
      start: Color(0xFF4A90B8),
      end: Color(0xFF2B5F82),
      fgColor: Colors.white,
      isPro: true,
      motif: 'clouds',
    ),
    ScenicTheme(
      id: 'espresso',
      name: 'Espresso',
      start: Color(0xFF3B2F2F),
      end: Color(0xFF201818),
      fgColor: Color(0xFFFAF3EB),
      isPro: true,
      motif: 'stars',
    ),
    ScenicTheme(
      id: 'sage_linen',
      name: 'Sage Linen',
      start: Color(0xFFCBD9C9),
      end: Color(0xFF9EB59B),
      fgColor: Color(0xFF1B2B19),
      isPro: true,
      motif: 'leaves',
    ),
    ScenicTheme(
      id: 'deep_ocean',
      name: 'Deep Tide',
      start: Color(0xFF124559),
      end: Color(0xFF01161E),
      fgColor: Color(0xFFEBF5F7),
      isPro: true,
      motif: 'waves',
    ),
    ScenicTheme(
      id: 'sand_blossom',
      name: 'Warm Blossom',
      start: Color(0xFFF3D5C1),
      end: Color(0xFFD49A89),
      fgColor: Color(0xFF3B1E14),
      isPro: true,
      motif: 'clouds',
    ),
    ScenicTheme(
      id: 'aurora_pine',
      name: 'Aurora Tide',
      start: Color(0xFF0F6B5D),
      end: Color(0xFF193549),
      fgColor: Color(0xFFEAFBF7),
      isPro: true,
      motif: 'aurora',
    ),
  ];

  static ScenicTheme themeById(String id) =>
      scenicThemes.firstWhere((t) => t.id == id, orElse: () => scenicThemes.first);

  static const List<Color> solidSwatches = [
    Color(0xFF0E7C7B),
    Color(0xFFE85D3F),
    Color(0xFF1A1715),
    Color(0xFF2E5E4E),
    Color(0xFF1F4E79),
    Color(0xFFD97706),
    Color(0xFF5C4B51),
    Color(0xFFFAF7F2),
    Color(0xFFF3D5C1),
    Color(0xFF81CFC7),
    Color(0xFFE8C547),
    Color(0xFF3B2F2F),
  ];

  static const List<Color> fgSwatches = [
    Colors.white,
    Color(0xFF1A1715),
    Color(0xFFFFD166),
    Color(0xFF7CE8E4),
    Color(0xFFFF9B82),
    Color(0xFFCBF3D2),
    Color(0xFFFDE68A),
    Color(0xFFCBD5E1),
  ];

  static const List<String> dateFormats = [
    'd MMM',
    'EEE, MMM d',
    'dd/MM',
    'MMM d, yyyy',
  ];

  static const List<LiveEmojiPack> livePacks = [
    LiveEmojiPack(id: 'sparkle', name: 'Sparkle', frames: ['✨', '⭐', '🌟', '💫']),
    LiveEmojiPack(id: 'heartbeat', name: 'Heartbeat', frames: ['❤️', '🧡', '💛', '🧡']),
    LiveEmojiPack(id: 'fire', name: 'Flame', frames: ['🔥', '✨', '⚡', '🔥']),
    LiveEmojiPack(id: 'weather', name: 'Weather', frames: ['☀️', '⛅', '☁️', '🌦️']),
    LiveEmojiPack(id: 'moon', name: 'Moon', frames: ['🌑', '🌒', '🌓', '🌕']),
    LiveEmojiPack(id: 'cat', name: 'Happy Cat', frames: ['😺', '😸', '😻', '😺'], isPro: true),
    LiveEmojiPack(id: 'mood', name: 'Mood', frames: ['😊', '😄', '🤩', '😌'], isPro: true),
    LiveEmojiPack(id: 'rocket', name: 'Rocket', frames: ['🚀', '☄️', '🌟', '🛸'], isPro: true),
    LiveEmojiPack(id: 'dino', name: 'Dino', frames: ['🦕', '🦖', '🌿', '🥚'], isPro: true),
    LiveEmojiPack(id: 'clock', name: 'Clock', frames: ['🕛', '🕒', '🕕', '🕘'], isPro: true),
    LiveEmojiPack(id: 'ocean', name: 'Ocean', frames: ['🐚', '🐠', '🌊', '🐢'], isPro: true),
  ];

  static const Map<String, List<String>> emojiCategories = {
    'Mood': ['😊', '😄', '🥰', '😎', '🤩', '😴', '🥳', '😌', '🤗', '😇'],
    'Animals': ['🐱', '🐶', '🐻', '🦊', '🐼', '🐸', '🦋', '🐢', '🐰', '🐝'],
    'Nature': ['☀️', '🌙', '⭐', '🌈', '🌸', '🍀', '🔥', '❄️', '⚡', '🌊'],
    'Food': ['🍓', '🍑', '🥑', '☕', '🍩', '🍉', '🍋', '🥐', '🧋', '🍒'],
    'Symbols': ['❤️', '🧡', '💛', '💚', '✨', '💫', '💎', '🎵', '🎯', '🚀'],
    'Festive': ['🎄', '🎃', '🎁', '🎈', '🎉', '⛄', '🪔', '🪁', '🎆', '👑'],
  };

  /// Determines whether a sticker asset is free or Pro.
  /// First 4 stickers in each category (and all of trending/kitty/doggo/teddy) are free.
  static bool isStickerPro(String assetPath) {
    final lower = assetPath.toLowerCase();
    if (lower.contains('/trending/') ||
        lower.contains('/divine/') ||
        lower.contains('/kitty/') ||
        lower.contains('/doggo/') ||
        lower.contains('/teddy/')) {
      return false;
    }
    final match = RegExp(r'/(\d+)\.webp$').firstMatch(lower);
    if (match != null) {
      final num = int.tryParse(match.group(1)!) ?? 1;
      return num > 4;
    }
    return false;
  }

  static String _groupForCategory(String id) {
    switch (id) {
      case 'divine':
        return 'Divine';
      case 'superheroes':
        return 'Superheroes';
      case 'doggo':
      case 'kitty':
      case 'teddy':
        return 'Animals';
      case 'dragons':
      case 'magic':
      case 'heroes':
        return 'Fantasy';
      case 'christmas':
      case 'halloween':
      case 'love':
        return 'Festive';
      case 'ocean':
      case 'fruit':
      case 'space':
        return 'Nature';
      default:
        return 'Popular';
    }
  }

  static String _cleanTitle(String id, String rawTitle) {
    // Strip leading emoji so UI stays clean and consistent (no emoji as structural icon!).
    final stripped = rawTitle.replaceFirst(RegExp(r'^[^\w]+'), '').trim();
    if (stripped.isNotEmpty) return stripped;
    return id[0].toUpperCase() + id.substring(1);
  }

  static Future<List<StickerCategory>> loadStickers() async {
    try {
      final raw = await rootBundle.loadString('assets/stickers/index.json');
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final cats = (decoded['categories'] as List?) ?? [];
      return cats.whereType<Map>().map((c) {
        final id = (c['id'] as String?) ?? 'misc';
        final rawTitle = (c['title'] as String?) ?? id;
        final items = ((c['items'] as List?) ?? [])
            .map((e) => 'assets/stickers/$e')
            .toList();
        return StickerCategory(
          id: id,
          title: _cleanTitle(id, rawTitle),
          group: _groupForCategory(id),
          items: items,
        );
      }).toList();
    } catch (_) {
      return const [];
    }
  }
}
