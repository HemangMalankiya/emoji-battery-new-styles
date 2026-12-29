import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/catalog_data.dart';
import '../models/status_bar_config.dart';
import 'ads_service.dart';
import 'billing_service.dart';
import 'overlay_bridge.dart';

class AppState extends ChangeNotifier {
  static const _kIntroSeen = 'vm_intro_seen';
  static const _kLangSelected = 'vm_lang_selected';
  static const _kLangCode = 'vm_lang_code';
  static const _kThemeMode = 'vm_theme_mode';
  static const _kConfig = 'vm_config';
  static const _kLooks = 'vm_saved_looks';
  static const _kFavs = 'vm_favourites';
  static const _kIsPro = 'vm_is_pro';
  static const _kUnlocks = 'vm_reward_unlocks';

  SharedPreferences? _prefs;
  bool initialized = false;

  // Onboarding flags (first time only!)
  bool introSeen = false;
  bool langSelected = false;

  // Preferences
  String languageCode = 'en';
  ThemeMode themeMode = ThemeMode.light;

  // Entitlement
  bool isPro = false;
  Map<String, int> rewardUnlocks = {}; // itemId -> expiry epoch ms

  // Content & Config
  StatusBarConfig config = StatusBarConfig.defaults;
  List<StickerCategory> stickerCategories = [];
  List<SavedLook> savedLooks = [];
  Set<String> favourites = {};

  // Live Device State
  OverlayStatus overlayStatus = const OverlayStatus();
  StreamSubscription<DeviceSnapshot>? _stateSub;

  Future<void> init({bool initServices = true}) async {
    _prefs = await SharedPreferences.getInstance();
    introSeen = _prefs?.getBool(_kIntroSeen) ?? false;
    langSelected = _prefs?.getBool(_kLangSelected) ?? false;
    languageCode = _prefs?.getString(_kLangCode) ?? 'en';
    final tm = _prefs?.getString(_kThemeMode) ?? 'light';
    themeMode = switch (tm) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    isPro = _prefs?.getBool(_kIsPro) ?? false;

    final rawCfg = _prefs?.getString(_kConfig);
    if (rawCfg != null) {
      try {
        config = StatusBarConfig.fromJson(jsonDecode(rawCfg) as Map<String, dynamic>);
      } catch (_) {}
    }

    final rawLooks = _prefs?.getString(_kLooks);
    if (rawLooks != null) {
      try {
        final list = jsonDecode(rawLooks) as List;
        savedLooks = list
            .whereType<Map>()
            .map((e) => SavedLook.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      } catch (_) {}
    }

    favourites = (_prefs?.getStringList(_kFavs) ?? []).toSet();

    final rawUnlocks = _prefs?.getString(_kUnlocks);
    if (rawUnlocks != null) {
      try {
        final map = jsonDecode(rawUnlocks) as Map;
        final now = DateTime.now().millisecondsSinceEpoch;
        map.forEach((k, v) {
          if (v is int && v > now) rewardUnlocks[k.toString()] = v;
        });
      } catch (_) {}
    }

    stickerCategories = await CatalogData.loadStickers();
    initialized = true;
    notifyListeners();

    if (initServices) {
      // Non-blocking background service initializers
      unawaited(_initServices());
    }
  }

  Future<void> _initServices() async {
    await refreshOverlayStatus();
    _stateSub ??= OverlayBridge.watchState().listen((snap) {
      overlayStatus = OverlayStatus(
        accessibilityEnabled: overlayStatus.accessibilityEnabled,
        overlayRunning: overlayStatus.overlayRunning,
        notificationEnabled: overlayStatus.notificationEnabled,
        phoneStateGranted: overlayStatus.phoneStateGranted,
        ignoringBatteryOptimizations: overlayStatus.ignoringBatteryOptimizations,
        snapshot: snap,
      );
      notifyListeners();
    });
    await AdsService.instance.initialize();
    await BillingService.instance.initialize(
      onEntitlementChanged: (unlocked) async {
        if (unlocked) {
          await setPro(true);
        }
      },
    );
  }

  Future<void> refreshOverlayStatus() async {
    overlayStatus = await OverlayBridge.getStatus();
    notifyListeners();
  }

  bool isItemUnlocked(String id) {
    if (isPro) return true;
    final exp = rewardUnlocks[id];
    if (exp == null) return false;
    return exp > DateTime.now().millisecondsSinceEpoch;
  }

  Future<void> grantRewardUnlock(String id, {Duration duration = const Duration(hours: 24)}) async {
    rewardUnlocks[id] = DateTime.now().add(duration).millisecondsSinceEpoch;
    await _prefs?.setString(_kUnlocks, jsonEncode(rewardUnlocks));
    notifyListeners();
  }

  Future<void> completeIntro() async {
    introSeen = true;
    await _prefs?.setBool(_kIntroSeen, true);
    notifyListeners();
  }

  Future<void> selectLanguage(String code, {bool markSelected = true}) async {
    languageCode = code;
    await _prefs?.setString(_kLangCode, code);
    if (markSelected) {
      langSelected = true;
      await _prefs?.setBool(_kLangSelected, true);
    }
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    final key = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      ThemeMode.light => 'light',
    };
    await _prefs?.setString(_kThemeMode, key);
    notifyListeners();
  }

  Future<void> setPro(bool value) async {
    isPro = value;
    await _prefs?.setBool(_kIsPro, value);
    notifyListeners();
  }

  Future<void> updateConfig(StatusBarConfig next, {bool syncNative = true}) async {
    config = next;
    await _prefs?.setString(_kConfig, next.encode());
    if (syncNative) {
      unawaited(OverlayBridge.saveConfig(next.encode()));
    }
    notifyListeners();
  }

  Future<void> resetConfig() async {
    final keepEnabled = config.enabled;
    await updateConfig(StatusBarConfig.defaults.copyWith(enabled: keepEnabled));
  }

  Future<void> toggleFavourite(String stickerAsset) async {
    if (favourites.contains(stickerAsset)) {
      favourites.remove(stickerAsset);
    } else {
      favourites.add(stickerAsset);
    }
    await _prefs?.setStringList(_kFavs, favourites.toList());
    notifyListeners();
  }

  Future<bool> saveCurrentLook(String name) async {
    if (!isPro && savedLooks.length >= 5) {
      return false; // Free tier limit: 5 saved looks; Pro is unlimited
    }
    final look = SavedLook(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      name: name.trim().isEmpty ? 'Look ${savedLooks.length + 1}' : name.trim(),
      createdAt: DateTime.now(),
      config: config,
    );
    savedLooks = [look, ...savedLooks];
    await _prefs?.setString(_kLooks, jsonEncode(savedLooks.map((e) => e.toJson()).toList()));
    notifyListeners();
    return true;
  }

  Future<void> deleteLook(String id) async {
    savedLooks = savedLooks.where((l) => l.id != id).toList();
    await _prefs?.setString(_kLooks, jsonEncode(savedLooks.map((e) => e.toJson()).toList()));
    notifyListeners();
  }

  List<String> get allStickers => [
        for (final c in stickerCategories) ...c.items,
      ];

  @override
  void dispose() {
    _stateSub?.cancel();
    BillingService.instance.dispose();
    super.dispose();
  }
}
