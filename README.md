# رجال الفجر · Rijal Al-Fajr

Fajr & daily prayer companion (Flutter, Android + iOS). Offline prayer times, smart alarms, mosque check-in & streaks, full Quran (Tanzil), adhkar, Qibla.

- Build on Windows (Arabic path): `subst W: "<project path>"`, `cd W:\`, then `flutter build apk --release`.
- Regenerate assets: `python -I tool/generate_assets.py` · strings: `python -I tool/gen_arb.py && flutter gen-l10n` · iOS config: `python -I tool/configure_ios.py`.
- Decisions: `DECISIONS.md` · Store steps: `store/STORE_CHECKLIST.md` · Ads ids: `lib/core/ad_config.dart` (+ manifest / Info.plist).
