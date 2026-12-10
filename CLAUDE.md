# Student Hub app

The native Android and iOS app for Student Hub, the customised Zammad helpdesk for LSST, UKBC and FSB students and
staff. Built with Flutter. The server is the separate `studenthub` repo (Rails + Vue 3); this app talks to it over
HTTP only. The build plan and its phases are in `docs/PLAN.md`.

## Brand (keep exactly as the web app has it)

- Application colour: admin-chosen setting `studenthub_app_color` (default navy `#14234b`), read from the server's
  `applicationConfig` GraphQL query at start-up. Never hard-code another accent.
- College colours: LSST `#ef4d5f`, UKBC `#3fb26a`, FSB `#5b8cf5` (the logo's, on the splash screen).
- A signed-in student's app colour is their college's, taken from the colleges' websites: UKBC green `#129546`,
  FSB dark blue `#1b354d`; LSST keeps the application colour. Sign-in and staff keep the application colour.
- Light palette from the web mobile app (`studenthub/app/frontend/apps/mobile/styles/studenthub-light.css`):
  page `#f4f5f8`, cards `#ffffff`, ink `#14234b`, lines `#d3d9e4`, dim text `#667085`.
- Font: Inter. Logos in `assets/branding/` are copied from the server repo unchanged.
- All colours live in `lib/core/theme/`; widgets read them from the theme, never as literals.

## Structure

- `lib/core/`: config, theme, network (Dio + cookie session, GraphQL), auth, router.
- `lib/features/<area>/`: `auth`, `student`, `agent`, `admin`, each with `data/` (API calls), `state/` (Riverpod
  providers) and `ui/` (screens and widgets).
- The signed-in user's role picks the shell: student (customer only), agent (`ticket.agent`), admin (`admin.*`).

## Talking to the server

- GraphQL at `/graphql` (no CSRF needed there) and REST at `/api/v1/...` with the session cookie and `X-CSRF-Token`
  from the last `CSRF-Token` response header.
- Student Hub endpoints: `/api/v1/studenthub/customer_tickets/...`, `/api/v1/studenthub/mobile_app/knowledge_base/...`.
- Server changes (push, OAuth tokens) are made in the `studenthub` repo under its own rules (its `CLAUDE.md`).

## Writing code

- Guard clauses and early returns; names from the domain (`ticket`, `article`, `approval`).
- Comments say why, not what. No dead code.
- Every feature comes with tests (`flutter test`); `flutter analyze` must stay clean.
- Text users see goes through the l10n files (`lib/l10n/`), not literals in widgets.
- Animations: short and purposeful (150–300 ms), respect "reduce motion".

## Commands

- `flutter pub get`, `flutter run`, `flutter test`, `flutter analyze`, `dart format .`
- Server: production `https://ticket.studenthub.ac` by default; another with `--dart-define=SERVER_URL=https://...`
