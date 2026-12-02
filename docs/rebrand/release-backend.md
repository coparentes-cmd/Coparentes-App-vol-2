# Backend / Railway — instrukcja dla Kingi (bez programowania)

Ten dokument jest na **Stage 5e** i rollback. Nie wklejaj tu haseł, tokenów ani `.env`.

## Ważne: auto-deploy

**Merge / push do `main` w repozytorium backendu = deploy na Railway.**

Skrypty w backendzie (`scripts/push-to-github.sh`, `scripts/push-both-repos.sh`) piszą wprost, że Railway powinien się przebudować sam. W Stage 0a traktujemy to jako fakt roboczy: **scalenie PR-a backendu na `main` wdraża zmianę na produkcję**. Potwierdź w panelu Railway (Settings → service → Connected GitHub / Trigger), że watch branch to `main`.

Dlatego przed merge 5e: backup DB + próba rollbacku (sekcja e poniżej).

## Staging

Status (Kinga, 29 Nov 2026): **NIE WIEM / traktujemy jako BRAK osobnego stagingu.**

**To nie jest to samo co TestFlight.**
- **TestFlight** = beta **aplikacji iPhone** (Apple). Działa u Kingi — OK.
- **Staging backend** = osobny **serwer API** (nie produkcyjny Railway), na którym można bezpiecznie testować zmiany bazy/flag bez ryzyka dla prawdziwych rodzin.

Skoro nie ma potwierdzonego drugiego backendu, live testy idą na **produkcyjny** Railway, **tylko** z rodziną `test-rebrand-*` (poniżej).

## Rodzina testowa `test-rebrand-*`

Kinga zakłada ręcznie w aplikacji **przed etapem 0c**: parent A, parent B, dwoje dzieci. Konta nazwane `test-rebrand-*`.

| Rola | Login / email (bez hasła) | User ID (opcjonalnie) |
|---|---|---|
| Parent A | `________________` | `________________` |
| Parent B | `________________` | `________________` |
| Child 1 | `________________` | `________________` |
| Child 2 | `________________` | `________________` |

**Workspace ID** (jedyny używany do flag i live testów): `________________`

- Wyklucz tę rodzinę z analytics (późniejszy etap / checklista release).
- Po release: usuń rodzinę (osobna decyzja Kingi; nie robi Cursor na produkcji bez zgody).

---

## (a) Backup / snapshot bazy (Railway)

1. Otwórz [https://railway.app](https://railway.app) i zaloguj się.
2. Wybierz projekt **Coparentes** → serwis **PostgreSQL** (baza, nie API).
3. Zakładka **Data** / **Backups** (nazwa może brzmieć „Backups” albo „Snapshots”).
4. Kliknij **Create backup** / **Snapshot** i poczekaj na status **Completed**.
5. Zanotuj datę i godzinę backupu w notatniku: `________________`

`[SCREENSHOT: Railway → Postgres → Backups → Create backup]`

---

## (b) Deploy (gdy trzeba ręcznie)

Zwykle deploy idzie **sam** po merge do `main` (patrz wyżej). Ręcznie:

1. Projekt → serwis **API / backend** (Node).
2. Zakładka **Deployments**.
3. Jeśli ostatni deploy failed: **Redeploy** na zielonym commicie.
4. Albo: GitHub → merge PR do `main` → wróć tu i sprawdź, czy nowy deployment się pojawił.

`[SCREENSHOT: Railway → Deployments — lista z zielonym deployem]`

---

## (c) Redeploy poprzedniego release (rollback aplikacji)

1. Serwis API → **Deployments**.
2. Znajdź **poprzedni zielony** deploy (przed złą zmianą).
3. Menu ⋮ przy tym deployu → **Redeploy**.
4. Potwierdź. Poczekaj na **Success**.
5. Sprawdź w przeglądarce: `https://coparentes-backend-production.up.railway.app/health` (albo Wasz `/health`).

Uwaga: rollback **aplikacji** ≠ rollback **bazy**. Jeśli migracja zdążyła zmienić schemat, potrzebny jest osobny plan (snapshot + kontakt / Stage 5e rehearsal).

`[SCREENSHOT: Railway → Deployments → Redeploy poprzedniego]`

---

## (d) Flaga settle_batch ON / OFF (dopiero po Stage 5e)

Flagi **nie** edytujemy w bazie (ani Railway UI SQL, ani Prisma Studio). Tylko komenda Terminal z tokenem z Keychain.

### Jednorazowo (Kinga): token w Keychain

1. Wygeneruj długi losowy token (≥ 32 bajty) poza Cursor (np. w Terminalu lokalnie) i **nie wklejaj go do chatu**.
2. Zapisz w Railway → Variables jako `ADMIN_FLAG_TOKEN` (nazwa do potwierdzenia w 5e).
3. Zapisz **tę samą** wartość w macOS Keychain, np. konto `coparentes-admin-flag-token`.

### Włączenie / wyłączenie (jedna linia)

Po Stage 5e endpoint będzie: `PUT /admin/flags/:name`.  
Przykład (token czytany z Keychain — **nie** hardcoduj w pliku):

```bash
# Włączenie flagi tylko dla rodziny testowej (workspace ID z tabeli wyżej)
TOKEN=$(security find-generic-password -a "$USER" -s "coparentes-admin-flag-token" -w) && \
curl -sS -X PUT "https://coparentes-backend-production.up.railway.app/api/admin/flags/settle_batch" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"state":"workspace_ids","workspaceIds":["WSTAW_WORKSPACE_ID"]}'
```

```bash
# Wyłączenie dla wszystkich (kill switch)
TOKEN=$(security find-generic-password -a "$USER" -s "coparentes-admin-flag-token" -w) && \
curl -sS -X PUT "https://coparentes-backend-production.up.railway.app/api/admin/flags/settle_batch" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{"state":"off"}'
```

Nazwa flagi (Stage 5e, Kinga): **`settle_batch`** (underscore). Kształt JSON: `state` = `off` | `workspace_ids` | `everyone`; przy `workspace_ids` pole `workspaceIds` (tablica).

`[SCREENSHOT: Terminal — wynik curl z "ok" / state]`

---

## (e) Próba rollbacku (zrób RAZ przed merge backendu 5e)

Cel: upewnić się, że umiesz cofnąć deploy, zanim włączysz settle na produkcji.

1. Zrób backup bazy (sekcja a).
2. Zanotuj hash aktualnego zielonego deployu: `________________`
3. Wykonaj **Redeploy** poprzedniego (sekcja c) — nawet jeśli to ten sam kod (próba kliknięcia).
4. Sprawdź `/health` i szybkie logowanie web (produkcja web na `main` musi działać).
5. Wróć Redeploy na deploy z kroku 2 (przywróć „aktualny”).
6. Odznacz checklistę: „Rollback rehearsal zrobiony: TAK / data: ________”

Bez tej próby **nie merguj** backendowego PR Stage 5e.

---

## Apple / signing (notatka z 0a)

- `DEVELOPMENT_TEAM` **nie jest** ustawione w `ios/Runner.xcodeproj/project.pbxproj` — tylko zanotowane; **nie zmieniamy** w 0a.
- Dostęp Apple Developer / App Store Connect: **TAK** (Kinga, 29 Nov 2026).
