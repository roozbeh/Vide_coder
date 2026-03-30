# VidCoder

An AI-powered iOS app builder. Describe your app idea in plain English — get a complete SwiftUI app back.

## Repo Structure

```
Vide_coder/
├── ios/                     # SwiftUI iOS app (Xcode project)
│   ├── project.yml          # XcodeGen spec — run `xcodegen` to generate .xcodeproj
│   └── VidCoder/
│       ├── App/             # Entry point + root view
│       ├── Features/        # One folder per screen
│       │   ├── Build/       # Prompt input + idea templates
│       │   ├── Projects/    # Project list
│       │   ├── Preview/     # Preview / Code / Chat tabs
│       │   ├── Explore/     # Community gallery + remix
│       │   └── Settings/    # App settings
│       ├── Models/          # Project, ChatMessage, AppTemplate
│       ├── Services/        # APIService, ProjectStore, AppSettings
│       ├── Data/            # IdeaTemplates seed data
│       └── Extensions/      # Color+VidCoder, Date+Relative
├── backend/                 # Node.js API (Docker-ready)
│   ├── src/
│   │   ├── index.js         # Express server
│   │   ├── routes/
│   │   │   ├── generate.js  # POST /api/generate — AI app generation
│   │   │   └── iterate.js   # POST /api/iterate  — AI app iteration
│   │   └── middleware/
│   │       └── auth.js      # Optional bearer-token auth
│   ├── db/init.sql          # Postgres schema
│   ├── Dockerfile
│   └── .env.example
├── docker-compose.yml       # Full stack: API + Postgres
└── MARKET_ANALYSIS.md       # Competitor research + roadmap
```

---

## Quick Start

### 1. Backend (Docker)

```bash
# Copy and fill in your Anthropic API key
cp backend/.env.example backend/.env

# Start API + Postgres
docker compose up -d

# Verify
curl http://localhost:3000/health
```

### 2. iOS App (Xcode)

```bash
# Install XcodeGen (one-time)
brew install xcodegen

# Generate Xcode project
cd ios
xcodegen generate

# Open in Xcode
open VidCoder.xcodeproj
```

Then in Xcode:
- Select your simulator or device
- Press **⌘R** to run

> **Backend URL:** Go to Settings tab in the app and set the Backend URL to your server's address (default: `http://localhost:3000`).

---

## Deploying to a Cloud Server

The backend is a standard Docker container. Deploy to any VPS, EC2, Railway, Fly.io, etc.

```bash
# On your server
git clone <repo>
cp backend/.env.example backend/.env
# Edit backend/.env — set ANTHROPIC_API_KEY and API_SECRET

docker compose up -d
```

For production, also:
- Set `ALLOWED_ORIGIN` to your iOS app's bundle ID or specific origin
- Set `API_SECRET` to a random 32-char hex string
- Put Nginx in front for TLS (template commented out in docker-compose.yml)
- Restrict port 5432 in your firewall (don't expose Postgres publicly)

---

## API Reference

### `POST /api/generate`
Generate a new SwiftUI app from a text prompt.

**Request:**
```json
{ "prompt": "Build a daily habit tracker with streak counts" }
```

**Response:**
```json
{ "code": "import SwiftUI\n\n@main struct GeneratedApp: App { ... }" }
```

### `POST /api/iterate`
Update existing app code based on a chat message.

**Request:**
```json
{
  "currentCode": "import SwiftUI\n...",
  "message": "Add a dark mode toggle to the settings screen"
}
```

**Response:**
```json
{ "code": "import SwiftUI\n\n// updated code..." }
```

### `GET /health`
Returns `{ "status": "ok" }` — use for load balancer health checks.

---

## Key Design Decisions

### Apple Rule 2.5.2 Compliance
Apple blocked VibeCode and Replit in March 2026 for executing code inside the app. VidCoder avoids this entirely:
- Generated code previews open via **Expo Snack link in Safari** — no in-app code execution
- The app never runs user-generated code directly

### Swift/SwiftUI Output
Unlike VibeCode (React Native) and most competitors, VidCoder generates native **Swift + SwiftUI** code — the language Apple prefers and the format closest to what the App Store expects.

### Backend-Proxied AI
The Anthropic API key lives on the server, never in the iOS app bundle. This prevents key exposure and enables server-side rate limiting, usage tracking, and future billing.

---

## Roadmap

See `MARKET_ANALYSIS.md` for the full 3-phase differentiation plan.
