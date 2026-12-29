# Emoji Battery New Styles

A fresh, redesigned Flutter app inspired by emoji battery status bar customization concepts, featuring **original Emoji Battery New Styles branding, warm coral/teal Material 3 Light & Dark themes, bespoke clay-3D artwork, real Android `AccessibilityService` overlay, 20 languages (including Gujarati & RTL Arabic), respectful AdMob monetization, and low-price Emoji Battery Pro plans**.

## Features
- **First-Time Onboarding Flow:** Splash screen → 3 swipeable Intro slides (first run only) → 20-language Language Picker (first run only, also in Settings) → Main App.
- **Live Status Bar Studio (5 tabs):**
  - **Battery:** 160 stickers across 14 categories (`assets/stickers/`), size, percentage toggle/size/color.
  - **Emoji:** Status emoji, mood follows real battery level, gentle bounce, **11 animated live emoji packs**, and **up to 8 draggable placed stickers**.
  - **Theme:** 14 scenic gradient themes with motifs, 12 solid swatches, opacity slider, and custom gallery photo background.
  - **Icons:** Individual toggles & color/size controls for Mobile Signal (5G/4G/3G/2G), Wi-Fi, Bluetooth, Ringer/Vibrate, Alarm, Hotspot, and notification count badge.
  - **Layout:** Bar height, left/right margins, clock toggle/24h/size/color, date toggle & 4 date formats.
- **Battery Gallery:** Search, category filters, favourites, live preview bottom sheet, Pro locks with **Watch Ad (24h Unlock)** or **Emoji Battery Pro**.
- **Saved Looks:** Save, preview, apply, and delete custom status bar configurations (5 free, unlimited Pro).
- **Real Android Native Integration (`kotlin/com/voltmood/emojibattery/`):**
  - `BatteryOverlayService.kt` (`AccessibilityService`, `canRetrieveWindowContent="false"`)
  - `NotifListenerService.kt` (counts active notifications only — never reads text)
  - `SysProbe.kt` (live battery, charging, Wi-Fi, cellular signal, Bluetooth, ringer, DND, alarm, hotspot)
  - `MainActivity.kt` (`MethodChannel` + `EventChannel` bridge)
- **Monetization:**
  - Google Mobile Ads (`google_mobile_ads`) with **official test IDs**, non-intrusive bottom banner, rate-limited interstitial (max 1 per 3 min & 3 actions), and rewarded 24h unlock.
  - Google Play Billing (`in_app_purchase`) low-price plans: Weekly (`voltmood_pro_weekly`), Yearly (`voltmood_pro_yearly`), and Lifetime (`voltmood_pro_lifetime`) + Restore Purchases.
- **Play Store Ready:** Prominent Accessibility disclosure dialog, OEM battery optimization guide (Xiaomi/Redmi/Oppo/Vivo/Samsung), Privacy Policy (`PRIVACY_POLICY.md`), Design System (`DESIGN.md`), and Release Checklist (`PLAY_STORE_CHECKLIST.md`).

## Getting Started
```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## License & Attribution
Sticker character assets inside `assets/stickers/` are derived from **Microsoft Fluent Emoji** under the **MIT License** (see `assets/stickers/LICENSE.txt`, also viewable in-app under *Settings → Open Source Licenses*).
