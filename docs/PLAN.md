# Student Hub app: plan

One Flutter app for Android and iOS. After sign-in the user's permissions pick the shell:
student (customer only), agent (`ticket.agent`), admin (agent shell plus an Admin tab for `admin.*`).

## Stack

| Need | Choice |
|---|---|
| State | Riverpod |
| Navigation | go_router (one route tree per role shell) |
| HTTP | Dio + cookie_jar (session cookie, `X-CSRF-Token`) |
| GraphQL (agent side) | Dio POST to `/graphql` first; typed codegen (ferry / graphql_codegen) from `graphql_introspection.json` once the agent screens start |
| Live updates | ActionCable over WebSocket (`/cable`) with the session cookie |
| Secure storage | flutter_secure_storage (session cookie, server URL) |
| Animations | Flutter's implicit animations, Hero, flutter_animate |
| Push | firebase_messaging (needs server work, Phase 4) |
| Microsoft 365 sign-in | Phase 1: in-app web view to `/auth/microsoft_office365`, keep the session cookie. Later: OAuth2 + PKCE through Doorkeeper |
| iOS builds from Windows | Codemagic |

## Phases

### 0. Foundation (now)
Brand theme (application colour from the server, college colours, Inter), splash and app icon, server address,
cookie session, GraphQL `login` / `session` / `applicationConfig`, role-based shells, sign-in screen.

### 1. Student
| Screen | Server |
|---|---|
| Sign-in (Microsoft, or Admin / local login) | GraphQL `login`, `/auth/microsoft_office365` |
| Home: greeting, latest ticket with its stages, popular answers, quick links | `GET /api/v1/studenthub/customer_tickets/latest`, knowledge base endpoints |
| Tickets: search, sort by latest change or state, 50 per page | `GET /api/v1/studenthub/customer_tickets?page=N` |
| Ticket chat, reply, reopen, close, "Did this solve your problem?", rating | `GET …/customer_tickets/:id`, `POST …/:id/reply`, `/reopen`, `/close`, `/rating` |
| New request chat: sub-category search, campus, request-form questions, photos | `ticket_wizard_metadata`, `request_forms/applicable`, GraphQL `ticketCreate`, upload cache |
| Help articles: topics, answer, search, was this helpful | `GET /api/v1/studenthub/mobile_app/knowledge_base/...`, `PUT …/answers/:id/feedback` |
| Notifications, account | GraphQL online notifications, user / avatar |

### 2. Agent
Overviews with counts, ticket list, ticket view (articles, internal notes, attachments), reply and note, state,
priority, owner, group, assign to others, tags, mentions, approvals, checklists, search, notifications, online
status. Zammad's GraphQL (the same operations the web mobile app's staff screens use).

### 3. Admin
Native: users (create, edit, unlock, reset password), sign-in protection (blocked addresses, unblock), agents online,
auto assignment, approvals, dashboard and report figures. Everything else in `/manage`: "Open in Student Hub web".

### 4. Server work (studenthub repo, needs approval there)
1. Push: device-token endpoint and table, send on each online notification (FCM covers iOS through APNs).
2. OAuth2 + PKCE app for the mobile client (Doorkeeper), and token auth on ActionCable.
3. `apple-app-site-association` and `assetlinks.json` so ticket links in emails open the app.

## Accounts needed
Apple Developer ($99 a year), Google Play ($25 once), Firebase project, Codemagic (iOS builds).
