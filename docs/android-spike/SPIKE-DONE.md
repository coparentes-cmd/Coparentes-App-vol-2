# Android toolchain spike — ZAMKNIĘTY

**Data zamknięcia:** 2026-12-06  
**Branch:** `mobile/android-spike` → `origin/mobile/android-spike`  
**Tip przy zamknięciu:** `b5ee7df` (Disable Android overscroll stretch and edge glow)

---

## Werdykt

**PASS** — Android buduje się, startuje w demo/offline, smoke nawigacji OK, lokalny debug APK OK.  
To był **spike toolchainu**, nie beta dystrybucyjna.

| Faza | Wynik |
|------|--------|
| A0 baseline | PASS |
| A1 boot (compileSdk 36 / finalizeDsl) | PASS |
| A3.1 smoke demo (`.invalid`) | PASS |
| A3.2 prod API | **NOT RUN** (domyślnie wyłączone) |
| A4 push stub + testy izolacji | PASS |
| A5 lokalny debug APK (nie dystrybuować) | PASS |

## Wyjątki od pierwotnego „tylko android/** + docs”

Na prośbę Kingi w trakcie spike (UX):

- `lib/widgets/google_style_month_calendar.dart` — `shouldFillViewport` (żółty overflow)
- `lib/theme/app_scroll_behavior.dart` + `lib/main.dart` — bez stretch / glow overscroll na Androidzie

## Świadomie poza spike

- Google Play / Internal testing / App Distribution  
- FCM / `POST_NOTIFICATIONS` / `google-services.json`  
- A3.2 login na prod API  
- Merge do `main` / Netlify / iOS  

## Następny cel

→ **`docs/android-spike/PLAN-internal-testing.md`** — beta jak TestFlight przez Play Internal testing.  
**Start dopiero po osobnym GO Kingi** (nie kontynuacja automatyczna tego spike).
