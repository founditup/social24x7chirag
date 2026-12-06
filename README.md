<div align="center">
  <img src="assets/social24x7-logo.png" width="144" height="144" alt="Social 24x7 logo — 24-7 inside a lime chat bubble" />

  # Social 24x7

  **A cross-platform social super application for communication, communities, commerce, business workspaces, finance, games, and contextual assistance.**

  [![Expo](https://img.shields.io/badge/Expo-SDK%2057-000000?logo=expo&logoColor=white)](https://expo.dev/)
  [![React Native](https://img.shields.io/badge/React%20Native-0.86-20232A?logo=react&logoColor=61DAFB)](https://reactnative.dev/)
  [![TypeScript](https://img.shields.io/badge/TypeScript-6.0-3178C6?logo=typescript&logoColor=white)](https://www.typescriptlang.org/)
  [![Supabase](https://img.shields.io/badge/Supabase-Backend-3FCF8E?logo=supabase&logoColor=white)](https://supabase.com/)
  [![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20PWA-111111)](#platform-support)

  [Documentation](https://social24x7-docs.vercel.app) ·
  [API Explorer](https://social24x7-docs.vercel.app/api-reference) ·
  [Evidence Report](docs/evidence-report/index.html) ·
  [Expo Publishing Guide](docs/publishing-guide/index.html) ·
  [Report an issue](https://github.com/founditup/social24x7chirag/issues)
</div>

---

## Table of contents

- [Overview](#overview)
- [Project status](#project-status)
- [Feature map](#feature-map)
- [Application modes](#application-modes)
- [Architecture](#architecture)
- [Technology stack](#technology-stack)
- [Repository structure](#repository-structure)
- [Getting started](#getting-started)
- [Environment configuration](#environment-configuration)
- [Supabase backend](#supabase-backend)
- [Routes and navigation](#routes-and-navigation)
- [Development commands](#development-commands)
- [Testing](#testing)
- [Platform support](#platform-support)
- [Building and releasing](#building-and-releasing)
- [PWA deployment](#pwa-deployment)
- [Security model](#security-model)
- [Known limitations](#known-limitations)
- [Troubleshooting](#troubleshooting)
- [Release checklist](#release-checklist)
- [Contributing](#contributing)
- [Documentation](#documentation)
- [License](#license)

## Overview

Social 24x7 is an Expo Router application designed as a single mobile-first destination for everyday digital activity. The client targets Android, iOS, and the web from one TypeScript/React Native codebase. Supabase supplies authentication, PostgreSQL data, RPC functions, Realtime events, object storage, and server-side Edge Functions.

The repository currently contains:

- **52 Expo Router application routes** across authentication, tabs, commerce, business, finance, games, and utility experiences.
- **86 SQL migration files** for the supplied portion of the Supabase schema history.
- **Two Supabase Edge Functions** for AI assistant orchestration and business work identity activation.
- **Contract and logic tests** grouped by feature area.
- **PWA assets and Vercel configuration** for a browser-installable web build.
- **EAS build and update configuration** for Android preview APKs and production releases.
- **Detailed QA and implementation guides** under [`docs/`](docs/).

> [!IMPORTANT]
> This repository represents a broad product implementation and testable preview, not an assertion that every displayed workflow is ready for regulated or production use. Some modules have local/demo fallback behavior, some integrations require a deployed Supabase foundation schema, and several sensitive workflows need additional operational and compliance validation. Read [Known limitations](#known-limitations) before release.

## Project status

| Area | Status | Notes |
| --- | --- | --- |
| Android | Preview-ready | Local native build and EAS internal APK profile are configured |
| iOS | Source-ready | Requires Apple Developer signing, provisioning, and a full Xcode environment |
| Web/PWA | Exportable | Expo web export, manifest, service worker, icons, and Vercel SPA routing are included |
| Authentication | Implemented | Supabase email/password and session-driven routing contracts |
| Personal chat | Implemented | Conversations, messages, reactions, media, retry behavior, and Realtime updates |
| Browser calling | Implemented with constraints | Browser WebRTC adapter and Supabase Realtime signaling |
| Native calling | Incomplete | Native permission, audio routing, interruption, and background-call behavior need dedicated work |
| Social feed | Implemented | Posts, stories, profiles, engagement, discovery, and notifications |
| Commerce | Broad implementation | Buyer, creator, seller, checkout, order, return, storefront, and affiliate flows |
| Business workspace | Implemented with approval model | Separate work identity, activation, directory, chat, assignment, and team administration |
| Wallet and rewards | Implemented with test contracts | Server-authoritative reward accounting; financial modules require production validation |
| Games | Implemented | Local games and Supabase-backed multiplayer/coin contracts |
| AI assistant | Implemented with confirmation gates | Edge Function workflow for context, actions, schedules, edits, and cancellations |
| Push notifications | Not configured | Current notifications are primarily in-app/database/Realtime-driven |

## Feature map

### Identity and profiles

- Email/password sign-up and sign-in
- Session restoration and protected navigation
- Personal profiles and public social profiles
- Account settings and preferences
- Profile QR code generation and sharing
- Separate business employee/work identities
- Business activation codes and owner approval states

### Chat, messaging, and calls

- Conversation list and direct chat
- Message send, retry, editing, deletion, and status behavior
- Text, image, video, document, location, and contact-oriented message utilities
- Message reactions and chat details
- Safe-link rendering and external URL handling
- Document scanner workflow
- Commerce-aware buyer/creator/seller conversations
- Business conversation assignment events
- Browser WebRTC call lifecycle
- Supabase Realtime broadcast signaling
- Optional legacy Socket.IO signaling fallback

### Social and discovery

- Social feed and post engagement
- Stories and story viewers
- Public profiles and profile navigation
- Nearby people and location-aware discovery
- Anonymous chat
- Missing-person records and photo workflows
- Notes and tasks
- Food/community discovery
- Charity and community service experiences
- Support and feedback submission

### Commerce

- Shop discovery and filters
- Product and storefront routes
- Cart and wishlist
- Checkout recovery and success states
- Buyer orders and order details
- Creator onboarding and creator center
- Seller onboarding and Seller Studio
- Catalog and product management
- Seller order and return filters
- Affiliate contracts and attribution-oriented flows
- Commerce-specific chats
- Admin commerce route

### Business workspace

- Business login and activation
- Work identity separation from personal identity
- Business directory
- Workspace conversations
- Team membership and role controls
- Conversation assignment and audit events
- Activation claim and completion functions
- Realtime revocation and membership refresh behavior

### Wallet, finance, and rewards

- Reward balances and ledger-style accounting
- Server-authoritative reward mutations
- Realtime balance refresh
- Expense tracking
- Bill splitting
- Chit-fund UI and repository layer
- Q&A/community finance route
- Charity-oriented workflows

### Games

- Game catalog and room routes
- Multiplayer room and member state
- Moves, matches, points, and statistics
- Local board/game logic
- Atomic mined-coin admission contracts
- Realtime game table support

### Contextual assistant

- Assistant threads and entries
- Bounded accepted-contact conversation context
- Bootstrap and command operations
- Confirmation-gated actions
- Edit and cancel flows
- Scheduled actions
- Pending-intent resolution
- Per-thread rate limiting
- Provider abstraction and failure recovery

## Application modes

Social 24x7 exposes different experiences without maintaining separate applications:

| Mode | Primary purpose | Main boundaries |
| --- | --- | --- |
| Personal | Chat, social, discovery, wallet, games, shopping | Authenticated personal user and user-owned data |
| Creator | Publish, earn, manage creator commerce | Creator onboarding and creator access state |
| Seller | Storefront, catalog, orders, returns, analytics | Seller onboarding and storefront/team permissions |
| Business work | Internal directory and assigned conversations | Isolated work identity and membership approval |
| Admin | Commerce and operational administration | Explicit admin authorization must be enforced server-side |

Client-side route guards improve navigation, but they are not the authorization boundary. PostgreSQL grants, Row Level Security, Storage policies, and function-level checks must protect every backend operation.

## Architecture

```mermaid
flowchart TB
  subgraph Clients[Client platforms]
    Android[Android app]
    IOS[iOS app]
    Web[Web / PWA]
  end

  Router[Expo Router]
  UI[Feature screens and contexts]
  Repositories[Typed repositories]
  Local[AsyncStorage / local fallback]

  subgraph Supabase[Supabase project]
    Auth[Auth]
    Data[PostgreSQL + PostgREST]
    RPC[PostgreSQL RPC functions]
    Realtime[Realtime]
    Storage[Storage]
    Edge[Edge Functions]
    RLS[RLS and authorization policies]
  end

  Android --> Router
  IOS --> Router
  Web --> Router
  Router --> UI
  UI --> Repositories
  Repositories --> Local
  Repositories --> Auth
  Repositories --> Data
  Repositories --> RPC
  Repositories --> Realtime
  Repositories --> Storage
  Repositories --> Edge
  RLS --> Data
  RLS --> Storage
  RLS --> RPC
```

### Client layers

1. **Routes** — files in `app/` map URLs and native navigation entries to feature screens.
2. **Feature screens** — user-facing state, interactions, and platform presentation under `src/features/`.
3. **Contexts/providers** — authentication, calling, commerce access, and shared application state.
4. **Repositories** — Supabase queries, RPC calls, Realtime subscriptions, Storage transfers, and local fallbacks.
5. **Contracts and utilities** — validation, parsing, state machines, calculations, and tests.

### Backend layers

1. **Supabase Auth** manages identities and sessions.
2. **PostgreSQL** stores product data and supplies transactional operations.
3. **PostgREST Data API** exposes permitted tables and views.
4. **RPC functions** implement atomic or permission-sensitive actions.
5. **Realtime** distributes database changes and broadcast call signaling.
6. **Storage** manages profile, chat, product, shop, creator, and missing-person media.
7. **Edge Functions** handle trusted server-side workflows and provider integration.
8. **RLS and policies** enforce row and object ownership at the backend boundary.

## Technology stack

| Layer | Technology |
| --- | --- |
| Application framework | Expo SDK 57 |
| UI runtime | React 19.2 and React Native 0.86 |
| Navigation | Expo Router 57 |
| Language | TypeScript 6 |
| Web rendering | React DOM and React Native Web |
| Backend client | `@supabase/supabase-js` 2.x |
| Server state | TanStack React Query |
| Local persistence | AsyncStorage |
| Media/device APIs | Expo Camera, Image Picker, File System, Contacts, Location, Video |
| Charts | Recharts with platform-specific analytics components |
| Realtime/signaling | Supabase Realtime and optional Socket.IO client |
| QR codes | `react-native-qrcode-svg` |
| Icons | Lucide React Native |
| Native/web builds | Expo CLI, EAS Build, EAS Update, Vercel |
| Backend platform | Supabase Auth, PostgreSQL, Realtime, Storage, Edge Functions |

## Repository structure

```text
social24x7chirag/
├── app/                         # Expo Router routes and layouts
│   ├── (auth)/                  # Authentication route group
│   ├── (tabs)/                  # Primary personal-mode tabs
│   ├── (creator-commerce)/      # Creator-commerce route group
│   ├── business-chat/           # Business chat routes
│   ├── checkout/                # Checkout and success routes
│   ├── games/                   # Game catalog and game room routes
│   ├── seller/                  # Seller routes
│   └── store/                   # Storefront and product routes
├── src/
│   ├── components/              # Shared visual components
│   ├── contexts/                # App-wide providers and state
│   ├── features/                # Feature modules, repositories, utilities, and tests
│   ├── lib/                     # Shared clients and platform helpers
│   └── theme/                   # Design tokens and shared presentation
├── supabase/
│   ├── functions/               # Deno Edge Functions
│   └── migrations/              # Incremental SQL migration history
├── scripts/                     # Engineering and end-to-end utilities
├── public/                      # PWA manifest, service worker, and web icons
├── assets/                      # Expo and application media assets
├── docs/                        # QA manuals, technical plans, and implementation notes
├── app.json                     # Expo application configuration
├── eas.json                     # EAS build/update profiles
├── vercel.json                  # PWA hosting, headers, and SPA fallback
├── package.json                 # Dependencies and scripts
└── tsconfig.json                # TypeScript configuration
```

## Getting started

### Prerequisites

- Node.js compatible with Expo SDK 57
- npm
- Git
- A Supabase project containing the required schema, policies, buckets, and functions
- Android Studio, Android SDK, and JDK 17 for local Android native builds
- macOS, full Xcode, CocoaPods, and signing access for local iOS builds
- Expo/EAS access for cloud builds and over-the-air updates
- Supabase CLI 3.x for the commands shown below

### Clone and install

```bash
git clone https://github.com/founditup/social24x7chirag.git
cd social24x7chirag
npm ci
```

### Configure the environment

```bash
cp .env.example .env.local
```

Fill in the public client configuration described in [Environment configuration](#environment-configuration).

### Start the application

```bash
npm start
```

Expo will display options for Android, iOS, and web. You can also start a target directly:

```bash
npm run android
npm run ios
npm run web
```

> [!NOTE]
> `npm run android` and `npm run ios` use `expo run:*` and therefore build native projects. Use Expo Go only when the active dependency and native-module set is compatible with Expo Go. A distributable client APK should be built with the EAS preview profile or as a native release artifact.

## Environment configuration

The client reads variables prefixed with `EXPO_PUBLIC_`. These values are bundled into the application and must never contain privileged secrets.

```dotenv
EXPO_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY=sb_publishable_xxx

# Optional STUN servers for browser WebRTC calls
EXPO_PUBLIC_STUN_URLS=stun:stun.l.google.com:19302,stun:stun1.l.google.com:19302

# Optional legacy Socket.IO signaling fallback
EXPO_PUBLIC_SIGNALING_URL=https://signal.example.com
```

### Environment rules

- Use the Supabase **publishable key** in the application.
- Never place a secret key or `service_role` key in `EXPO_PUBLIC_*`, `app.json`, `eas.json`, JavaScript, or a committed environment file.
- Keep `.env.local` untracked.
- Store Edge Function secrets with Supabase secret management.
- Store production EAS variables in the selected EAS environment where possible.
- Rotate any token pasted into chat, tickets, screenshots, or build logs.

## Supabase backend

### Important migration-history note

The `supabase/migrations/` directory contains **86 incremental migrations**, but it should not automatically be assumed to be a complete blank-database bootstrap. Several foundation objects referenced by the application may predate the supplied migration snapshot. Before creating a new environment:

1. Compare the migrations with the deployed schema.
2. Confirm foundation tables such as profiles, conversations, messages, posts, storefronts, products, and orders exist.
3. Confirm grants and Data API exposure separately from RLS.
4. Confirm every exposed table has RLS enabled and appropriate policies.
5. Confirm Storage buckets and policies exist.
6. Confirm required Realtime publications are enabled.
7. Apply changes first to a disposable or staging project.

### Link the project

Supabase CLI v3 targets the local stack by default. Hosted changes require an explicit remote target and confirmation.

```bash
npx supabase@3.1.0 login
npx supabase@3.1.0 link your-project-ref
```

### Review and apply migrations

Always dry-run remote changes first:

```bash
npx supabase@3.1.0 db push --remote=your-project-ref --dry-run
```

After reviewing the plan:

```bash
npx supabase@3.1.0 db push --remote=your-project-ref --yes
```

Do not run unreviewed production migrations ad hoc. Back up important data and establish a forward-fix plan before applying schema changes.

### Edge Functions

| Function | Purpose | Gateway authentication |
| --- | --- | --- |
| `ai-assistant` | Contextual assistant state, commands, confirmations, edits, scheduling, and cancellation | JWT required |
| `business-work-auth` | Pre-auth business work identity activation and completion | Deployed with gateway JWT verification disabled; function validates activation data internally |

Deploy the assistant:

```bash
npx supabase@3.1.0 functions deploy ai-assistant --remote=your-project-ref
```

Deploy business activation:

```bash
npx supabase@3.1.0 functions deploy business-work-auth \
  --remote=your-project-ref \
  --no-verify-jwt
```

Because `business-work-auth` is intentionally reachable before a user has a session, production deployment should add rate limiting, abuse monitoring, and a CAPTCHA or equivalent challenge at the public edge.

### Storage

Migration evidence explicitly creates or configures these application buckets:

- `chat-media`
- `creator-commerce-private`
- `missing-person-photos`
- `product-media`
- `profile-media`
- `shop-media`

The client also references `social-posts` and `social-stories`; verify that these buckets and their policies exist in the target project.

Storage policies must match the data model. Replacing an object through an upsert requires the caller to satisfy `INSERT`, `SELECT`, and `UPDATE` access, not only `INSERT`.

### Realtime

The migration history explicitly adds the following tables to the Realtime publication:

- `business_conversation_assignment_events`
- `business_conversation_assignments`
- `chat_notifications`
- `game_matches`
- `game_moves`
- `game_point_accounts`
- `game_room_members`
- `game_rooms`
- `game_statistics`
- `message_reactions`
- `storefront_team_audit_events`
- `storefront_team_memberships`

Other foundation tables may also be subscribed to by the client and should be checked in the deployed project.

Browser call signaling uses a Supabase Realtime broadcast channel shaped as:

```text
social24-calls:{recipientUserId}
```

with the broadcast event:

```text
call-signal
```

The adapter supports offer, ringing, answer, ICE candidate, renegotiation, media-state, and hangup signals.

### Data API and RPCs

Supabase exposes permitted schema objects through PostgREST:

```text
GET    /rest/v1/{table}
POST   /rest/v1/{table}
PATCH  /rest/v1/{table}
DELETE /rest/v1/{table}
POST   /rest/v1/rpc/{function}
```

The complete source-derived API catalog contains 270 paths. Browse it in the [interactive API explorer](https://social24x7-docs.vercel.app/api-reference).

A path appearing in generated documentation does not guarantee it is callable in a particular environment. Availability depends on the deployed object, exposed schemas, grants, RLS, function permissions, and function-internal authorization.

## Routes and navigation

### Primary tabs

| Route | Experience |
| --- | --- |
| `/` | Home/dashboard |
| `/chats` | Conversation list |
| `/discover` | Discovery and community services |
| `/social` | Social feed |
| `/shop` | Commerce discovery |
| `/wallet` | Wallet and rewards |
| `/profile` | Profile and account entry points |

### Major standalone routes

| Area | Routes |
| --- | --- |
| Authentication | `/login`, `/signup`, `/auth/login`, `/auth/signup` |
| Assistant | `/assistant` |
| Personal chat | `/chat-details/[id]` |
| Business | `/business-login`, `/business-activate`, `/business-directory`, `/business-workspace`, `/business-chat/[id]` |
| Commerce | `/cart`, `/wishlist`, `/orders`, `/checkout`, `/checkout/success` |
| Storefront | `/store/[slug]`, `/store/[slug]/product/[productSlug]` |
| Creator/seller | `/commerce/*`, `/seller`, `/seller/creator-chat/[id]`, `/creator-chat/[id]` |
| Games | `/games`, `/games/[id]` |
| Finance | `/expenses`, `/bill-split`, `/chit-fund`, `/qa-community` |
| Discovery | `/nearby-people`, `/anonymous-chat`, `/missing-persons`, `/notes-tasks`, `/food`, `/charity` |
| Profile/settings | `/account-settings`, `/profile-qr`, `/social-profile`, `/support-feedback` |

See the [generated route catalog](https://social24x7-docs.vercel.app/reference/routes) for every route and source file.

## Development commands

| Command | Purpose |
| --- | --- |
| `npm start` | Start the Expo development server |
| `npm run android` | Generate/build/run the Android native app |
| `npm run ios` | Generate/build/run the iOS native app |
| `npm run web` | Start the web development server |
| `npm run build:web` | Export the production web/PWA bundle to `dist/` |
| `npx tsc --noEmit` | Run TypeScript checking without output |
| `npx expo-doctor` | Check Expo dependency and project compatibility |

## Testing

Tests use Node's built-in test runner with TypeScript type stripping. The repository groups them by product area so failures are easier to isolate.

| Command | Coverage |
| --- | --- |
| `npm run test:auth` | Validation, routing, and phone authentication contracts |
| `npm run test:chat` | Chat contracts, details, media, scanner, call lifecycle, and WebRTC adapter |
| `npm run test:games` | Game logic and coin contracts |
| `npm run test:creator-commerce` | Lifecycle, onboarding, migration, and creator-center contracts |
| `npm run test:checkout` | Checkout recovery and shop filters |
| `npm run test:seller-studio` | Navigation, affiliate, order, and return contracts |
| `npm run test:team` | Team rules, team contracts, and business authentication |
| `npm run test:nearby` | Nearby profile contracts |
| `npm run test:social-wallet` | Social, notifications, profile, reward math, and reward repository |
| `npm run test:assistant` | Assistant core and contract behavior |
| `npm run test:assistant:e2e` | Assistant fake-provider end-to-end flow |
| `npm run test:assistant:e2e:live` | Live provider end-to-end flow; requires configured server environment |

### Recommended verification sequence

```bash
npm ci
npx tsc --noEmit
npx expo-doctor
npm run test:auth
npm run test:chat
npm run test:games
npm run test:creator-commerce
npm run test:checkout
npm run test:seller-studio
npm run test:team
npm run test:nearby
npm run test:social-wallet
npm run test:assistant
npm run build:web
```

After automated checks, test at least one positive and one negative authorization path per role against the intended Supabase environment.

## Platform support

### Android

- Package: `com.social24x7.app`
- Portrait-first orientation
- Adaptive icons included
- Microphone permission declared for call behavior
- Local native builds supported through Expo prebuild/run
- EAS preview profile produces an installable APK

### iOS

- Bundle identifier: `com.social24x7.app`
- iPhone and iPad support enabled
- Requires Apple signing and distribution configuration
- Native permissions must be tested on real devices

### Web/PWA

- Expo web output mode: single-page application
- Web manifest and install icons included under `public/`
- Service worker included
- SPA fallback configured for Vercel
- Security and Permissions Policy headers configured
- Camera, microphone, geolocation, and display-capture permissions restricted to the same origin

### Platform-specific behavior

- Seller analytics uses platform-specific chart components.
- Browser calls use the WebRTC adapter; native call parity is not complete.
- Browser/PWA permission prompts differ from native permission flows.
- Features relying on contacts, camera, filesystem, or location require device capability and runtime permission handling.

## Building and releasing

### Android local release

```bash
npx expo prebuild --platform android
cd android
./gradlew app:assembleRelease
```

The unsigned or locally signed artifact location depends on the Gradle build variant and signing configuration. Do not distribute a debug APK as a client acceptance artifact because it may depend on Metro and development settings.

### Android EAS preview APK

The `preview` profile is configured for internal distribution and `android.buildType: apk`:

```bash
npx eas-cli build --platform android --profile preview
```

### Production build

```bash
npx eas-cli build --platform android --profile production
npx eas-cli build --platform ios --profile production
```

Production Android commonly uses an AAB for Play Store delivery. Production iOS requires Apple credentials and a valid distribution path.

### EAS Update

```bash
npx eas-cli update \
  --branch preview \
  --environment preview \
  --platform all \
  --message "Describe the change"
```

The application uses an app-version runtime policy. JavaScript/assets updates must be compatible with the installed native runtime. Native dependency or native configuration changes require a new binary build.

## PWA deployment

### Build locally

```bash
npm ci
npm run build:web
```

The static export is written to `dist/`.

### Deploy to Vercel

The included [`vercel.json`](vercel.json) defines the build command, output directory, cache behavior, security headers, and SPA rewrite:

```bash
npx vercel
npx vercel --prod
```

Set the Supabase public variables in the Vercel project environment before building. Do not add server secrets as public variables.

### PWA verification

After deployment, verify:

- The site is served over HTTPS.
- `manifest.json` loads successfully.
- `sw.js` is not permanently cached and updates correctly.
- Install prompts work on supported browsers.
- Direct navigation to nested routes returns `index.html`.
- Offline and reconnect behavior is understandable.
- Camera, microphone, location, and clipboard permissions behave correctly.
- Social preview and SEO metadata match the intended public pages.

## Security model

### Core rules

1. The frontend publishable key is public by design; it does not replace RLS.
2. Never ship a Supabase secret/service-role key in the application bundle.
3. Enable RLS on every table in an exposed schema.
4. Use ownership, membership, or role predicates in policies—`TO authenticated` alone is not authorization.
5. UPDATE policies should normally define both `USING` and `WITH CHECK`.
6. Treat `SECURITY DEFINER` functions as privileged code and restrict execution explicitly.
7. Do not authorize from user-editable `user_metadata`; use server-controlled app metadata or database state.
8. Treat client route guards as UX, not security.
9. Keep sensitive Storage objects private and use policy-controlled or signed access.
10. Rate-limit public pre-auth endpoints and monitor abuse.

### Sensitive product areas

The following areas require additional privacy, safety, retention, and abuse-response review before a public production launch:

- Nearby people and location data
- Contacts and contact sharing
- Missing-person records and images
- Anonymous chat
- Business employee identities
- Financial and reward ledgers
- Charity and community transactions
- User-generated media and external links
- Assistant context and scheduled actions

### Operational security

- Use scoped Supabase personal access tokens for CI and administration.
- Keep JWT expiry appropriate for the sensitivity of operations.
- Remember that deleting a user does not automatically invalidate every existing access token.
- Review Supabase Database and Security Advisors before releases.
- Collect correlated request/function/database logs for incident investigation.
- Establish backup, restore, migration, and credential-rotation procedures.

## Known limitations

- The supplied migration history is incremental and may not bootstrap all foundation objects on a blank project.
- Client references to `social-posts` and `social-stories` do not have matching bucket-creation migrations in the supplied history.
- Some routes sit outside the main protected-stack declarations and need an explicit access-control review.
- Browser WebRTC exists, but equivalent native calling behavior is not established.
- Push notification delivery is not configured as a complete native push stack.
- Seller Central is web-oriented; native seller analytics/navigation coverage is incomplete.
- Local/demo fallbacks can make a feature appear available without proving its deployed backend is configured.
- Financial, charity, chit-fund, bill-split, and reward experiences require reconciliation and compliance validation before processing real value.
- Several modules include roadmap or “coming soon” behavior.
- Production telemetry, alerting, and CI/CD are not fully represented in this snapshot.
- Edge Function CORS is permissive and should be narrowed where the deployment model allows it.
- The `business-work-auth` pre-auth function needs production-grade abuse prevention.

See the expanded [known limitations documentation](https://social24x7-docs.vercel.app/reference/known-limitations).

## Troubleshooting

### The application starts but backend data is empty

Check:

1. `EXPO_PUBLIC_SUPABASE_URL` and the publishable key are loaded.
2. The expected tables/views exist in the deployed project.
3. The schema is exposed through the Data API.
4. The caller role has table grants.
5. RLS permits the current user and row.
6. The repository is not showing a local fallback instead of a remote result.

### Updates return zero rows without an error

In PostgreSQL RLS, an UPDATE also requires the row to be visible through a SELECT policy. Review the SELECT policy plus the UPDATE policy's `USING` and `WITH CHECK` expressions.

### Storage upload works but replacement fails

Storage upsert/replacement requires policies compatible with INSERT, SELECT, and UPDATE. Verify the object path ownership rules for all three operations.

### Realtime events do not arrive

Check:

- The table is included in the Realtime publication.
- The event matches the subscription filter.
- RLS allows the subscribed rows.
- The access token is current.
- Reconnect and channel cleanup logic is working.
- The browser/device is not suspended or offline.

### Calls fail across different networks

Public STUN servers are not sufficient for every NAT/firewall combination. Reliable production calls require a TURN service with short-lived credentials issued by a trusted backend.

### Android build fails

```bash
npx expo-doctor
npx expo prebuild --clean --platform android
cd android
./gradlew clean
./gradlew app:assembleDebug
```

Review JDK 17, Android SDK paths, accepted licenses, Gradle output, and Expo package compatibility before modifying native files manually.

### Web routes return 404 after deployment

Confirm the host rewrites non-asset routes to `index.html`. The repository's Vercel configuration already includes an SPA rewrite.

### Edge Function returns 401/403

- For `ai-assistant`, send a current user bearer token.
- Confirm the user can access the requested thread/conversation.
- Confirm the Supabase project URL and public/server secrets are configured in the function environment.
- For business activation, confirm the function was intentionally deployed with `--no-verify-jwt` and that its internal activation validation is working.

## Release checklist

### Code and dependencies

- [ ] Clean `npm ci` succeeds from the committed lockfile
- [ ] TypeScript check passes
- [ ] Expo Doctor issues are reviewed and resolved or accepted explicitly
- [ ] All relevant contract tests pass
- [ ] Dependency and source audits are reviewed

### Backend

- [ ] Migration dry-run reviewed against the target project
- [ ] RLS tested with positive and negative cases for every role
- [ ] Function execution permissions reviewed
- [ ] Storage buckets and policies verified
- [ ] Realtime publications and reconnect behavior tested
- [ ] Edge Function secrets configured
- [ ] Database/Security Advisors reviewed
- [ ] Backup and restore path confirmed

### Application

- [ ] Authentication and session restoration tested
- [ ] Chat send/retry/media/reaction flows tested
- [ ] Social posting and engagement tested
- [ ] Commerce purchase/order/return flows tested
- [ ] Creator, seller, business, and admin role boundaries tested
- [ ] Wallet and reward calculations verified
- [ ] Android real-device smoke test completed
- [ ] iOS real-device smoke test completed
- [ ] PWA installation and direct-route navigation tested

### Distribution

- [ ] Correct application version and runtime version recorded
- [ ] Android/iOS signing identities verified
- [ ] Environment variables checked for the selected EAS/Vercel environment
- [ ] Artifact checksums recorded
- [ ] Release notes written
- [ ] Rollback/forward-fix owner identified
- [ ] Monitoring and incident ownership confirmed

## Contributing

1. Create a feature branch from `main`.
2. Keep changes scoped to one feature or concern.
3. Preserve platform-specific files when native and web behavior differ.
4. Add or update contract tests for business rules and repository behavior.
5. Never weaken RLS or add `SECURITY DEFINER` only to bypass a permission failure.
6. Run the relevant test groups, TypeScript check, Expo Doctor, and web export.
7. Document environment, schema, permission, and deployment changes.
8. Open a pull request describing user impact, verification, limitations, and rollback strategy.

### Commit guidance

Use clear, outcome-oriented commit messages:

```text
feat(chat): add recoverable media retry state
fix(team): enforce owner approval before activation
test(wallet): cover duplicate reward settlement
docs(release): document preview APK workflow
```

## Documentation

### Online handbook

- [Documentation home](https://social24x7-docs.vercel.app)
- [Architecture](https://social24x7-docs.vercel.app/guide/architecture)
- [Feature overview](https://social24x7-docs.vercel.app/features/overview)
- [API overview](https://social24x7-docs.vercel.app/api/overview)
- [Interactive OpenAPI explorer](https://social24x7-docs.vercel.app/api-reference)
- [Data model](https://social24x7-docs.vercel.app/data/model)
- [Authorization and RLS](https://social24x7-docs.vercel.app/security/authorization)
- [Build and release](https://social24x7-docs.vercel.app/operations/build-release)
- [Troubleshooting](https://social24x7-docs.vercel.app/operations/troubleshooting)

### Repository manuals

The [`docs/`](docs/) directory contains detailed creator-commerce implementation, test, retest, and client-facing guides as well as complete demonstration testing material.

Notable entry points:

- [`docs/social24x7-complete-demo-testing-guide.md`](docs/social24x7-complete-demo-testing-guide.md)
- [`docs/business-chat-commerce-final-manual-test.md`](docs/business-chat-commerce-final-manual-test.md)
- [`docs/creator-commerce-developer-learning-guide.md`](docs/creator-commerce-developer-learning-guide.md)
- [`docs/creator-commerce-client-end-to-end-manual.md`](docs/creator-commerce-client-end-to-end-manual.md)
- [`docs/chat-retry-qa.md`](docs/chat-retry-qa.md)

## License

See [`LICENSE`](LICENSE) for the license text included in this repository. Review ownership and third-party asset/dependency obligations before redistributing or commercially licensing the complete application.

---

<div align="center">
  <strong>Social 24x7</strong><br />
  One application for communication, community, commerce, work, and everyday digital life.
</div>
