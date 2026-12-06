# Coparentes — Android beta (Play Internal testing) — PLAN v0

**Status:** NOWY CEL — **nie rozpoczęty** (czeka na `GO internal-testing` / równoważne).  
**Po:** zamknięciu spike toolchainu (`SPIKE-DONE.md`).  
**Analogia:** TestFlight po stronie Apple ≈ Internal testing po stronie Google Play.

---

## Cel

Dać małej grupie testerów (Ty + ewentualnie zaufane osoby) instalowalną betę Androida **bez** publicznej listy w sklepie — jak Internal testing w Play Console.

## Poza zakresem na start (STOP bez osobnego GO)

- Production track / Open testing dla wszystkich  
- Live Stripe Checkout / płatności  
- Merge do `main` / Netlify  
- Wymuszanie FCM „na serio” zanim będzie osobne GO push  
- Wysyłka debug APK mailem / Discordem zamiast Play (omija signing i ścieżkę sklepu)

---

## Co musi być gotowe zanim budujemy betę

Checklist dla Kingi / Cursor po GO (kolejność robocza):

1. **Konto Google Play Console** + aplikacja Coparentes (package: `app.getcoparentes.coparentes`) — czy już istnieje, czy tworzymy.
2. **Signing:** upload key / Play App Signing (keystore **nie** w czacie, nie w repo).
3. **Build:** `app-release.aab` (nie debug APK z `.invalid`) — świadomy wybór API:
   - **A)** prod API + tylko konta `test-rebrand-*` (uwaga: trial/paywall możliwy), **albo**
   - **B)** osobny staging backend (jeśli kiedyś powstanie).
4. **Store listing minimum** wymagane przez Internal testing (ikona, short description, …) — dziś spike miał domyślną ikonę Flutter.
5. **Lista testerów** (e-maile Google) w Internal testing track.
6. **Privacy / Data safety** w Play — wypełnić zgodnie z realnym zakresem apki.
7. **Decyzja:** czy Internal testing idzie z brancha `mobile/android-spike` / `rebrand/integration` / osobnego `mobile/…` release.

---

## Proponowane fazy (po GO)

| ID | Co | Uwagi |
|----|----|--------|
| IT0 | Inwentaryzacja Play + signing + package name | Read-only / pytania do Kingi |
| IT1 | Release signing + AAB pipeline (lokalnie) | Bez uploadu, dopóki Kinga nie powie „upload” |
| IT2 | Ikona / branding Android (jeśli wymagane do tracku) | Osobna lista plików |
| IT3 | Wybór API + konta testowe + paywall/trial policy | Dual-repo check billing |
| IT4 | Upload AAB → Internal testing → smoke u Kingi | Cursor **nie** uploaduje bez prośby |
| IT5 | (opcjonalnie) FCM + `POST_NOTIFICATIONS` | Osobne GO |

---

## Bezpieczeństwo (jak w spike)

- Zero sekretów w czacie / repo (keystore, JSON Firebase, hasła).  
- Zero prawdziwych rodzin — tylko `test-rebrand-*` na prod API.  
- Web / iOS TF nietknięte strukturalnie bez świadomego PR.  
- Commit / push / upload Play — tylko na wyraźne polecenie Kingi.

---

## Streszczenie po ludzku

Spike sprawdził: Android się buduje. Teraz osobny projekt: wgrać betę do wewnętrznego testu w Google Play (jak TestFlight), z prawdziwym podpisem i świadomym API — dopiero gdy powiesz GO.
