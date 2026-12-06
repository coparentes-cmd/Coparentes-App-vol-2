# A3.1 — Smoke demo (offline / spike-offline.invalid)

**Data:** 2026-12-06  
**Device:** `emulator-5554` (Pixel 7 / API 37)  
**Sesja:** `spike_flutter run` z A1 (nadal żywa)  
**API:** `https://spike-offline.invalid/api` — banner „Tryb offline • ostatnie dane zapisane lokalnie”

Metoda: `adb` + `uiautomator` (tap po `content-desc` nav) + screencap `/tmp/a31-*.png`.

---

## Część demo (wymagane)

| # | Check | Wynik | Notatka |
|---|--------|-------|---------|
| 1 | Start → Czat → Kalendarz → Finanse → Dokumenty | **PASS** | Każda zakładka otwarta; nav capsule widoczna; demo „RODZINA KOWALSKICH — DEMO” |
| 2 | Brak czerwonego ekranu / oczywistego crasha | **PASS** | Brak FATAL w logu run. Yellow overflow TableCalendar: naprawione (`shouldFillViewport: true` w `google_style_month_calendar.dart`) — re-check bez `overflowed by` w logu |
| 3 | App background / foreground | **PASS** | HOME → relaunch; nav + Dokumenty wróciły |
| 4 | System Back (1–2 ekrany) | **PASS** | BACK z Dokumentów → Finanse, apka zostaje na topie; Czat → BACK → nav nadal OK |

## Media / kamera (opcjonalne)

| Check | Wynik |
|-------|-------|
| Kamera / załącznik | **NOT RUN** (opcjonalne; FAIL nie blokuje) |

---

## Wynik A3.1

**PASS** — wszystkie 4 wymagane pozycje PASS.

A3.2 (prod API) = **NOT RUN** (domyślnie wyłączone; bez osobnego GO).

---

## Następne (plan)

- A4 / A5 — zrobione (`docs/android-spike/A4-push.md`, `A5-apk.md`)  
- Opcjonalnie później: `GO A3.2` / `GO A4-manifest` / FCM — osobno  
- Commit `android/build.gradle.kts` + `docs/android-spike/**` — tylko na prośbę Kingi  
