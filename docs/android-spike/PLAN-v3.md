# Coparentes — Android toolchain spike (PLAN v3.2 SAFETY)

**Status:** **ZAMKNIĘTY** 2026-12-06 — patrz `SPIKE-DONE.md`.  
**Następny cel:** Play Internal testing — `PLAN-internal-testing.md` (osobne GO).

**Ocena docelowa:** ≥ 9/10 bezpieczeństwa (web / iOS TF / dane prod / sekrety / scope)  
**Repo bazowy:** `~/development/Coparentes-App-chat-whatsapp` · **baza brancha wyłącznie:** dokładny `origin/rebrand/integration` · wersja: `1.1.0+2`  
**Branch spike:** tylko w **osobnym worktree** (patrz A0) · **PR wyłącznie do** `rebrand/integration`  
**Diff PR / branch:** może zawierać **tylko** `android/**` i `docs/android-spike/**` (sprawdzenie obowiązkowe przed PR).  
**Nazwa:** to jest **spike toolchainu**, nie „parity z TestFlight”.

---

## Cel / poza zakresem

**Cel:** sprawdzić, że obecny tip buduje się i uruchamia na Androidzie; wąski smoke **offline/demo** bez ryzyka dla weba, iOS TF i danych prod.

**Poza zakresem (STOP jeśli ktoś prosi):** Google Play, Haiku, live Stripe, IAP, merge do `main`, zmiany Netlify/`web/**`, zmiany `ios/**`, dystrybucja APK, push FCM „na serio” (domyślnie stub).

---

## Fakty z kodu (zweryfikowane)

| Fakt | Konsekwencja dla planu |
|------|-------------------------|
| Mobile bez `dart-define` → `https://getcoparentes.app/api` (prod) | **Każdy** `flutter run` / `build` w spike **musi** mieć `--dart-define=COPARENTES_API_BASE_URL=https://spike-offline.invalid/api` |
| Brak dart-define „demo-only”; demo = przycisk UI „Tryb demo” | A1/A3.1 = tylko demo UI; ekran logowania może pokazać „Backend niedostępny” — OK |
| GA4/Clarity: kod `lib/services/analytics/analytics_service.dart` — `_isWeb = kIsWeb`; `_recompute()` wymaga `_isWeb`, a `enable()` na `!_isWeb` kończy się `_enabled=false` (bridge'e są `*_web.dart`). Domyślne ID (`app_environment.dart`) są niepuste, ale na Androidzie nieużywane | Analityka na mobile **pominięta** (zweryfikowane w kodzie); puste define = tylko belt-and-suspenders |
| Jedyny host API w `lib/` (poza l10n/linkami UI) = `AppEnvironment.apiBaseUrl`; `COPARENTES_PUBLIC_URL` (fallback prod) służy tylko do linków, nie do ruchu API | `.invalid` na `COPARENTES_API_BASE_URL` odcina cały ruch API aplikacji |
| `release` w Gradle = `signingConfig debug` | **Zakaz** `flutter build apk --release` w tym spike |
| Brak `POST_NOTIFICATIONS`; brak `google-services` plugin/json | Push = stub (`sim-stub-android`); A2 bez lib/; FCM = osobne GO później |
| `enforceMobilePaywall` dla Android gdy nie-demo + prod API | Logowanie na prod **startuje trial** — dlatego A3.2 domyślnie **WYŁĄCZONE** |
| Working tree na tipie Kingi jest **brudny** (`ios/**`, `lib/**`, …) | Spike **nie** sprząta tego drzewa — tylko **nowy git worktree** z czystego tipu `rebrand/integration` |

---

## 1. Twarde ograniczenia (naruszenie = STOP)

1. Nie ruszać: `netlify.toml`, `web/**`, `scripts/netlify-build.sh`, merge/PR/`push` do `main`.
2. Nie ruszać: `ios/**` (zero wyjątków w tym spike).
3. Nie ruszać: `lib/**`, `pubspec.yaml`, `pubspec.lock` (zero wyjątków w tym spike — nawet z guardami).
4. Nie commitować sekretów; nie czytać `.env` / keystore / prawdziwego `google-services.json` do czatu.
5. Nie `git commit` / `push` / deploy bez wyraźnej prośby Kingi.
6. Nie pisać do prod DB / Railway / Stripe live.
7. Konta prawdziwych rodzin — zakaz. A3.2 (opcjonalne, osobne GO) tylko `test-rebrand-*`.
8. Po każdej komendzie budującej: `git -C <worktree> status` i `git diff --stat` → **tylko** `android/**` i/lub `docs/android-spike/**`. Zmiana `pubspec.lock` (np. po `pub get`) = STOP + `git checkout -- pubspec.lock`.
9. Zależności tylko `flutter pub get --enforce-lockfile` (bez `pub upgrade`/`pub add`). Jeśli lockfile się nie zgadza → STOP, nie naprawiać.
10. Jeśli ktoś kiedykolwiek zacommituje: `git add` wyłącznie jawne ścieżki `docs/android-spike/*` (i ew. `android/**` po GO) — nigdy `git add -A` / `.`. Branch `mobile/android-spike` **nigdy** do `main` (zgodnie z `safety.mdc`).
11. Raporty/logi w `docs/` (flutter doctor, logcat, adb) — przed zapisem usunąć tokeny, e-maile, identyfikatory kont; logcat tylko z sesji demo.
12. Nie dotykać głównego katalogu Kingi: żadnych `git checkout/stash/reset/clean` poza worktree spike (`git -C <worktree> …`); ścieżki worktree poza iCloud Desktop (`~/development/…`).

---

## 2. Role

### Cursor (po GO fazy)
- Worktree, `flutter doctor/devices/analyze/test`, `flutter build apk --debug` + `flutter run` **z obowiązkowymi dart-define**.
- Edycja **tylko** plików z listy fazy (domyślnie: `android/app/.../AndroidManifest.xml` dopiero w A4 jeśli GO; docs).
- Raporty w `docs/android-spike/` w worktree.

### Tylko Kinga
- Waiver iOS TF **albo** potwierdzenie PASS smoke iPhone.
- GO / NO-GO każdej fazy.
- Utworzenie AVD / podłączenie telefonu Android jeśli brak urządzenia.
- Opcjonalne A3.2: hasła `test-rebrand-*` (nigdy w czacie).
- Commit / push / PR / merge.
- Firebase / Play / keystore / dystrybucja APK.

---

## 3. Obowiązkowe flagi buildu (każde `run` / `build` w spike)

```bash
DEFINE_SPIKE=(
  --dart-define=COPARENTES_API_BASE_URL=https://spike-offline.invalid/api
  --dart-define=COPARENTES_GA_MEASUREMENT_ID=
  --dart-define=COPARENTES_CLARITY_PROJECT_ID=
)
```

**Obowiązkowy wrapper** — w sesji terminala spike **wyłącznie** to (zero zmian w repo; funkcja tylko w shellu). Surowe `flutter run` / `flutter build` **zabronione**.

```bash
spike_flutter() {  # użycie: spike_flutter run -d <android> | spike_flutter build apk --debug
  # Whitelist: nic spoza listy nie przechodzi (drive/install/attach/build web|ios|appbundle = STOP).
  local a
  for a in "$@"; do
    case "$a" in
      --release|--profile|--release=*|--profile=*|--dart-define|--dart-define=*|--dart-define-from-file|--dart-define-from-file=*|--use-application-binary|--use-application-binary=*|--flavor|--flavor=*)
        echo "STOP: zabronione: $a (release/profile/własny define/cudzy binarny APK)"; return 1;;
    esac
  done
  # Pusty / brak DEFINE_SPIKE → STOP zanim wystartuje Flutter (nie wolno spaść na prod fallback).
  if [[ -z "${DEFINE_SPIKE[*]:-}" ]] || [[ "${DEFINE_SPIKE[*]}" != *spike-offline.invalid* ]]; then
    echo "STOP: DEFINE_SPIKE musi zawierać literalnie spike-offline.invalid"; return 1
  fi
  case "$1" in
    run)
      flutter "$@" \
        --dart-define=COPARENTES_API_BASE_URL=https://spike-offline.invalid/api \
        --dart-define=COPARENTES_GA_MEASUREMENT_ID= \
        --dart-define=COPARENTES_CLARITY_PROJECT_ID=
      ;;
    build)
      # `flutter build apk` BEZ --debug domyślnie = RELEASE (podpis debug!) → wymagaj jawnego --debug i tylko `apk`.
      if [[ "$2" != "apk" ]] || [[ " $* " != *" --debug "* ]]; then
        echo "STOP: dozwolone wyłącznie: build apk --debug"; return 1
      fi
      flutter "$@" \
        --dart-define=COPARENTES_API_BASE_URL=https://spike-offline.invalid/api \
        --dart-define=COPARENTES_GA_MEASUREMENT_ID= \
        --dart-define=COPARENTES_CLARITY_PROJECT_ID=
      ;;
    doctor|devices|analyze) flutter "$@";;
    pub)  # tylko pub get --enforce-lockfile (zakaz 9)
      if [[ "$2" != "get" ]] || [[ " $* " != *" --enforce-lockfile "* ]]; then
        echo "STOP: dozwolone wyłącznie: pub get --enforce-lockfile"; return 1
      fi
      flutter "$@";;
    test)  # testy jednostkowe/widget; integration_test na urządzeniu = ruch sieciowy poza wrapperem
      case " $* " in *integration_test*|*" -d "*|*" --device-id"*) echo "STOP: test na urządzeniu / integration_test zabronione"; return 1;; esac
      flutter "$@";;
    *) echo "STOP: komenda '$1' poza whitelistą wrappera"; return 1;;
  esac
}
```

Przed pierwszym `run`/`build`: `type spike_flutter` + dry-check, że w komendzie jest literal `spike-offline.invalid`.  
**Zakaz:** surowy `flutter run`/`build` bez wrappera; puste `DEFINE_SPIKE`; jakikolwiek build bez literalnego `.invalid` (chyba że osobne GO A3.2).

---

## 4. Dozwolone pliki

| Faza | Wolno |
|------|--------|
| A0 | tylko `docs/android-spike/*.md` (+ utworzenie worktree poza edycją tipu Kingi) |
| A1 | **zero** zmian kodu; tylko run/build + docs |
| A3.1 | zero zmian kodu; docs smoke |
| A4 stub | zero zmian kodu **albo** (osobne GO) wyłącznie `AndroidManifest.xml` + `POST_NOTIFICATIONS` |
| A5 | zero zmian kodu; docs hash APK |
| A3.2 / FCM | **osobne GO** + osobna lista plików (nie w domyślnym spike) |

**Zawsze zabronione w tym spike:** `ios/**`, `lib/**`, `web/**`, `pubspec*`, backend, `.github/**`, `netlify.toml`.

---

## 5. Fazy

### A0 — Gate (bez zmian aplikacji)

- [ ] **Gate iOS — jedno z dwóch (wpisać):**
  - (a) Smoke iPhone TF `1.1.0 (2)` = PASS (data: ____), **albo**
  - (b) Waiver Kingi: „Zezwalam na Android spike przed domknięciem iOS TF smoke. Spike nie rusza `ios/**`. Data: ____”
- [ ] **Nie czyścić** brudnego tipu Kingi. Zamiast tego **wyłącznie**:
  ```bash
  git fetch origin
  for ref in origin/rebrand/integration origin/mobile/main origin/main; do
    git show -s --format='%H %cI %D' "$ref" || exit 1
  done
  git merge-base --is-ancestor origin/main origin/rebrand/integration \
    || { echo "STOP: najpierw SYNC main → rebrand/integration"; exit 1; }
  git merge-base --is-ancestor origin/mobile/main origin/rebrand/integration \
    || { echo "STOP: najpierw SYNC mobile/main → rebrand/integration"; exit 1; }
  # Baza SPIKE = dokładnie origin/rebrand/integration (nie lokalny tip z uncommitted / nie „3 ahead” bez osobnego GO).
  # --no-track: branch NIE dziedziczy upstreamu origin/rebrand/integration (przypadkowy `git push` nie trafi do integration).
  git worktree add --no-track -b mobile/android-spike ../Coparentes-App-android-spike origin/rebrand/integration
  ```
  W worktree: `git status` = **clean**; `git rev-parse HEAD` = `git rev-parse origin/rebrand/integration`; `git -C <worktree> rev-parse --abbrev-ref @{u}` ma **zwrócić błąd** (brak upstreamu).  
  Lokalne commity ahead tipu Kingi **nie wchodzą** do spike bez osobnego GO „włącz tip lokalny”.
- [ ] Przed ewentualnym PR: `git diff origin/rebrand/integration...HEAD --name-only` ⊆ `android/**` ∪ `docs/android-spike/**`.
- [ ] W worktree: `flutter pub get --enforce-lockfile` (patrz zakaz 9), potem `git status` = clean.
- [ ] Baseline wklejony do `docs/android-spike/A0-baseline.md`: `flutter doctor -v`, `flutter devices`, `flutter analyze`, `flutter test test/web_push_isolation_test.dart` oraz pełne `flutter test`. Pre-existing failures: lista, bez cichej naprawy.
- [ ] Jest emulator lub urządzenie Android.
- [ ] **Furtka AGP 9** (tylko po FAIL A1 + osobne GO): max **2** próby pin AGP/Kotlin/Gradle tylko w `android/settings.gradle.kts`, `gradle-wrapper.properties`, `gradle.properties`; potem `git checkout -- android/` i STOP.

**Wyjście A0:** gate iOS, clean worktree, baseline, device.  
**STOP:** brak gate, nieudany worktree, `main` lub `mobile/main` wymaga SYNC względem reguł safety.

### A1 — Boot (tylko debug + `spike_flutter`)

- [ ] Usuń stary artefakt: `rm -f build/app/outputs/flutter-apk/app-debug.apk` (żeby nie zainstalować APK z poprzedniego builda z prod URL).
- [ ] `spike_flutter build apk --debug` (sukces w **tej samej** sesji co hash/instalacja).
- [ ] `spike_flutter run -d <android>`
- [ ] UI startuje; komunikat „Backend niedostępny” na logowaniu = **oczekiwany**.
- [ ] Wejście w **Tryb demo** — ekran główny bez FATAL w logcat.
- [ ] `git status` / `diff`: zero zmian kodu (tylko docs OK).

**STOP:** crash nierozwiązywalny bez `lib/` lub `ios/`; użycie surowego `flutter` bez wrappera.

### A3.1 — Smoke demo (wymagane) — bez prod API

Checklist PASS/FAIL/NOT RUN w `docs/android-spike/A3-smoke.md`:

- [ ] Demo: Start, Czat, Kalendarz, Finanse, Dokumenty (nawigacja)
- [ ] Brak czerwonego ekranu / oczywistego crasha
- [ ] App background/foreground
- [ ] System Back zachowuje się sensownie na 1–2 ekranach

**Wyjście:** wszystkie cztery wymagane pozycje Części demo = PASS. `NOT RUN` wymaga powodu, ale blokuje zamknięcie A3.1.  
Część media/kamera: **opcjonalna**, FAIL nie blokuje.

### A3.2 — Prod API (DOMYŚLNIE WYŁĄCZONE)

Wykonać **tylko** po osobnym pisemnym GO Kingi.

- [ ] **Warunek wstępny (wszystkie wymagane, inaczej STOP / NOT RUN):**
  1. Przeczytać backend (auth/billing) i potwierdzić z Kingą, czy trial/billing jest na prod API.
  2. W raporcie **wpisany dokładny login** konta `test-rebrand-*` + workspace ID (hasła **nie** w repo/czacie).  
     Uwaga: `docs/rebrand/release-backend.md` mówi o rodzinie `test-rebrand-*`, ale **nie zawiera gotowej listy loginów** — bez uzupełnienia przez Kingę A3.2 = **STOP**.
  3. **Świeże środowisko:** nowy AVD **albo** `adb shell pm clear app.getcoparentes.coparentes` na urządzeniu **przed** instalacją — zakaz startu z zachowaną sesją (ryzyko prawdziwej rodziny w secure storage).
  4. Usunąć stary `app-debug.apk`, zbudować **od zera** z prod URL (świadomie, poza wrapperem `.invalid`, tylko w tej fazie).

- [ ] Tylko wskazane konto testowe; zero innych kont.
- [ ] Zapisać w raporcie: „Login mobilny **może** wystartować trial na prod (klient + ewentualnie backend).”
- [ ] **Nie** klikać Stripe Checkout / portal / płatności.
- [ ] Minimum: login → home lub paywall/trial UI → logout.
- [ ] Po teście: notatka o możliwym trial/billing; `pm clear` ponownie.

**Bez GO A3.2:** wpisać NOT RUN.

### A4 — Push (domyślnie stub only)

- [ ] Udokumentować: brak FCM, token byłby `sim-stub-android` przy realnym API — w A1 z `.invalid` rejestracja push i tak nie dojdzie do prod.
- [ ] `flutter test test/web_push_isolation_test.dart` + `test/push_registration_service_test.dart` (bez zmian kodu).
- [ ] **Opcjonalne GO później:** `POST_NOTIFICATIONS` w manifeście **i/lub** pełny FCM (json + plugin Gradle) — osobna lista plików, nie w tym spike.

### A5 — APK lokalny (nigdy nie dystrybuować)

- [ ] `rm -f build/app/outputs/flutter-apk/app-debug.apk`
- [ ] Tylko `spike_flutter build apk --debug` (sukces w tej samej komendzie/sesji co hash).
- [ ] Zakaz `--release` / `--profile`.
- [ ] Ikona: domyślna Flutter (`android: false`) — OK, bo **nie dystrybuujemy**.
- [ ] Weryfikacja zawartości **tego** APK przed instalacją: `unzip -p build/app/outputs/flutter-apk/app-debug.apk assets/flutter_assets/kernel_blob.bin | grep -c spike-offline.invalid` ≥ 1. Wynik 0 / brak pliku → **STOP, nie instalować**, zgłosić Kindze (nie zgadywać).
- [ ] SHA-256 + data **tego** świeżego APK w `docs/android-spike/A5-apk.md`.
- [ ] Instalacja tylko na dedykowanym AVD/urządzeniu bez prawdziwej sesji Coparentes: przed instalacją `adb shell pm clear app.getcoparentes.coparentes`; potem `adb install -r` tylko tego pliku; po teście ponownie `pm clear`.
- [ ] Zakaz: e-mail, chmura, Play, App Distribution, wysyłka testerom.

---

## 6. STOP globalne

1. Brak gate iOS (PASS/waiver).  
2. Próba edycji `lib/**` / `ios/**` / `web/**` / `pubspec*`.  
3. Build bez `DEFINE_SPIKE` (poza GO A3.2).  
4. `web_push_isolation_test` czerwony (jeśli cokolwiek w shared — w tym planie shared zakazane, więc nie powinno się zdarzyć).  
5. Prośba o Play / Haiku / live Stripe / dystrybucję APK.  
6. AGP furtka wyczerpana (2 próby).  
7. Dotknięcie prawdziwej rodziny / sekret w czacie.  
8. Diff poza `android/**` + `docs/android-spike/**`.

---

## 7. Rollback

| Sytuacja | Działanie |
|----------|-----------|
| Zepsuty `android/` w worktree | `git checkout -- android/` |
| Cały spike | usuń worktree + branch **na polecenie Kingi**; tip Kingi nietknięty |
| Przypadkowy commit | nie push; revert lokalnie |
| Web/iOS prod | nietknięte strukturalnie (osobny worktree, zakaz plików) |

Tag `pre-android-spike` na `rebrand/integration` — tylko przed ewentualnym merge, na życzenie Kingi.

---

## 8. Definition of Done

- [x] A0 + A1 + A3.1 PASS  
- [x] A3.2 NOT RUN albo PASS po osobnym GO  
- [x] A4 stub udokumentowany  
- [x] A5 debug APK lokalny, „nie dystrybuować”  
- [x] Diff wyłącznie `android/**` + `docs/android-spike/**` **z wyjątkiem UX** zatwierdzonym przez Kingę: calendar overflow + Android overscroll (`lib/…`, commit `453de69` / `b5ee7df`)  
- [x] Zero zmian `ios/**`, `web/**`, `pubspec*` (lib tylko ww. wyjątki)  
- [x] Raporty A0 / A3 / A5 (+ A1, A4) + `SPIKE-DONE.md`

---

## 9. Ocena bezpieczeństwa (self-check)

**Cel: ≥ 9/10.**

### Dlaczego ≥ 9 (kontrole)
- Osobny worktree → nie miesza brudnego tipu Kingi (`ios`/`lib`).  
- Twarde odcięcie prod API przez `.invalid` na każdym buildzie.  
- Zakaz zmian `lib/` i `ios/` → brak wektora regresji shared/iOS w tym spike.  
- A3.2 (trial na prod) wyłączone domyślnie.  
- Zakaz `--release` i dystrybucji APK.  
- Push = stub; FCM poza scope.  
- Web/`main`/Netlify poza zasięgiem plików.

### Residual risks (dlaczego nie 10/10)
1. AGP 9.0.1 może wywalić pierwszy build (furtka 2×).  
2. Demo UI może mieć ekrany zależne od sieci — część A3.1 może być NOT RUN.  
3. Wrapper `spike_flutter` jest w shellu sesji, nie w CI/repo — dyscyplina człowieka (mitigacja: literal `.invalid` w wrapperze + zakaz surowego `flutter`).  
4. A3.2 (jeśli włączone) realnie może ruszyć trial na prod dla wskazanego `test-rebrand-*`.  
5. Backend F3-on-prod nie jest tu ponownie zweryfikowany — A3.2 wymaga osobnego odczytu.  
6. Jeden emulator ≠ wszystkie API Androida.  
7. Waiver iOS przed PASS = ryzyko produktowe (nie techniczne web/iOS binary).  
8. Lista loginów `test-rebrand-*` nie jest w repo — A3.2 zależy od uzupełnienia przez Kingę.  

---

## 10. Kolejność GO

1. Kinga: **PASS iOS TF** albo **waiver** + decyzja HASH worktree.  
2. `GO A0` → worktree + baseline.  
3. `GO A1` → boot + demo.  
4. `GO A3.1` → smoke demo.  
5. (opcjonalnie później) `GO A3.2` / `GO A4-manifest` / FCM — osobno.  
6. `GO A5` → APK debug lokalny.

---

## Streszczenie po ludzku

Robimy bezpieczny test „czy Android w ogóle wstaje”, w osobnym folderze projektu, z API celowo zepsutym, żeby nie tykać produkcji. Nie ruszamy iPhone’a, weba ani wspólnego kodu aplikacji. Żadnego sklepu i żadnego wysyłania APK. Dopiero gdy to przejdzie, można osobno zdecydować o teście na koncie testowym albo o prawdziwym Firebase.
