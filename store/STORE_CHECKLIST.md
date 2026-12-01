# STORE CHECKLIST — manual steps (in order)

> Builds on Windows: the project path has Arabic letters, so Gradle must run from a virtual drive:
> `subst W: "D:\تطبيق ر جال الفجر\rijal_alfajr"` then `cd W:\` and run flutter commands there.

## 0. Before any release
1. Have a qualified person review all religious content (`lib/data/adhkar_repository.dart`, daily messages, alarm dua).
2. Android AdMob ids are real (in `lib/core/ad_config.dart` + Android App ID in the manifest). They are used ONLY in builds made with `--dart-define=REAL_ADS=true` (the release AAB). The test APK always shows Google test ads — never tap real ads on your own phone.
   Release command (from `W:\`): `flutter build appbundle --release --dart-define=REAL_ADS=true`
3. Replace `osamaeldeep113@gmail.com` in `store/privacy_policy.html` and `lib/core/constants.dart`; host the privacy page (GitHub Pages / Google Sites) and keep the URL.
4. Test on a real phone: "Alarms → Test alarm in 10 seconds" with the screen locked, then a real Fajr alarm.
5. Screenshots are ready in `store/graphics/screenshots/ar` and `/en` (6 each, 1080×1920). To redo them: build with `--dart-define=DEMO_DATA=true`, capture 1080×2400 shots named `ar_home.png`… into a folder, run `python -I tool/store_frames.py <folder>`.

## 0.05 Quran recitation (online)
- Double-tap an ayah streams that ayah from everyayah.com (Husary, Minshawi, Alafasy, Abdul Basit). Before release, confirm the usage terms for streaming these recitations in an ad-supported app (contact the site / rights holders) and keep the "Recitations stream from everyayah.com" credit visible in Settings. If in doubt, remove reciters you cannot confirm from `Reciter.all` in `lib/core/constants.dart`.

## 0.1 AdMob (manual)
a. Upload `store/app-ads.txt` to the ROOT of the developer website you put in the store listing (e.g. `https://your-site.com/app-ads.txt`).
b. AdMob → Blocking controls → Sensitive categories: block Dating, Gambling, Alcohol, Politics, Beauty/Weight-loss, and "Religion & Spirituality" / other-faith categories where available. Also General categories: block anything not family-safe. (The app already requests max content rating **G**.)
c. After the app is published, AdMob → Apps → link the app to its Google Play listing.
d. Later: create the iOS app + iOS ad units (banner, rewarded, interstitial) in AdMob and send me the ids — I'll put them in `ad_config.dart` (marked `REPLACE_ME_IOS`) and the iOS App ID in `Info.plist`.

## 1. Google Play (Android)
1. Release bundle: `build/app/outputs/bundle/release/app-release.aab` (signed with the upload key `android/keystore/upload-keystore.jks`, passwords in `android/key.properties`). **Back up BOTH files in two safe places (not in git).** Rebuild: from `W:\` run `flutter build appbundle --release --dart-define=REAL_ADS=true` (bump `version:` in pubspec.yaml for every upload). Keep Play App Signing ON when you create the app.
2. Play Console → Create app (name, default language Arabic, App, Free).
3. Store listing: texts from `store/listing_ar.md` + `listing_en.md`; icon `store/graphics/icon_512.png`; feature graphic `store/graphics/feature_graphic_1024x500.png`; screenshots.
4. App content:
   - Privacy policy URL.
   - Ads: **Yes, contains ads**.
   - App access: all functionality available without login.
   - Content rating questionnaire (IARC): reference app, no violence, no user-generated content, no gambling → expect "Everyone/3+".
   - Target audience: 18+ (or 13+ without "appeals to children"); not designed for children.
   - Data safety: copy answers from `store/data_safety.md`.
   - Advertising ID declaration: Yes — Advertising & Analytics.
   - **Exact alarm declaration** (SCHEDULE_EXACT_ALARM): "Alarm clock — prayer-time alarms set by the user".
   - **Full-screen intent declaration** (USE_FULL_SCREEN_INTENT): "Alarm clock app — shows the ringing alarm".
   - **Foreground service** (media playback): "Plays the alarm sound the user scheduled"; attach a short screen recording of the alarm ringing.
   - Government app: No. News app: No. Health: No.
5. Testing → Internal testing: upload `app-release.aab`, add testers, roll out. Then Closed testing (personal developer accounts need 12+ testers for 14 days before Production).
6. Production release with release notes from the listing files.

## 2. Apple App Store (iOS) — Mac / Codemagic
1. developer.apple.com → Identifiers → App ID `com.obsidianwolves.rijalalfajr`; enable **Push Notifications? No** (local only) and **Time Sensitive Notifications: Yes**. Do NOT request Critical Alerts.
2. App Store Connect → New App (Arabic primary, bundle id above, SKU e.g. RIJALFAJR1).
3. Build:
   - On the Mac: `flutter pub get && cd ios && pod install && cd .. && flutter build ipa` then upload with Transporter; **or**
   - Codemagic: connect repo, add App Store Connect API key "ASC_KEY", set `APP_STORE_APPLE_ID` in `codemagic.yaml`, run workflow `ios-testflight`.
4. Open `ios/Runner.xcworkspace` once in Xcode → Signing & Capabilities: team = your organization; confirm Background Modes (Audio, Background fetch) and Time Sensitive Notifications are present.
5. App Privacy: answers from `store/data_safety.md` (Apple section). Tracking = Yes (Advertising ID, only with ATT permission).
6. Age rating questionnaire → 4+.
7. Screenshots: 6.9" (1320×2868 or 1290×2796) required; 6.5" (1284×2778 / 1242×2688) optional; iPad 13" (2064×2752) only if iPad is supported (currently portrait iPhone layout; you may untick iPad in Xcode "Supported Destinations").
8. Review notes (from `listing_en.md`): explain the alarm uses background audio to ring and a chain of 5 Time-Sensitive notifications; no login.
9. TestFlight → internal testers → test alarms on a real iPhone (ringer on, app not force-closed) → Submit for review.

## 3. After launch
- Update campaign dates in `lib/core/constants.dart` each season.
- To add an adhan sound later: put the file in `assets/audio/` and `ios/Runner/Sounds/` (≤30 s for iOS) and add one line to `AlarmSound.all`.
