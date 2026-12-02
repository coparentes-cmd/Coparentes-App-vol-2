# Release — Stage 9 (mobile RC)

Wersja: **`1.1.0+1`** · źródło: `rebrand/integration` (po merge Stage 9) · **nie** `main`.

Web (Netlify / `coparentes.app`) buduje się z **`main`** — ten plan go nie rusza (C1).

---

## 1) TestFlight — jak wgrać (Kinga / human; Cursor NIE uploaduje)

**Katalog pracy (ważne):** `~/development/Coparentes-App-vol-2-main`  
(nie `~/Desktop/...` — iCloud psuje codesign).

1. `cd ~/development/Coparentes-App-vol-2-main`
2. `git fetch && git checkout rebrand/integration && git pull`
3. Sprawdź wersję: `grep '^version:' pubspec.yaml` → `1.1.0+1`
4. `flutter clean && flutter pub get`
5. Otwórz `ios/Runner.xcworkspace` w Xcode **albo**:
   ```bash
   flutter build ipa --release
   ```
6. Xcode → **Product → Archive** (Any iOS Device / Arm64).
7. Organizer → **Distribute App** → App Store Connect → Upload.
8. [App Store Connect](https://appstoreconnect.apple.com) → TestFlight → poczekaj na processing → dodaj do grupy testerów.
9. **What's New** (PL): treść z `docs/rebrand/release-notes-pl.md`.

Signing / team: jak dotychczasowe TestFlight Coparentes (Kinga ma dostęp Apple Developer).

---

## 2) Flaga settle (`settle_batch`) na TestFlight

Tylko rodzina **`test-rebrand-*`** (workspace ID z `release-backend.md`).

```bash
TOKEN=$(security find-generic-password -a "$USER" -s "coparentes-admin-flag-token" -w) && \
curl -sS -X PUT "https://coparentes-backend-production.up.railway.app/api/admin/flags/settle_batch" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"state":"workspace_ids","workspaceIds":["WSTAW_WORKSPACE_ID"]}'
```

Kill switch OFF: ten sam endpoint z `"state":"off"` (wzór w `release-backend.md`).

---

## 3) Checklist TestFlight (Kinga)

Konto: **tylko** `test-rebrand-*`. Flaga settle ON dla tego workspace.

### Smoke (sekcja E planu)
- [ ] Login (test) + demo
- [ ] Rejestracja / invite parent B / child (jeśli w zasięgu testu)
- [ ] Start: wiersze, nawigacja, liczby sensowne
- [ ] Czat: lista, wątek, wyślij (wygląd może być jeszcze „stary” — C13)
- [ ] Kalendarz: miesiąc / dzień / event / plan
- [ ] Finanse: dodaj, accept/dispute; **settle + undo w < 1 h**
- [ ] Dokumenty / Eksport / Raporty (Ustawienia → Raporty)
- [ ] Panel dziecka
- [ ] Ustawienia: zgody, wyloguj; (recovery orphaned — nie blokuje)
- [ ] English overlay: brak dziur w copy
- [ ] Offline banner + pull-to-refresh
- [ ] Text scale 2.0: brak krytycznego overflow na głównych tabach
- [ ] VoiceOver: sensowne etykiety na Start / Finanse CTA / nav

### Settle E2E
- [ ] Batch settle na test family
- [ ] Undo w ciągu 1 godziny
- [ ] Po teście: flaga OFF jeśli nie idziecie od razu w release

Dwa raporty **PASS** (B2 / soak) + Twoje **`RELEASE OK`** → dopiero PR integration → `mobile/main`.

---

## 4) Po RELEASE OK — PR release (Cursor przygotuje; **nie** merguje sam)

1. PR: `rebrand/integration` → **`mobile/main`** (NIGDY `main`).
2. CI zielone + ewentualny AI REVIEW / developer wg C12.
3. Merge dopiero po Twoim **`MERGE OK`** na tym PR.

---

## 5) App Store — phased release (7 dni)

Po akceptacji review:
1. Włącz **phased release** (7 dni).
2. Pilnuj: crash reports (Xcode Organizer / App Store Connect), maile supportu, krytyczne flow (login, finanse).
3. Flaga **`settle_batch` ON for everyone** dopiero gdy release dojdzie do użytkowników i masz zielone sygnały (C14) — **nie** w dniu pierwszego TestFlight.
4. Opt-in 3 rodziny / 14 dni (plan v9) — Twoja decyzja operacyjna przed `everyone`.

---

## 6) Rollback (mobile)

Cofnięcie gita **nie** odinstalowuje update z telefonów.

1. **Pauza** phased release w App Store Connect.
2. **`settle_batch` → OFF** (kill switch).
3. Hotfix z revert / tag `pre-rebrand` (albo `pre-stage-9` jeśli problem tylko z RC) → normalny review → TestFlight → release.
4. Backend: redeploy poprzedniego Railway; **nie** drop nowej tabeli (additive only).
5. Web: bez zmian (nic nie poszło na `main`).

Tag rollback Stage 9 (przed merge PR stage-9): **`pre-stage-9`** = head `rebrand/integration` sprzed stage-9.
