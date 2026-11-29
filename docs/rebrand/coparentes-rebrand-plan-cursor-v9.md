# Coparentes mobile — rebrand & screen changes: staged plan for Cursor (v9)

Version 9.0 · 29 Nov 2026 · **v9: 5e hardened without a human — capped review loop, adversarial + race + invariant tests, migration whitelist and rehearsal on a copy, daily integrity report, two-person soak, opt-in go-live, recovery from snapshots.** **v8 (Kinga, 12:20): no developer — REVIEW GATE becomes an AI REVIEW GATE + test-family soak; web later under its own plan (C18 = A); working rhythm added (§0.10–0.13).** v7 = v6 + review fixes: byte-identical undo (hash snapshot), Idempotency-Key, web workflow kept on `main`, fork end decision C18, notifications on settle/undo, PDF in simulator. Owner: Kinga (product, non-programmer). **v6 (Kinga's decisions, 29 Nov 12:06):** web and mobile share ONE Flutter codebase (local `main` = Netlify web build; ios/ and android/ in the same repo) and the web must stay absolutely untouched → mobile work lives on its own branches and never flows back into `main`; no Android (it does not exist yet); interim checks on the simulator, full test in TestFlight; custom categories dropped (5c removed); registration/login visual only; settle (5e) gets a 1-hour undo; split and PDF receipt already work on web → verify on mobile. v5 incorporates four rounds of skeptical review (senior engineer, QA/release) and Kinga's decisions of 29 Nov. v5 adds: admin flag endpoint (no DB edits), golden-update limits, backend repo protection, SYNC hotfix check, developer required for release. v4 adds: per-workspace flags tested in the fake test family, interim build prompt, environment check, non-bypassable protection, hard stop if no reviewer, exception ownership in Stage 9, real mobile rollback. Main v3 additions: CI + branch protection (machine-checked, not self-reported), reproducible screenshot script, interim TestFlight builds, weekly sync from the release branch, shared-backend rules (web + old builds), server kill switches, human code review gate for 5c/5e/6, Android rollout.
Code reviewed read-only: `Coparentes-App-vol-2-main` (Flutter; local copy last commit 12 Nov 2026 — GitHub may be newer) and `coparentes-backend-main` (Node/Express/Prisma; 21 Nov 2026).

---

## 0. How Kinga runs this plan (read first)

> **The web version is never touched (C1).** Web and mobile are the same code, but the web is built by Netlify from `main`. All mobile work happens on separate branches and is NEVER merged into `main`.
>
> **No developer (C12, Kinga 29 Nov).** High-risk PRs pass the **AI REVIEW GATE** instead (section B2): two independent AI reviews (a fresh Cursor reviewer chat on a different model + Claude in the Coparentes project) must both say PASS, and 5e additionally runs 7 days only for the fake test family before anyone else gets it.

1. **One stage = one new Cursor chat.** Never continue a stage in an old chat.
2. **Every stage has two turns:**
   - **Turn A** — paste the stage prompt. Cursor only analyses and writes the impact report, then ends with the line `WAITING FOR KINGA: GO / NO-GO`. It writes **no code**.
   - Read the top of the report (Polish summary). If it says `RISK: HIGH` or asks questions, answer them.
   - **Turn B** — reply `GO stage <N>` (plus your answers). Only now Cursor codes.
3. Cursor opens a Pull Request into the integration branch (never into the mobile release branch, never into `main` / the web). You check, on GitHub:
   - the **green check** (CI passed). No green check → no merge, whatever Cursor says;
   - in the **"Files changed"** tab: the number of files equals the list in the PR. A mismatch is a red flag;
   - the **Polish PR summary and before/after screenshots** (section D).
   For stages marked **REVIEW GATE** (5e app + backend; 6 only if it changes more than styling; SYNC with logic conflicts; the release PR) you also need two PASS reports from the AI REVIEW GATE (section B2) before writing MERGE OK.
   If everything is fine, reply `MERGE OK` and Cursor merges into the integration branch.
4. Stages run **strictly in order** (0 → 1a → 1b → … → 9). The next stage starts only after the previous one is merged (exception: §0.14).
5. **Red flags — stop and restart the stage in a new chat** (do not ask Cursor to "fix" its own violation): code appears before your GO; files outside the stage's list are changed; tests are deleted, skipped or weakened without being listed; anything touches `.env`, production, `main` or Netlify settings; the PR has no screenshots; CI is red or missing. Restart = close the PR, delete branch `rebrand/stage-<N>`, start a new chat (Cursor recreates the branch from rebrand/integration).
6. **Never paste passwords, `.env` contents or API keys into Cursor.**
7. **Your checks on the simulator** after every visible stage (1b, 1c, 2, 3, 4, 5a–5f, 6, 7, 8): the PR description gives you the exact steps (SIMULATOR CHECK, section F, end). You spend about 10 minutes: open the app in the iPhone simulator on your Mac, click through the changed screens, report anything odd.
8. At the very end (Stage 9) you test the whole app live in **TestFlight** on your iPhone. Only after your approval is the work merged into the mobile release branch, and the release goes out gradually (App Store phased release). No Android in this plan.
9. **Every Monday** (while the plan runs) open a short Cursor chat with the "SYNC" prompt (section F, end) so fixes made meanwhile in `main` (web) reach the mobile work. Direction is one-way: `main` → mobile, never back.
10. **Prepare once, before Stage 0a** (removes waiting later): create the fake test family test-rebrand-* in the app (2 parents, 2 children); make sure you can log in to App Store Connect and Railway; put the reference package folder (pakiet-cursor) on your Mac.
11. **Rhythm: one or two stages a day.** Morning: paste Turn A, answer the questions, write GO. Cursor codes while you do other things. Afternoon: check the PR and the simulator (10 min).
12. **Check in proportion to risk.** Stages with no visible change (0a, 0b, 0c, 1a): green check + file count only, no simulator. Visible stages: + simulator. Finance (4, 5x) and REVIEW GATE stages: everything, slowly.
13. **Second pair of eyes:** paste the Polish summary of Turn A and the PR description into the Coparentes project thread; Claude compares them with this plan and flags problems. If the GitHub repo is connected read-only, Claude reads the PR directly.
14. **Don't wait:** stages are in order, but if a stage is blocked on an answer, you may skip it and continue with the next one; come back later (never skip 0a–0c or 1a–1b).

---

## A. Reference package (`docs/rebrand/` in the repo)

| File | What it is |
|---|---|
| `coparentes-rebrand-plan-cursor-v9.md` | This plan (Cursor reads it in every stage) |
| `coparentes-brand-guidelines.md` | Source of truth for colours, fonts, spacing, components. |
| `mockups/dashboard-start-F-v3.png` | Parent dashboard (light, header tinted by custodian) |
| `mockups/kalendarz-opieki-F-v3-2.png` | Calendar: month, week-as-rows, day panel, care plan |
| `mockups/finanse-rozliczenia-E.png`, `mockups/finanse-E.html` | Finance direction "E" (HTML is clickable) |
| `mockups/flow-konto-F-v3-3.png` | Account creation |
| `mockups/panel-dziecka-dashboard-v11.png` | Child panel (stones on olive grass) |
| `assets/grass-olive.png` | Child panel background texture |
| `assets/logo_poziome.svg`, `assets/logo_znak.svg` | Logo sources (recolour per guidelines §2) |

Precedence when sources disagree: **(1) Decisions log (section C) → (2) brand guidelines → (3) mock-ups.** Mock-ups use the old background `#F7EEE0`; always use token `bg` = `#F5EEE4`.

---

## B. Safety protocol

Stage 0 saves this protocol as `.cursor/rules/safety.mdc` (with `alwaysApply: true`) so it applies to every chat. It is ALSO pasted in full at the top of every stage prompt (copy the block below into the `[[SAFETY PROTOCOL]]` slot — do not skip it).

```
=== SAFETY PROTOCOL (mandatory) ===
If this block is missing from the user's message, reply only: "PROTOCOL MISSING" and do nothing else.

GENERAL
- Never read, print, edit or commit .env or any secret. Never connect to production or Railway databases.
- WEB IS UNTOUCHABLE. Web and mobile share this codebase; Netlify builds the web from `main`. Never push to, merge into, open a PR into, rebase or tag `main`. Never edit netlify.toml, web/**, scripts/netlify-build.sh or Netlify settings. Never merge any rebrand/* or mobile/* branch into `main`. The only allowed direction is `main` → rebrand/integration (SYNC prompt).
- All work happens on branch rebrand/stage-<N> created from rebrand/integration (latest). PRs target rebrand/integration only.
- If you violate any rule, say so explicitly in your reply; do not hide it.
- Never push directly to rebrand/integration or the mobile release branch (branch protection enforces this from Stage 0b). Never merge a PR whose CI is not green.
- Test data: if no staging backend exists, tests on real servers use ONLY the fake test family accounts named test-rebrand-* (listed in docs/rebrand/release-backend.md). Never real families.
- Privacy: screenshots, goldens and fixtures use ONLY demo mode or fake test accounts. Never commit a real person's or child's name, message, photo or receipt.

TURN A — ANALYSIS ONLY (no code, no file changes except the impact report)
1. git fetch; print last commit hash/date of rebrand/integration, of the mobile release branch and of `main`. If the working tree is dirty, STOP.
   If `main` or the mobile release branch has commits that rebrand/integration does not have, STOP and tell Kinga to run the SYNC prompt first.
2. Write docs/rebrand/impact-stage-<N>.md:
   a. TOP: "PODSUMOWANIE DLA KINGI" — 5 short lines in Polish, plain language: what changes for the user, risk (NISKIE/ŚREDNIE/WYSOKIE = LOW/MEDIUM/HIGH), what could break, how you prevent it, questions for Kinga (numbered).
   b. Files you will change/create (ALLOWED LIST). Anything outside this list later = violation.
   c. For every symbol you will change (class, widget, function, provider field, route, constant, API field, string): all usages in lib/, test/, integration_test/ and (if relevant) the backend. Use the LIVE file only (see inventory.md for live vs dead duplicates).
   d. Web impact: confirm the change stays on mobile branches and nothing reaches `main`. If any change would also be needed on the web, list it as a question; do not make it.
   e. Dependent tabs/features that could break: Start, Czat, Kalendarz, Finanse, Dokumenty/Eksport, Dziecko (child login), Ustawienia (appearance/colour scheme), login/registration/onboarding/recovery code, demo mode & demo seed, offline sync, E2E encryption, push notifications, English overlay, analytics events.
   f. Risk level LOW / MEDIUM / HIGH (HIGH = models, serializers, API contracts, DB schema, auth, encryption, consents, payments, expense hash/status integrity, onboarding state).
   g. Tests covering these areas; gaps you will fill.
3. Baseline: run `flutter analyze` and `flutter test` (and backend `npm test` if touched — see BACKEND). Paste the raw summary lines into the report. Pre-existing failures: list, do not fix silently.
4. End your reply with exactly: WAITING FOR KINGA: GO / NO-GO
   Do not write code in this turn.

TURN B — ONLY after the user writes "GO stage <N>"
- Change only files on the ALLOWED LIST. If you need another file, stop and ask.
- Visual stages change presentation only: no business logic, provider APIs, routes, widget keys, semantics labels, analytics event names or persisted values. New calculations (if a stage allows them) go into pure, unit-tested functions.
- Never delete functionality. If a design has no place for a feature, keep it reachable and list it under "Open questions".
- Use brand tokens (from Stage 1a on). No new hard-coded Color(0x…), fonts, radii or gradients in screens.
- Strings stay Polish inside context.tr(); add English to lib/l10n/en_overlay.dart.
- Tap targets ≥ 44 px; text scale 1.3 / 2.0 and widths 360 / 390 / 430 px are checked by GOLDEN VARIANTS of every changed screen (not by hand); add Semantics labels for anything conveyed only visually (strike-through, colour, rotation).
- Tests: you may change an existing test assertion ONLY for visual/string changes, and every changed or added assertion must be listed in the PR. Never delete or skip a test.
- Small commits with clear messages. Before asking for merge, create tag pre-stage-<N> on the current rebrand/integration head (used for rollback).

BACKEND (only stages that say so)
- Separate PR in the backend repo. Additive, backward-compatible changes only (new nullable columns/tables; no renames, drops or type changes).
- The SAME backend serves the web app (C1) and old store builds. Never change the behaviour or response shape of an existing endpoint: add new endpoints or optional parameters only. In Turn A, read `main` (web) read-only and confirm the web keeps working unchanged with the new backend; if not, STOP — the web is not changed in this plan.
- Every new backend feature sits behind a server feature flag stored in a settings row (not an env var — changing an env var on Railway redeploys), default OFF — the kill switch. A flag has three states: OFF / ON for a list of workspace IDs (the fake test family) / ON for everyone. When OFF for a workspace, the new endpoint returns 404 and the app falls back to today's behaviour; both paths are tested.
- Flags are changed ONLY through an admin-only endpoint added in 5e: PUT /admin/flags/:name (admin token ≥ 32 random bytes, kept only in Railway variables, never in the repo, rotatable, held by Kinga in the macOS Keychain (never pasted into Cursor or any chat); rate-limited; audit log; no other writes; flag read with a cache ≤ 60 s). Never by editing DB rows (Railway UI, Prisma Studio, SQL). Kinga flips flags with the one-line Terminal command written in docs/rebrand/release-backend.md (it reads the token from the Keychain). Never by editing the DB.
- Before running npm test or any migration: print the DATABASE_URL host (never the password). If it is not localhost / a local test container, STOP.
- Prisma migration created and run on the local test DB only. Deployment to Railway is done by a human (see Stage 5 release steps), never by you.
- Turn A: check (read-only, from repo config/docs) whether Railway auto-deploys when the backend main branch changes, and say so in the Polish summary. If it does, merging IS deploying.

AFTER CODING (end of Turn B)
- Run flutter analyze (0 new issues) and flutter test (all green); backend npm test if touched. Paste raw summaries.
- Golden tests: run update-goldens only for goldens of screens on this stage's ALLOWED LIST. The PR shows each changed golden as an old/new image pair. A changed golden of a screen outside the list = red flag.
- Screenshots: run integration_test/screenshots_test.dart (created in Stage 0c; demo mode, navigates to every main screen) on the iOS simulator (iPhone 15, 390×844) — once on rebrand/integration (BEFORE) and once on the stage branch (AFTER). Put them in docs/rebrand/screens/stage-<N>/ and side by side in the PR. If the script cannot reach a changed screen, extend the script (allowed) rather than taking manual screenshots.
- Never mark a checklist item done that you did not execute; write NOT RUN and why.
- Open the PR into rebrand/integration with the PR TEMPLATE (section D). Do not merge until the user writes "MERGE OK".
=== END SAFETY PROTOCOL ===
```

---

## B2. AI REVIEW GATE (replaces the human developer, C12)

Used for: 5e backend PR, 5e app PR, Stage 6 if Turn A finds anything beyond styling, SYNC PRs with logic conflicts, and the release PR.
Kinga writes MERGE OK only after BOTH reviews below say PASS. Any FAIL → Cursor fixes in the same stage chat, then BOTH reviews run again.
**Maximum 2 FAIL→fix rounds.** A third FAIL stops the stage: for 5e, the release ships with today's settle flow and the flag stays OFF.

1. **Cursor reviewer chat** — a NEW Cursor chat, a DIFFERENT model from the one that wrote the code, read-only. Paste:
```
You are a skeptical senior reviewer. READ ONLY: do not edit files, do not run git commands that change anything, do not merge.
Review PR <link or branch name> against docs/rebrand/coparentes-rebrand-plan-cursor-v9.md (stage <N>) and the SAFETY PROTOCOL.
Check: files outside ALLOWED LIST; any change to `main`, web/**, netlify.toml; any change to existing endpoints or response shapes;
migrations not purely additive; money/balance/hash/integrity logic; transactions, idempotency, race conditions, time zones (server time);
auth & workspace isolation; tests deleted/skipped/weakened; missing tests from the stage prompt; secrets in code.
Run flutter analyze / flutter test / npm test (local DB only) and paste raw summaries.
For 5e backend: ATTACK, do not only read. On a scratch branch (never merged) write at least 5 adversarial tests: parallel settle of the same IDs;
undo racing an expense edit; undo racing a settle via the web's OLD settle endpoint; undo at exactly 60:00; replayed Idempotency-Key with a different body.
Any failing test = FAIL.
Output in Polish for Kinga: first line exactly "WERDYKT: PASS" or "WERDYKT: FAIL", then max 10 findings (file:line, why, fix), most severe first.
```
2. **Claude review** — paste the reviewer's verdict, the PR description and the PR diff (GitHub: add `.diff` to the PR URL, save, attach) in the Coparentes project thread, or let Claude read the connected repo. Claude answers PASS / FAIL with reasons in Polish.
3. **Extra for 5e:** the settle flag stays ON only for the fake test family for **at least 7 days** with TWO people: Kinga as parent A and a second person as parent B (second iPhone or simulator). At least 5 settles and undos, incl. one undo after 59 minutes, one attempt after 61 minutes, and at least 2 cases where both parents act within the same minute. Kinga runs `npm run integrity:report` every day of the soak (0 mismatches required).
4. **Go-live in steps:** after the Stage 9 release reached users, flag ON for at most 3 real families who opt in, for 14 days, with a daily clean integrity report; only then ON for everyone. Kinga keeps running the report daily for the first 30 days after go-live. Any mismatch → flag OFF the same day.

Honest limit: AI reviews are not a human developer; both reviewers rate 5e at most 8/10 without one. The plan compensates with: machine-checked migration, race and invariant tests, a minimal backend diff (5e), additive-only migration, a DB backup before every backend merge, the flag OFF by default, the soak period, and a rehearsed rollback.

---

## C. Decisions log (overrides the guidelines where they differ)

| # | Topic | Decision | Status |
|---|---|---|---|
| C1 | Web version | **Absolutely untouched.** Web and mobile share one Flutter codebase; Netlify builds the web from `main`. Mobile work: rebrand/* branches → mobile release branch (identified or created in Stage 0a). Nothing ever merges into `main`; SYNC is one-way `main` → mobile. Backend changes are additive only, so the web keeps working. | Kinga, 29 Nov (12:06) |
| C2 | Testing | CI (GitHub Actions) on every PR + screenshot script per stage; Kinga's 10-minute SIMULATOR CHECK after every visible stage; **Kinga tests the whole app live in TestFlight at the end** (Stage 9). No Android (does not exist yet). | Kinga, 29 Nov |
| C3 | Status `disputed` | Label **"Sporny"** (not "Odrzucony"). It is not a final rejection. Disputed expenses are shown with the dispute reason and do not count to the balance **only if** the existing balance logic already excludes them (verify; do not change balance logic). | Kinga, 29 Nov |
| C4 | Registration & login | **They work today → visual only** (colours, fonts, spacing, logo, visible copy that is not consent text). Steps, order, skip behaviour and logic stay exactly as today. The earlier "Pomiń / Później" change is withdrawn. | Kinga, 29 Nov (12:06) |
| C5 | Split & PDF receipts | Both already work on the web, and it is the same code. Stages 5b and 5d first VERIFY on the iOS simulator; change only presentation. If the code path is web-only (kIsWeb, dart:html, pdf.js) or fails on iOS: STOP and give Kinga 2–3 options (code in `main` is not changed). | Kinga, 29 Nov (12:06) |
| C6 | Small brand elements | App icon, splash, notification icon etc. are in scope (Stage 8). | Kinga, 29 Nov |
| C7 | Colour-scheme picker (`AppColorScheme`) | Keep the enum and the stored server value unchanged; every option resolves to the brand palette; hide the picker in Settings. | Default — Kinga to confirm |
| C8 | Dark theme | Force `ThemeMode.light` in the mobile app until a dark spec exists (avoids a half-old/half-new dark UI). Hide the dark-mode toggle; do not change the stored preference. | Default — Kinga to confirm |
| C9 | Bottom tabs | Keep today's tabs (Start, Czat, Kalendarz, Finanse, Dokumenty + Eksport flag), restyled per guidelines §8.2 (words, solace underline). Overrides the tab list in guidelines §8.2 until Kinga decides about "Dziecko". | Default — Kinga to confirm |
| C10 | Child panel "Lista" stone | Opens the existing child to-do list. | Default — Kinga to confirm |
| C11 | Paywall instructions (22 Nov) | Not part of this plan. | Default |
| C12 | Code reviewer | **No developer (Kinga, 29 Nov 12:20).** REVIEW GATE = AI REVIEW GATE (section B2) + 7-day test-family soak for 5e. Previous text, kept for reference: a human developer (one-off paid review, approx. 2–4 h per PR — reviewers' estimate) approves on GitHub the PRs of 5e (app and backend), Stage 6 if Turn A finds anything beyond styling, and any SYNC with logic conflicts, before merge. All other stages: CI + branch protection + Kinga's check. The developer also approves the release PR (integration → release branch). Name of the developer: ______. **Hard stop:** if no name by the end of Stage 4, stage 5e does not start; the other stages continue. Stage 9 can run, but the release PR cannot be merged until a named developer approves it (then 5e is excluded from that release). | Recommended — Kinga to decide |
| C14 | Kill switches | The only new backend feature (batch settle + 1-hour undo, 5e) has a server flag (settings row), default OFF. ON only for the fake test family during simulator and Stage 9 TestFlight checks; ON for everyone only after the Stage 9 release reaches users; OFF in one step if something goes wrong. | After review |
| C15 | Rollout | App Store phased release (7 days). No Android. | After review |
| C18 | End of the mobile fork | **Decided (Kinga, 29 Nov 12:18): the web is dealt with later, under its own plan (option A).** The mobile branches are a temporary fork. Original options: how web and mobile come back together — A) the web adopts the rebrand later under its own plan; B) the brand is switched by a build-time flag (`--dart-define=BRAND=v2`) so both can live on `main` again — only under its own reviewed plan with the same web-untouched rules; C) keep separate. A SYNC that conflicts in more than 10 files or in logic files STOPS and goes through the AI REVIEW GATE (B2). | Kinga, 29 Nov |
| C16 | Custom categories | **Dropped.** Only today's categories (Stage 5c removed). No backend change for categories. | Kinga, 29 Nov (12:06) |
| C17 | Settle undo | A settle is stored as one "Rozliczenie z <data>" record. **Either parent can undo it within 1 hour** (server time); after that it is final. | Kinga, 29 Nov (12:06) |
| C13 | Czat & Dokumenty | Next phase (after this plan). Now: only automatic theme changes from Stage 1; no layout/logic changes. | Kinga, 29 Nov |

Stage 0 appends this table to `docs/rebrand/coparentes-brand-guidelines.md` as "§14 Decisions log".

---

## D. PR template (owner-readable)

```
## Co się zmieniło dla użytkownika (PL, 3–6 punktów, bez żargonu)
## Logika zmieniona: TAK / NIE  (jeśli TAK — co dokładnie i dlaczego)
## Ryzyko: NISKIE / ŚREDNIE / WYSOKIE
## Zrzuty PRZED / PO  (każdy zmieniony ekran, obok siebie)
## Pliki zmienione  (lista; ⚠ oznacz każdy plik spoza ALLOWED LIST)
## CI: link do zielonego checka (bez zielonego checka nie ma merge)
## Testy: analyze / test / goldens (surowe podsumowanie) + zmienione asercje
## Liczba plików zmienionych: <n> (musi się zgadzać z zakładką Files changed)
## Smoke checklist (sekcja E): DONE / NOT RUN dla każdej pozycji
## Pytania otwarte
## Wersja webowa: nietknięta TAK (żaden plik nie trafia do main)
## Sprawdzenie na symulatorze dla Kingi: kroki 1–5 (co kliknąć, co powinno się pokazać)
## Review dewelopera: wymagane TAK / NIE (TAK dla 5e; 6 jeśli więcej niż wygląd)
## Jak cofnąć: revert tego PR (tag pre-stage-<N>); dla backendu: wyłącz flagę / redeploy poprzedniej wersji
```

---

## E. Smoke checklist (Cursor on simulator each stage; Kinga briefly on the simulator and fully in TestFlight at the end)

- [ ] Login (real test account) and demo mode open.
- [ ] Registration, invite code for parent B and for child.
- [ ] Start: every row shows data and navigates to the right tab; numbers match the Stage 0 baseline.
- [ ] Czat: thread list, open thread, send, reactions, attachments.
- [ ] Kalendarz: month, week, select day, add event, care-plan/schedule request, swap/exception.
- [ ] Finanse: add manual, add from receipt, accept, dispute, settle; balance equals baseline (or the expected change after the tested action).
- [ ] Dokumenty / Eksport: open, export PDF.
- [ ] Dziecko: child login → dashboard → each entry.
- [ ] Ustawienia: appearance, consents, recovery code, logout.
- [ ] English overlay: no missing strings.
- [ ] Offline banner + pull-to-refresh.
- [ ] Text scale 2.0 and 360 px width: no overflow on changed screens.

---

## F. Stage prompts

Paste the full SAFETY PROTOCOL from section B in place of `[[SAFETY PROTOCOL]]`.

### Stage 0 — Setup, inventory, baselines (no app changes) — three PRs: 0a, 0b, 0c

```
[[SAFETY PROTOCOL]]

STAGE 0a — Branches, docs and rules. No app code changes.
ALLOWED LIST: docs/rebrand/**, .cursor/rules/brand.mdc, .cursor/rules/safety.mdc, docs/branding-coparentes.md (header only).
0. Environment check (report, change nothing): OS (macOS required for iOS builds), Xcode version, Flutter version vs the repo, `gh auth status`,
   access to Apple Developer / App Store Connect (ask Kinga), signing setup. Any missing item → STOP and list what Kinga must arrange.
1. Branches (read-only first; Kinga does not know which branch TestFlight builds use):
   - Confirm `main` is the web production branch (netlify.toml publish = build/web; Netlify production branch) — report, change nothing.
   - Find which commit/branch the current TestFlight/App Store build came from: build number in ios/ and pubspec, git tags, CI configs
     (.github/workflows, codemagic.yaml, fastlane), feature/mobile-mvp, feature/mobile-platforms. Report the evidence.
   - If a mobile release branch exists, use it. If not (TestFlight was built from `main`), create mobile/main from the commit of the
     current TestFlight build (or from `main` if unknown, with Kinga's OK) and tag it pre-rebrand. From now on mobile releases come only from mobile/main.
   - Create rebrand/integration from the mobile release branch.
   - Netlify: list (read-only) whether branch deploys / deploy previews are on. Write in ci.md how Kinga sets "deploy only the production branch (main)"
     so no rebrand/* or mobile/* branch is ever built as web. Production web stays on `main`.
2. Kinga has placed the reference package in the folder pakiet-cursor/ in the repo root (untracked; this is expected and is the ONLY untracked
   content allowed — ignore it in the dirty-tree check of Turn A step 1). Move its contents into docs/rebrand/ (section A) on rebrand/integration
   (plan v9, guidelines, mockups/, assets/, prompty/; skip the .docx), then delete pakiet-cursor/. Append the Decisions log (plan section C) to the guidelines as §14.
3. docs/branding-coparentes.md: add at the top "DEPRECATED — superseded by docs/rebrand/coparentes-brand-guidelines.md (29 Nov 2026)". Do not delete.
4. .cursor/rules/safety.mdc (alwaysApply: true) = the SAFETY PROTOCOL; .cursor/rules/brand.mdc = "follow docs/rebrand/coparentes-brand-guidelines.md incl. §14; tokens only; terracotta only for actions; parent A #3F6A62, parent B #A8C6C0; radius 0".
5. docs/rebrand/release-backend.md: exact click-path in Railway for (a) DB backup/snapshot, (b) deploy, (c) redeploy previous release,
   (d) switching the settle-batch flag on/off (one Terminal command, token from the Keychain), (e) a rollback rehearsal Kinga does once before the 5e backend merge — written for a non-programmer, with screenshots placeholders. Say whether backend auto-deploys on merge.
6. Ask Kinga whether a non-production backend exists. Either way, Kinga creates (in the app, by hand) a fake test family test-rebrand-* : parent A, parent B, two children.
   Record their workspace ID(s) in release-backend.md (no passwords). This family is the only one used for flags and live tests.
   Exclude it from analytics; delete it after the release.
```

```
[[SAFETY PROTOCOL]]

STAGE 0b — CI and branch protection. No app code changes.
ALLOWED LIST: .github/workflows/mobile-ci.yml (new), backend repo .github/workflows/backend-ci.yml (new, separate PR), docs/rebrand/**.
1. GitHub Actions on every PR into rebrand/integration: flutter pub get, flutter analyze, flutter test (incl. goldens once 0c exists),
   pinned Flutter version = the one in the repo (.fvm / pubspec / README; ask if unknown). Runner: ubuntu-latest — goldens are recorded on it.
   Backend: npm ci + npm test against a service-container Postgres (never a remote DB).
2. Write in docs/rebrand/ci.md the exact GitHub settings Kinga (repo admin) must click: branch protection for rebrand/integration, the mobile
   release branch, `main` AND the backend repo's main branch — require PR, require the CI check to pass, no direct pushes, no force-push; for REVIEW GATE stages
   and the backend main: require the CI check (no approval count — Kinga and Cursor may use the same GitHub account; the AI REVIEW GATE is the review).
   Turn on backend-main protection only after the 0b backend-ci PR is merged.
   `main` (web) is special: BEFORE proposing any protection, report who pushes to `main` today and how (git log authors, direct pushes vs PRs).
   Proposal for `main`: no force-push, no deletion; require PR / 1 approval ONLY if Kinga confirms the web's current hotfix workflow still works
   (a single web maintainer cannot approve their own PR). Never block the web's existing update path.
   CI runs on PRs into rebrand/integration and the mobile release branch only — not on `main`'s existing pipeline (do not edit existing workflows).
   Also tick "Do not allow bypassing the above settings" (applies to administrators too). The GitHub account Cursor uses must not be able to approve
   its own PRs if separate accounts are used; REVIEW GATE PRs require two PASS reports (section B2). Cursor does not change repository settings itself.
3. Add a workflow_dispatch job update-goldens: runs flutter test --update-goldens on ubuntu-latest and commits the result to the given stage branch.
   Cursor triggers it with `gh workflow run update-goldens -f branch=<branch>`; never records goldens locally.
4. Prove it works: open a draft PR with a trivial docs change → green check; show the link.
```

```
[[SAFETY PROTOCOL]]

STAGE 0c — Inventory, baselines, screenshot script. No app behaviour or visual changes.
ALLOWED LIST: docs/rebrand/**, test/goldens/** and test/rebrand_baseline/** (new tests only), test/flutter_test_config.dart (new; font loading),
integration_test/** (new only).
1. docs/rebrand/inventory.md:
   - Every route/screen: file, tab, who sees it (parent A/B, child, observer). For duplicated folders
     (lib/features/X vs lib/screens/X for finance, calendar, child, dashboard): find from the router/navigation which file is LIVE;
     mark the other DEAD. Later stages edit only LIVE files and never delete DEAD ones.
   - Hard-coded colours (Color(0x…), ~160 today) by file with counts; radius constants usage; fonts (Poppins/Inter on login);
     gradients; AppColorScheme usages and the server appearance-profile field.
   - Mapping table OLD constant → NEW token. Each old constant gets ONE token: the one of its MOST COMMON usage context.
     Every call site whose context differs (e.g. primaryTeal on a heading that would turn terracotta) is listed as an EXCEPTION
     with file:line and the owning stage; that stage fixes it. Stage 9 checks the exception list is empty.
   - Finance: statuses and how balance treats each; split presets; category list; OCR flow (photo, PDF?); dispute flow; settle flow; export flow.
   - Calendar: month widget, week view, schedule wizard, approval flow (who approves what).
   - Child dashboard: every section/action.
   - Registration: current steps, state machine, where recovery code/keys are generated.
   - Czat & Dokumenty (for the next phase): screens, widgets, providers, API routes (threads.js, documents.js, exports.js), tests, E2E (ThreadKey), attachments, reactions, tags/categories.
   - Brand assets: app icon sources (iOS), native splash, PDF export header/fonts, email templates (backend).
   - Web-only vs shared code: list kIsWeb / dart:html / web-specific branches touching finance (split, receipts/PDF), auth and export, so later stages know what runs on iOS.
   - Rough effort per stage.
2. Put Poppins/Inter (today's runtime fonts) TTFs in test/fonts/ and load them, plus the app's bundled fonts, in test/flutter_test_config.dart,
   so goldens render real text and stay identical when Stage 1a bundles the fonts.
3. Goldens (demo mode) for shared widgets and the main screens (Start, Kalendarz month/week, Finanse overview/list/add, registration steps,
   child dashboard), each at 390 px / text scale 1.0, plus variants 360 px / text scale 2.0. Record them with the update-goldens CI job (0b), not on a Mac.
4. test/rebrand_baseline/finance_baseline_test.dart: balance, pending count/amount and per-status totals on the demo seed / fixtures; asserts today's values.
5. integration_test/screenshots_test.dart: starts demo mode, navigates to every main screen (Start, Kalendarz month/week/day panel,
   Finanse overview/list/detail/add, registration steps 1–4, child dashboard) and saves a named screenshot of each.
6. docs/rebrand/baseline.md: demo-mode numbers (balance, pending count, next handover, unread counts) + the screenshot set from step 5.
```

### Stage 1a — Tokens & fonts (no visible change)

```
[[SAFETY PROTOCOL]]

STAGE 1a — Brand tokens and bundled fonts. NO visible change in this stage (goldens must stay identical).
ALLOWED LIST: lib/theme/brand_tokens.dart (new), lib/theme/brand_text.dart (new), assets/fonts/** (new), pubspec.yaml (fonts/assets only),
lib/main.dart (font licence registration + google_fonts config only), test/theme/** (new).

1. brand_tokens.dart: colours exactly as guidelines §3.5 (bg #F5EEE4, paper #FFFCF6, creamLight #F7EEE0, cream #EAD2B0, olive #3B3F21,
   ink #2A2D16, muted #4F5240, hair #DDDFCB, action #963417, acqua #628981, parentA #3F6A62, parentASoft #BFD5D0, parentB #A8C6C0,
   parentBSoft #E7EFEC, solace #CF893A, solaceSoft #F3DDB8, warn #7A4A12, rejectSoft #EFD5C8, gold #7A5A2E, plus #2F5A52,
   onColor #14160A; header tints #BDD2CD / #E6C3B2), spacing (2,4,8,12,16,24,32,48), radius 0, line widths, tap 44.
2. Fonts: bundle Newsreader (400/500/600 + italic 400; optical size) and Hanken Grotesk (400–700) as TTF assets.
   Also bundle the fonts the login screen uses today (Poppins, Inter) so nothing changes visually. Only then set GoogleFonts.config.allowRuntimeFetching = false.
   Poppins/Inter assets are removed in Stage 9 once unused. Register the OFL licences in LicenseRegistry. Verify Polish diacritics.
3. brand_text.dart: TextStyles per guidelines §5 (display-xl … tab), tabular figures for amounts.
4. Unit test: every token hex equals the guidelines; contrast of the documented pairs ≥ the guidelines §4 values.
Nothing uses these yet.
```

### Stage 1b — Theme & shared widgets (visible) ⚠ C7, C8

```
[[SAFETY PROTOCOL]]

STAGE 1b — Apply tokens to ThemeData and shared widgets.
ALLOWED LIST: lib/theme/app_theme.dart, lib/models/app_color_scheme.dart (resolution only), lib/widgets/** (shared widgets; NOT messaging-specific
logic), lib/main.dart (themeMode only), the settings widget that shows the colour-scheme picker (hide only), test/goldens/** (update), test/theme/**.

1. Light ThemeData from tokens: scaffold/background bg; ColorScheme; AppBar; cards (no elevation, radius 0, hairline border); buttons
   (primary = action/creamLight; secondary = outline olive); inputs (1 px olive, paper fill, radius 0); chips/tags; dividers; dialogs;
   bottom sheets; snackbars; NavigationBar (text labels; active = bold + 2 px solace underline; inactive = muted). Tabs per Decisions C9.
2. Old constants keep compiling: point each to its ONE token from the inventory mapping table, mark @Deprecated. No mass rename.
   Call sites listed as EXCEPTIONS are not touched here (outside ALLOWED LIST); their owning stage fixes them.
   parentAColor → parentA, parentBColor → parentB, childColor → solace. Remove brandGradient from shared widgets.
3. AppColorScheme (C7): do not remove/rename enum values; all resolve to the brand palette; server value read/written unchanged;
   appearance-profile behaviour unchanged; hide the picker. Test: every stored enum value still parses.
4. Dark theme (C8): themeMode = ThemeMode.light for now; hide the dark-mode toggle; do not change the stored preference; leave darkTheme code in place.
5. Update goldens deliberately; list each.
Czat & Dokumenty: only what the shared theme changes automatically (C13).
```

### Stage 1c — Logo in the app

```
[[SAFETY PROTOCOL]]

STAGE 1c — Logo. ALLOWED LIST: lib/widgets/brand_widgets.dart, assets/branding/** (new recoloured logo files), pubspec.yaml (assets), test/goldens/**.
Recolour docs/rebrand/assets/logo_*.svg per guidelines §2 (left house acqua #628981, right house terracotta #963417, arcs solace #CF893A,
wordmark olive #3B3F21). Export PNG @1x/@2x/@3x or use flutter_svg only if it is already a dependency (do not add dependencies without asking).
Keep the BrandLogo API. On dark grounds: cream pill. App icon & splash are Stage 8.
```

### Stage 2 — Start (parent dashboard)

```
[[SAFETY PROTOCOL]]

STAGE 2 — Parent dashboard. Mock-up docs/rebrand/mockups/dashboard-start-F-v3.png. Presentation only; data from existing providers.
ALLOWED LIST: the LIVE parent dashboard file and lib/features/parent/widgets/* (per inventory), test/goldens/**, new widget tests.

Layout: eyebrow "DZIŚ · <dzień> <dd.mm>" + parent name; header band tinted by current custodian (parent A #BDD2CD / parent B #E6C3B2);
serif heading "<Dziecko> jest u <mamy/taty> do <dzień> <hh:mm>"; next handover line; logo sign on a 1 px solace line;
numbered rows 01–04 (Czat z <drugi rodzic> + unread, Kalendarz + next event, Finanse + pending count · amount, Czat z <dziecko>) navigating
exactly where today's cards navigate; "NAJBLIŻSZE" (3 events, date in parent colour) + "Wszystkie"; child switcher, onboarding tour and banners kept (restyled).
Acceptance: values equal baseline.md; same analytics events fire on taps (list them).
```

### Stage 3 — Calendar ⚠ MEDIUM

```
[[SAFETY PROTOCOL]]

STAGE 3 — Calendar. Mock-up docs/rebrand/mockups/kalendarz-opieki-F-v3-2.png.
ALLOWED LIST: LIVE calendar files (lib/features/calendar/** per inventory), lib/widgets/google_style_month_calendar.dart,
custody_schedule_wizard.dart, booking_style_calendar_picker.dart, mini_calendar_date_sheet.dart, tests/goldens.
Must stay green unchanged: test/custody_calendar_colors_test.dart, booking_range_tap_test.dart (except listed visual assertions).

Visual: month cells filled with custodian soft colour (A #BFD5D0, B #E7EFEC); legend strong colours + day counts; today = olive square frame;
outside-month muted; events as square tags. Month/Week toggle: active = action + creamLight.
Week view: 7 rows (large serif date + weekday | parent tag + events); the whole row opens the same selected-day panel as month view;
no separate "+ Termin" in week view (adding stays in the day panel). Day panel: custodian chip, "Zmiana opieki" (action), events, add row.
Care plan: "+ Zatwierdź" (action) is the submit of the EXISTING flow (if the other parent approves today, keep that). If the existing flow
differs from "apply after confirm", STOP and describe it to Kinga. No change to custody computation, swaps, exceptions, API.
```

### Stage 4 — Finance, visual (direction E)

```
[[SAFETY PROTOCOL]]

STAGE 4 — Finance VISUAL. Mock-ups docs/rebrand/mockups/finanse-rozliczenia-E.png + finanse-E.html.
ALLOWED LIST: LIVE finance screen + lib/features/finance/widgets/*, new lib/features/finance/finance_view_math.dart, tests/goldens.
lib/providers/finance_provider.dart is NOT on the list (read it, do not change it).
Balance logic must not change: test/finance_balance_test.dart and test/rebrand_baseline/finance_baseline_test.dart stay green unchanged.

New derived values (per-row effect on my balance, who-paid split, per-child totals, category %) ONLY via pure functions in finance_view_math.dart,
with unit tests incl.: sum of row effects over accepted & unsettled expenses == existing balance (demo seed + fixtures); multi-child expenses
(ExpenseChild) counted consistently with existing logic (document the rule); empty month; rounding to grosze.

Overview: balance block (eyebrow, italic serif sentence "Marek ma Ci oddać" / "Masz oddać Markowi" / "Jesteście rozliczeni", display amount with "zł"
in gold italic, note "od <data>"); quick-action rows (Dodaj [action], Skanuj paragon [existing OCR], Rozlicz [existing], Eksport PDF [existing]);
"I. Do decyzji" (list only; buttons in Stage 5a); "II. Wydatki w <miesiącu>" (month nav, total, two-colour who-paid bar, per-child dots, category list
dot·name·%·amount); "III. Ostatnie operacje" grouped by date with effect on my balance (+ plus colour / − olive): pending grey + "po akceptacji";
disputed (label "Sporny", C3) + dispute reason + "nie liczy się do salda" only if true in existing logic; settled grey + "rozliczone".
Semantics: announce these states in words. List screen with filters (dziecko, kategoria, status, kto zapłacił) and 4 px category stripe.
Detail and add sheet restyled; all fields/validation kept. Status labels: Do akceptacji / Zaakceptowany / Sporny / Oddane.
Large amounts: use FittedBox/scaleDown so "12 345,67 zł" never overflows at 360 px / text scale 2.0.
```

### Stage 5 — Finance functions ⚠ HIGH — five separate PRs (5a, 5b, 5d, 5e, 5f), each with its own Turn A / Turn B

Stage 5c (custom categories) is REMOVED (C16): only today's categories. Only 5e changes the backend.

Release order for the 5e backend (click-path in docs/rebrand/release-backend.md):
1. Backend PR: CI green + two PASS reports (AI REVIEW GATE, B2).
2. **Migration rehearsal on a copy:** restore the latest backup into a TEMPORARY Railway service (click-path in release-backend.md), run the migration and the 5e tests there, then delete that service. Any error → STOP.
3. **DB backup/snapshot BEFORE writing MERGE OK** — if the backend auto-deploys, merging is the deploy.
4. Merge/deploy with the flag **OFF**. Check the current store app and the WEB app still work unchanged (login, finance list, add expense, today's settle).
5. Only then the app PR is merged into rebrand/integration.
6. The flag is switched ON for the fake test family only (so simulator and Stage 9 TestFlight checks test the real feature), and ON for everyone only after the Stage 9 release has reached users (C14). If anything goes wrong: flag OFF; data is repaired from the Settlement snapshots with a script that passes the AI REVIEW GATE. A full DB restore is the LAST resort — it loses every family's data written after the backup. Redeploy the previous release only if the new code itself breaks the server.
The app treats a missing endpoint (404) or flag OFF as "feature off" and uses today's settle flow. Kinga does the backup/deploy herself following release-backend.md step by step; before the first one she does the rollback rehearsal (0a.5e). If any step is unclear, STOP and ask in the Coparentes project thread.

```
[[SAFETY PROTOCOL]]

STAGE 5a — "Do decyzji" inline actions (app only).
ALLOWED LIST: LIVE finance overview + its widgets, tests.
For pending expenses added by the OTHER parent: "Akceptuj" (primary) and "Oznacz jako sporny" (secondary → opens the EXISTING dispute sheet, reason required).
For my own pending: "czeka na akceptację <imię>". Use existing endpoints/provider methods only. Disable while offline if the existing actions are disabled offline.
```

```
[[SAFETY PROTOCOL]]

STAGE 5b — Split options: VERIFY first (C5: works on the web, same code). App only.
Turn A: on the iOS simulator (fake test family or demo), add an expense with each existing split preset incl. 100%/0% if present; report what works,
what does not, and whether any code path is web-only (kIsWeb). Show how the balance treats 0.0 and 1.0 (existing tests).
Turn B: presentation only — restyle the existing split selector (dropdown with live preview "Twoja część / część <imię>"). Add a missing preset
(e.g. 100% płacący = splitRatio 1.0, 100% drugi rodzic = 0.0) ONLY if the backend already accepts it and the balance tests prove it; otherwise STOP and ask.
No backend change, no balance-logic change. REVIEW GATE (C12) only if Turn A finds that logic must change.
```

```
[[SAFETY PROTOCOL]]

STAGE 5d — Receipt from photo or PDF: VERIFY first (C5: works on the web, same code). App only.
Turn A: find (in inventory "web-only vs shared code") how the amount is read today (backend OCR endpoint vs client-side). On the iOS simulator,
test photo and PDF with the fake test family; report results. If PDF reading is web-only (dart:html, pdf.js, kIsWeb) or fails on iOS: STOP and give
Kinga 2–3 options with effort and risk. Code used by the web is not changed.
Turn B: presentation only, plus iOS-only wiring if the shared backend endpoint already does the work (file picker / camera permission strings in
ios/Runner/Info.plist if missing — list them). The app pre-fills ONLY the amount; the parent confirms or edits it before saving.
```

```
[[SAFETY PROTOCOL]]

STAGE 5e — "Rozlicz" (settle) with 1-hour undo — HIGH. BACKEND PR first, then APP PR. AI REVIEW GATE for both (B2), 7-day soak.
MINIMAL BACKEND DIFF: new files only (route file, service, Prisma model + migration, tests) + one line registering the route. No edits to existing
finance code paths except calling the SAME function today's settle uses (if settle logic is inline, STOP and show Kinga before extracting it).
Backend (additive only; the existing settle endpoint and response shapes stay unchanged — the web and old builds use them):
- New table Settlement(id, workspaceId, createdById, createdAt, expenseIds[], total, currency, idempotencyKey unique, preSettleSnapshot json
  (every field settle changes, per expense, incl. hash and integrity fields), undoneAt nullable, undoneById nullable).
- POST /finances/settle-batch {expenseIds}: in ONE transaction, only if every expense is still accepted & unsettled (else 409 with the conflicting IDs),
  set them settled exactly as today's settle does (same fields, same hash/integrity handling — verify and keep integrity tests green), create the Settlement.
  Idempotency: the client sends an Idempotency-Key header; a repeat with the same key returns the original Settlement (200); a repeat without a key
  for already-settled expenses returns 409.
- POST /finances/settlements/:id/undo: allowed for EITHER parent of the workspace, only if now − createdAt ≤ 60 min (SERVER time) and not yet undone;
  in ONE transaction restores each expense to its BYTE-IDENTICAL pre-settle state from preSettleSnapshot (status, settledAt, hash and any integrity
  fields) only if none changed since settle; else 409.
  After 60 min → 410 "rozliczenie jest ostateczne". Idempotent.
- GET /finances/settlements (latest first; 404 when the flag is OFF). Same auth & workspace isolation as other finance routes. Audit log for settle and undo.
- Flag settle_batch (settings row; OFF / test-family workspace IDs / everyone; default OFF). When OFF: new endpoints return 404 and the app uses today's settle flow.
  The admin-only flag endpoint (BACKEND rules) is added in this PR.
- Concurrency: lock the affected expense rows (SELECT … FOR UPDATE) inside the settle and undo transactions.
- Migration whitelist: CI runs `prisma migrate diff` and FAILS if the SQL contains anything other than CREATE TABLE / CREATE INDEX / ADD CONSTRAINT on the new table.
- Race tests in CI against the Postgres service container, each run 50 times in parallel: settle-batch × settle-batch on the same IDs; settle vs accept/dispute;
  undo vs undo; undo vs expense edit. Exactly one request succeeds, the rest get 409.
- Invariant (property-based) test: 500 random sequences of add/accept/dispute/settle/undo; after every undo the balance equals the balance before that
  settle and the expense-integrity check passes.
- Read-only script `npm run integrity:report`: for every workspace recompute expense hashes and balance, check every Settlement total equals the sum of
  its expenses; print ONLY counts of mismatches (no names, no amounts per family). Never writes.
- Tests: transaction rollback, 409 conflicts, idempotency, undo at 59 and 61 min (fake clock), undo by the other parent, isolation, flag OFF → 404,
  balance before settle == balance after undo, after undo every expense equals its pre-settle snapshot AND the expense-integrity check passes,
  web's existing settle endpoint unchanged (contract test).
- Notifications: settle and undo send the EXISTING finance notification to the other parent. If none exists for settle, list it as a question;
  do not add a new push type without Kinga's OK.
App:
- Confirm dialog: number of expenses, total, "Możesz to cofnąć przez 1 godzinę. Potem rozliczenie jest ostateczne."
- The client sends the explicit list of expense IDs it showed. Disabled while offline (not queued).
- After settle: an entry "Rozliczenie z <data> · <kwota>" in Ostatnie operacje with "Cofnij (zostało <mm> min)" for both parents; hidden after 60 min
  (server decides; client time only for the countdown label). 409/410 → clear message in Polish naming which expense blocked it (e.g. "Nie można cofnąć: wydatek <nazwa> został zmieniony"), then refresh.
- Payments are only recorded — no money transfer.
Turn A: confirm (read-only) the web settle path and web finance screens are unaffected; check whether the web will show the settled/undone state correctly.
Ask Kinga: if the other parent uses only the web, they will see the expenses as settled but cannot see the settlement or undo it there. Acceptable?
```

```
[[SAFETY PROTOCOL]]

STAGE 5f — Finance PDF export with filters.
In the existing export flow add a finance export with checkboxes (Podsumowanie i saldo, Podział na dzieci, Podział na kategorie, Lista wydatków,
Komentarze i sporne, Zdjęcia paragonów) and selects (dziecko; okres: miesiąc / kwartał / rok / własny). Reuse export_pdf_service; embed a TTF with
Polish diacritics in the PDF (bundled Hanken Grotesk); extend export_pdf_service_test (diacritics, each checkbox, empty period).
```

### Stage 6 — Account creation & login — VISUAL ONLY (C4)

```
[[SAFETY PROTOCOL]]

STAGE 6 — Registration & login: restyle only. They work today; do not change how they work.
Mock-up docs/rebrand/mockups/flow-konto-F-v3-3.png is a STYLE reference only (colours, type, spacing) — not a new step structure.
ALLOWED LIST: LIVE lib/screens/auth/** widgets/build methods (styling only), invite widgets (styling only), tests/goldens.
Do NOT change: steps, their order or count, skip behaviour, validation, auth, OTP, password rules, consent text/storage/versioning, encryption key /
recovery-code generation and timing, invite-code logic, analytics event names, route names, widget keys, demo-mode link and route.
Changes: brand tokens instead of Poppins/Inter and demo orange; logo; spacing; larger login card; buttons/inputs per guidelines. Visible non-consent
copy changes only if Kinga approves them in Turn A (list each, old → new). Every consent checkbox stays visible.
Turn A: list every screen and string you will touch. If anything beyond styling seems necessary, STOP and ask (then REVIEW GATE, C12).
Tests to keep green unchanged: consent_registration_screen_test, consent_logic_test, email_invite_test, onboarding_tour_parent_invite_test,
parent_invite_actions_test, recovery_code_*. Kinga's simulator check: register a fresh fake account end to end and log in again.
```

### Stage 7 — Child panel (stones) ⚠ C10

```
[[SAFETY PROTOCOL]]

STAGE 7 — Child dashboard. Mock-up docs/rebrand/mockups/panel-dziecka-dashboard-v11.png; guidelines §9.
ALLOWED LIST: LIVE child dashboard file, lib/features/child/widgets/*, assets/branding/grass-olive.* , pubspec.yaml (asset), tests/goldens.
Turn A: list every section/action on today's child dashboard and where each will live (inside a stone's screen or below the stones).
Background: grass texture (compress to ≤ 400 KB; use cacheWidth), top overlay gradient rgba(24,26,12,.55)→transparent 300 px; cream text with soft shadow;
greeting "Cześć, <imię>!" (Hanken 700 40 px) + "Dziś śpisz u <mamy/taty>." (15 px).
Four stones (CustomPainter/ClipPath irregular pebbles, ~300 px, slightly rotated, bleeding off edges; whole stone tappable):
Plan na dziś (terracotta/cream text) → existing today/to-do; Kalendarz (cream/#14160A) → existing child calendar; Czat (solace/#14160A) → existing
child messaging; Lista (acqua/#14160A) → C10. Stone effect per guidelines §9 table. Labels 35 px / hints 17 px from real data.
Semantics label per stone (e.g. "Plan na dziś, 3 sprawy, przycisk"). No faces, mascots, emoji, illustrations.
Performance: profile on the iOS simulator (and an older iPhone model profile) and report frame times (build/raster ms); the real check is Kinga's TestFlight run on her iPhone in Stage 9.
Keep child_dashboard_profiles_test green.
```

### Stage 8 — Small brand elements (C6)

```
[[SAFETY PROTOCOL]]

STAGE 8 — Brand assets & small UI elements (iOS only; NOT web — never touch web/** icons, manifest or favicon).
ALLOWED LIST: ios/Runner/Assets.xcassets/**, ios/Runner/Base.lproj/LaunchScreen.storyboard, flutter_native_splash / launcher-icon config (only if already used;
otherwise ask before adding a dev dependency), lib/widgets/** (empty states, loaders, snackbars, dialogs), lib/services/export_pdf_service.dart
(header/logo/fonts only), tests/goldens.
1. App icon (iOS all sizes: logo sign on bg #F5EEE4) — show Kinga a preview image in Turn A before generating.
2. Native splash: bg #F5EEE4 + logo sign, light only.
3. Android assets: out of scope (no Android app yet) — do not touch android/**. If icon/splash tooling would also write android/ or web/ files, configure it for iOS only.
4. Loading indicators (olive), empty states (text only, no illustrations), snackbars/dialogs, pull-to-refresh colour.
5. PDF export header: recoloured logo, Newsreader/Hanken, brand colours.
6. Email templates (backend): list them in Turn A; changes only after Kinga's OK, as a separate backend PR.
7. Store screenshots/listing: out of scope (list what will need updating).
```

### Stage 9 — Final review, TestFlight, release

```
[[SAFETY PROTOCOL]]

STAGE 9 — Final review & release candidate. No new features.
ALLOWED LIST: the file:line call sites on the inventory EXCEPTION list (change only which colour token they use; no layout changes),
removal of @Deprecated constants with zero usages and unused Poppins/Inter assets (only if `main`/web does not need them — it is a separate branch, so
removal on mobile branches is fine), version/build number, docs/rebrand/**.
Czat & Dokumenty exceptions are NOT fixed here: they go into final-review.md for the next phase (C13).
1. Search lib/ for remaining Color(0x…), gradients (except child-panel stones/overlay), radius > 0, Poppins/Inter, purple/blue values.
   On the EXCEPTION list: replace with tokens. Outside it: do not change; justify each in docs/rebrand/final-review.md.
2. Contrast audit vs guidelines §4; accessibility pass (text scale 2.0, VoiceOver labels on key screens).
3. Czat & Dokumenty: list everything still off-brand (input for the next phase, C13).
4. Full smoke checklist on the iOS simulator; screenshot script output of every main screen. Confirm the inventory EXCEPTION list is empty.
5. Web check (read-only): confirm `main` has no new commits from this plan (git log) and the production web still builds from `main` unchanged.
6. Bump version/build number; write release notes in Polish (for testers).
7. Prepare (do NOT upload yourself) a TestFlight build from rebrand/integration; tell Kinga exactly how to upload it (or which human does it).
   TestFlight check (Kinga, fake test family, settle flag ON for its workspace): full smoke checklist + settle and undo within 1 hour end to end.
8. After Kinga's approval ("RELEASE OK") and two PASS reports (B2): open PR rebrand/integration → mobile release branch (NOT `main`). Do not merge it yourself.
9. Release plan in docs/rebrand/release.md: App Store phased release (7 days) with what to watch (crash reports, support messages); when to switch on the settle flag (C14).
Rollback (mobile): reverting code does not uninstall the update from phones. So: 1) pause the App Store phased release;
2) switch the settle flag OFF; 3) ship a hotfix build from the revert (tag pre-rebrand) through the normal review. Backend changes are additive
(previous Railway release can be redeployed; never drop the new table). The web is unaffected because nothing reached `main`.
```

### SYNC — weekly, every Monday while the plan runs

```
[[SAFETY PROTOCOL]]

SYNC — Bring fixes from `main` (web/live code) and the mobile release branch into rebrand/integration. ONE-WAY: never the other direction.
ALLOWED LIST: only what the merge brings in, plus conflict resolution.
1. Turn A: list commits on `main` and on the mobile release branch that are not in rebrand/integration (hash, date, message, files). Predict conflicts.
2. Turn B (after GO): branch sync/<date> from rebrand/integration, MERGE (never rebase) `main` and the mobile release branch into it, resolve conflicts keeping
   both the fix and the rebrand, run CI, open the PR into rebrand/integration with the usual template. Nothing to sync → say so and stop.
Never push anything to `main`. For every synced commit, state where its change now lives (file:line) and confirm any test it added still passes.
If a conflict touches logic files (providers, models, services, auth) or more than 10 files, STOP: the SYNC PR is a REVIEW GATE (C12, C18).
For SYNC PRs Kinga checks the green CI, the conflict list and the per-commit list (the file count will not match an ALLOWED LIST).
```

### SIMULATOR CHECK — Kinga, after every visible stage

Cursor puts this into every PR (section "Sprawdzenie na symulatorze"): 1) the one command to start the app from the stage branch in the iPhone 15
simulator on Kinga's Mac (or "open the project in Cursor and press Run" — whichever works on her machine, checked in 0a); 2) demo mode or the fake
test family login; 3) the exact screens to open and what she should see (for 5d: drag a sample receipt PDF and JPG onto the simulator window first,
so they appear in Files and Photos); 4) login + finance balance equals baseline; 5) how to stop the app.
No build number bump, no upload, no code change.

---

## G. Order, risk, backend

| Stage | Risk | Backend | Note |
|---|---|---|---|
| 0a Branches, docs & rules | none | no | finds the TestFlight branch, creates mobile/main if needed + rebrand/integration; web stays on `main` |
| 0b CI & protection | none | CI only | green check mandatory; `main` protected |
| 0c Inventory & baselines | none | no | goldens, screenshot script, web-only code list |
| 1a Tokens & fonts | low | no | no visible change |
| 1b Theme & shared widgets | medium | no | C7, C8 |
| 1c Logo | low | no | |
| 2 Start | low | no | |
| 3 Calendar | medium | no | |
| 4 Finance visual | medium | no | new pure calculations, tested |
| 5a Akceptuj / Sporny | medium | no | existing endpoints |
| 5b Split | low–medium | no | verify first (works on web) |
| 5d Receipt photo/PDF | medium | no | verify first (works on web) |
| 5e Settle + 1-hour undo | **high** | **yes** | minimal diff, migration whitelist + rehearsal, race/invariant tests, AI REVIEW GATE (max 2 rounds), 2-person soak, integrity report, opt-in go-live |
| 5f Finance PDF export | medium | no | |
| 6 Registration & login | medium | no | visual only |
| 7 Child panel | medium | no | |
| 8 Small brand elements | low | email templates only after OK | iOS only |
| 9 Final review & TestFlight | low | no | Kinga tests live; PR to mobile release branch, never `main` |

Strictly sequential. Each stage branches from the latest rebrand/integration after the previous PR is merged. If the PR shows conflicts, Cursor merges rebrand/integration into the stage branch (never rebase shared branches) and re-runs all tests before Kinga looks again.
Kinga's SIMULATOR CHECK after every visible stage (C2). REVIEW GATE: 5e (app + backend), 6 only if beyond styling, SYNC with logic conflicts, release PR (C12). Effort: estimated by Cursor in Stage 0 (inventory.md).

---

## H. Next phase (not in this plan): Czat and Dokumenty

After Stage 9 the Czat (messaging) and Dokumenty (documents) tabs will be redesigned in look and function under a separate plan. Until then: only automatic theme changes; no layout/flow/logic changes in lib/features/messaging/**, lib/screens/messaging/**, lib/screens/documents/**, lib/screens/exports/** (except Stage 5f finance export). Czat and Dokumenty changes will also follow C1: mobile branches only, web untouched; keep shared widgets generic (message_compose_bar, message_* widgets, file download utils). Stage 0 inventories both tabs; Stage 9 lists what is still off-brand.
