# A4 — Push (stub only, bez FCM)

**Data:** 2026-12-06  
**Zakres:** dokumentacja + testy izolacji. **Bez** zmian kodu, **bez** `POST_NOTIFICATIONS`, **bez** `google-services.json` / pluginu Gradle.

---

## Stan Androida w tym spike

| Element | Stan |
|---------|------|
| `POST_NOTIFICATIONS` w `AndroidManifest.xml` | **brak** |
| `google-services.json` / plugin Google Services | **brak** w `android/` |
| FCM na emulatorze A1/A3.1 | Firebase init pada → w `push_token_source_io.dart` na Androidzie `getToken()` zwraca **`null`** (stub `sim-stub-*` jest tylko dla **iOS Simulator**) |
| Rejestracja tokena na prod | **nie** — build z `COPARENTES_API_BASE_URL=https://spike-offline.invalid/api`; nawet przy tokenie request nie dochodzi do Railway |

Uwaga vs `PLAN-v3.md` / `docs/f2b-push-keys.md`: starsze teksty mówią o `sim-stub-android`. Po F2b (fizyczny iOS bez fake tokena) ścieżka Android bez FCM = **`null`**, nie rejestracja stubu. Zachowanie zgodne z kodem w `lib/services/push/push_token_source_io.dart`.

---

## Testy (wymagane A4)

```text
flutter test test/web_push_isolation_test.dart test/push_registration_service_test.dart
```

**Wynik:** `All tests passed!` (5 testów) — 2026-12-06.

---

## Poza scope (osobne GO)

- `GO A4-manifest` — dodać `POST_NOTIFICATIONS`
- Pełny FCM — `google-services.json` + plugin Gradle + ewentualnie zmiany `lib/` (nie w tym spike)

---

## Wynik A4

**PASS** — stub/FCM brak udokumentowany; testy izolacji zielone; zero zmian kodu w tej fazie.
