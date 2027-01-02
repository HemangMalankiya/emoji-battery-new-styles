# Google Play Store Release Checklist — Emoji Battery New Styles

## 1. Google AdMob — TEST IDs Active for Closed Testing
- `android/app/src/main/AndroidManifest.xml` → Official Google Test App ID (`ca-app-pub-3940256099942544~3347511713`).
- `lib/core/services/ads_service.dart` → Official Google Test Banner, Interstitial, and Rewarded Ad Unit IDs.
- Swap back to your production AdMob IDs (`pub-2840730950289723`) before launching to Production.
- `app-ads.txt`: Not needed separately when using the same AdMob account (`pub-2840730950289723`) and same Play Store developer website domain.
- Register your phone as a **Test Device** inside AdMob → Settings → Test devices before tapping ads during testing.

## 2. Release Keystore Signing — READY (Add 4 GitHub Secrets)
`android/app/build.gradle.kts` and `.github/workflows/android-build.yml` are already wired for `key.properties` & GitHub Secrets!
1. Generate your upload keystore locally (keep `.jks` and passwords backed up safely — NEVER commit them to Git):
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Convert `upload-keystore.jks` to base64:
   - **macOS/Linux:** `base64 -w 0 upload-keystore.jks` (macOS: `base64 -i upload-keystore.jks | tr -d '\n'`)
   - **Windows PowerShell:** `[Convert]::ToBase64String([IO.File]::ReadAllBytes("upload-keystore.jks"))`
3. In GitHub → **Repo → Settings → Secrets and variables → Actions → New repository secret**, add:
   - `KEYSTORE_BASE64` — base64 output
   - `KEYSTORE_PASSWORD` — keystore password
   - `KEY_ALIAS` — `upload`
   - `KEY_PASSWORD` — key password
4. Run **Actions → Android Build (APK & AAB) → Run workflow** (or push to `main`). Check the job log for `Build signing mode: RELEASE` and download the Play-Store-ready `emoji-battery-new-styles-aab` artifact!

## 3. Google Play Billing (Optional — Can Enable After Launch)
When you are ready to accept payments, configure your Merchant Account and create matching IDs in **Play Console → Monetize → Products**:
- `voltmood_pro_weekly` (Subscription — Weekly)
- `voltmood_pro_yearly` (Subscription — Yearly)
- `voltmood_pro_lifetime` (One-time in-app product)

## 4. Accessibility Service Declaration (Required by Google Play)
Because `BatteryOverlayService` uses `AccessibilityService`, Play Console requires:
- Confirming the prominent in-app disclosure (`SetupScreen._promptAccessibilityDisclosure`).
- Recording a short unlisted YouTube video showing: App open → Disclosure dialog → Agree → Android Accessibility Settings → Enable `Emoji Battery New Styles` → Custom status bar appears.
- Declaring `canRetrieveWindowContent="false"` (no screen data read or collected).

## 5. Store Listing Assets
- **App icon (512×512 PNG):** `assets/images/playstore_icon_512.png`
- **Feature Graphic (1024×500 PNG):** `assets/images/playstore_feature_graphic_1024x500.png`
- **Privacy Policy URL:** Publish `PRIVACY_POLICY.md` on Google Sites (`https://sites.google.com/view/...`) with your real email.
- **Data Safety Form:** Declare AdMob SDK (Advertising ID, App interactions, Diagnostics for Advertising/Analytics); app itself collects zero personal data.
- **Ads Declaration:** Yes, contains ads.
- **Target Audience:** 13+ (recommended for AdMob compliance).
- **Open Source License:** `assets/stickers/LICENSE.txt` (MIT License for Microsoft Fluent Emoji) is bundled and accessible in Settings → Open Source Licenses.
- **Closed Testing (if personal account created after Nov 2023):** 12 testers opted in continuously for 14 days before Production access.
