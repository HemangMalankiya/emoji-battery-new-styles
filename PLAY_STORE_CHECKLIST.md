# Google Play Store Release Checklist — Emoji Battery New Styles

Complete these exact items before uploading your `.aab` to Google Play Console:

## 1. Replace AdMob TEST IDs with Live Production IDs
- `android/app/src/main/AndroidManifest.xml` → Replace `ca-app-pub-3940256099942544~3347511713` with your real AdMob **App ID**.
- `lib/core/services/ads_service.dart` → Replace:
  - `bannerAdUnitId`
  - `interstitialAdUnitId`
  - `rewardedAdUnitId`
- Add Google **UMP SDK** consent form initialization in EU/UK regions if targeting EEA users.

## 2. Configure Google Play Billing Products
In **Play Console → Monetize → Products**, create matching IDs:
- `voltmood_pro_weekly` (Subscription — Weekly, e.g., ₹29 / $0.49)
- `voltmood_pro_yearly` (Subscription — Yearly, e.g., ₹299 / $4.99)
- `voltmood_pro_lifetime` (One-time in-app product, e.g., ₹499 / $9.99)

## 3. Configure Release Signing Key
Generate your upload keystore locally (never commit `.jks` or `key.properties` to Git!):
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```
Wire `key.properties` inside `android/app/build.gradle.kts` `signingConfigs.release`.

## 4. Build Signed App Bundle (`.aab`)
```bash
flutter build appbundle --release
```
Output: `build/app/outputs/bundle/release/app-release.aab`

## 5. Accessibility Service Declaration (Required by Google Play)
Because `BatteryOverlayService` uses `AccessibilityService`, Play Console requires:
- Confirming the prominent in-app disclosure (`SetupScreen._promptAccessibilityDisclosure`).
- Recording a short YouTube video (unlisted) showing the disclosure dialog → user tapping Agree → enabling Emoji Battery New Styles Status Bar in Android Accessibility Settings → custom status bar appearing.
- Declaring that `canRetrieveWindowContent="false"` and no screen data is read or collected.

## 6. Store Listing Assets
- **App icon (512×512 PNG):** ready at `assets/images/playstore_icon_512.png`.
- **Feature Graphic (1024×500):** compose from `assets/images/pro_banner.jpg` / `intro_1.jpg`.
- **Privacy Policy URL:** host `PRIVACY_POLICY.md` (e.g., GitHub Pages or your website) with a real support email.
- **Data Safety Form:** declare AdMob (Advertising ID / diagnostics) and confirm Emoji Battery New Styles itself collects zero personal data.
- **Open Source License:** `assets/stickers/LICENSE.txt` (MIT License for Microsoft Fluent Emoji) is already bundled and visible in Settings → Open Source Licenses.
