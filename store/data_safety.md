# Data safety (Google Play) & App Privacy (Apple)

The app itself has no backend and collects nothing. The only data leaving the device is collected by the **Google Mobile Ads SDK (AdMob, publisher pub-7122533733437182)** for banner, rewarded (opt-in, 24 h ad-free) and rare interstitial ads, with max content rating G, UMP consent (EEA/UK) and iOS ATT. Answers below are consistent with Google's AdMob guidance — re-check https://developers.google.com/admob/android/privacy/play-data-disclosure before submitting.

## Google Play — Data safety form
- Does your app collect or share any of the required user data types? **Yes** (via AdMob SDK).
- Is all user data encrypted in transit? **Yes** (AdMob uses HTTPS).
- Do you provide a way for users to request deletion? **Yes** — all app data is local; "Settings → Erase all data" or uninstall. Ad data: Google's controls.

| Data type | Collected | Shared | Purpose | Optional? |
|---|---|---|---|---|
| Device or other IDs (Advertising ID) | Yes (AdMob) | Yes (Google) | Advertising or marketing, Analytics, Fraud prevention | Not optional (user can reset/delete ad ID) |
| App interactions / diagnostics (ad SDK) | Yes (AdMob) | Yes (Google) | Advertising, Analytics, Fraud prevention | Not optional |
| Approximate location (IP-derived by AdMob) | Yes (AdMob) | Yes (Google) | Advertising, Fraud prevention | Not optional |
| Precise location (GPS) | **No** — processed on-device only, never transmitted | No | — | — |
| Personal info (name, email…) | No | No | — | — |

Other Play Console declarations:
- **Ads:** Contains ads = Yes.
- **Advertising ID:** Yes, used for advertising & analytics (AD_ID permission declared).
- **Target audience:** 18+ / general audience (not designed for children).
- **Exact alarm (SCHEDULE_EXACT_ALARM):** core functionality is an alarm clock for prayer times.
- **Full-screen intent (USE_FULL_SCREEN_INTENT):** alarm clock app showing the ringing alarm.
- **Foreground service (mediaPlayback):** plays the alarm sound while ringing (alarm plugin).

## Apple — App Privacy ("nutrition label")
Data **used to track you**: Device ID (Advertising Identifier) — only if the user allows ATT.
Data **linked to you**: none.
Data **not linked to you** (collected by Google AdMob):
- Identifiers → Device ID — Third-party advertising, Analytics
- Usage Data → Advertising Data, Product Interaction — Third-party advertising, Analytics
- Diagnostics → Crash/Performance data — Analytics (if reported by the SDK)
- Location → Coarse location (IP-derived) — Third-party advertising
Precise location: **not collected** (used on-device only).

Privacy policy URL: host `store/privacy_policy.html` (e.g., GitHub Pages / Google Sites) and paste the link in both stores.
