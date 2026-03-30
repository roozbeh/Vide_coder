# VibeCode Clone — Market Analysis & Build Plan

## 1. Target App: VibeCode (vibecodeapp.com)

VibeCode is an AI-powered mobile + web app builder that lets users describe their app idea in plain English and get a working React Native / Expo app in return. It runs on iOS and web.

### Core Features
| Feature | Description |
|---|---|
| AI Prompt → App | Describe your idea, get a working React Native app |
| Sandbox Terminal | Integrates Claude Code, GPT-4o Codex, Gemini CLI, Cursor Agent |
| QR Code Testing | Scan to instantly test app on real device |
| App Clips Sharing | Share app previews without App Store submission |
| App Store Publishing | Via Expo EAS build pipeline |
| Backend Integration | Supabase-style DB + auth, API connections |
| Image/Audio Generation | AI asset generation within the builder |
| SSH → Cursor Export | Export project to continue locally |
| Source Code Download | Full React Native source ownership |
| Version History | Iterate and roll back |

### Pricing
| Tier | Price | Credits | Key Features |
|---|---|---|---|
| Free | $0/mo | 0 credits | Sandbox, SSH, source download, App Clips |
| Plus | $20/mo | $60 credits (3×) | + App Store submission, priority support |
| Pro | $50/mo | $150 credits (3×) | Higher credit allowance |
| Max | $200/mo | $750 credits (3.75×) | Enterprise |

Credits = 1:1 with AI API costs (no markup). Credits roll over and never expire.

### Known Weaknesses (from user reviews)
- Buggy / crashes frequently during beta
- Preview failures are common
- AI output quality is inconsistent
- Steep learning curve for non-developers (still requires React Native knowledge)
- Expensive for power users who hit credit limits

---

## 2. Competitor Landscape

| App | Focus | Native iOS | AI-First | Code Export | Price/mo |
|---|---|---|---|---|---|
| **VibeCode** | Mobile + Web | ✅ React Native | ✅ Multi-agent | ✅ | $0–$200 |
| **Thunkable** | Mobile | ✅ | ✅ AI Draft | ❌ | $69+ |
| **Draftbit** | Mobile | ✅ React Native | Partial | ✅ | $29–$79 |
| **Adalo** | Mobile + Web | ✅ | ✅ Magic Start | ❌ | $36+ |
| **FlutterFlow** | Mobile | ✅ Flutter | ✅ | ✅ Flutter | $80+ |
| **Glide** | Web (PWA) | ❌ | ✅ | ❌ | $49+ |
| **Bubble** | Web + Mobile (beta) | Partial | ✅ | ❌ | $32+ |
| **Natively** | Mobile | ✅ React Native | ✅ | ✅ | $5+ |
| **Lovable / Bolt / v0** | Web only | ❌ | ✅ | ✅ | Varies |

---

## 3. Market Opportunity

- Low-code/no-code market: **$37B (2025) → $264B (2032)**, CAGR 32.2%
- 70% of new apps use AI coding tools by end of 2025; 90% by 2026
- 92% of US developers use AI tools daily
- **Most vibe coding tools (Bolt, Lovable, Cursor) are web-only** — native mobile is underserved

---

## 4. Key Market Gaps to Exploit

### Gap 1: The "Day 2" Problem
Most tools are great for generating an app but terrible for maintaining, debugging, and scaling it post-launch. Users get stuck after the initial prototype.

### Gap 2: Non-Developer UX
VibeCode and competitors still assume some developer knowledge (React Native, Expo, npm). A truly beginner-friendly experience that guides non-technical users through the entire journey doesn't exist.

### Gap 3: Templates & Idea Library
No competitor has a strong idea → template → customization pipeline. Users often don't know what to build or how to describe it.

### Gap 4: Collaboration
None of the mobile-first builders support real-time multi-user editing (like Figma for app building).

### Gap 5: Built-in Security Scanning
Only Lovable has mandatory pre-publish security scanning. This is a major enterprise differentiator.

### Gap 6: Affordable + Transparent Pricing
Credit-based systems confuse users. A flat-rate unlimited plan at a competitive price would win market share.

---

## 5. Our Build Plan

### Phase 1 — MVP Clone (Weeks 1–4)
Core VibeCode feature parity:
- [ ] Onboarding + idea input screen
- [ ] AI prompt → React Native code generation (via Claude API)
- [ ] In-app code preview / WebView
- [ ] Project management (list, rename, delete)
- [ ] Source code download
- [ ] QR share / App Clips preview
- [ ] User auth (Supabase)
- [ ] Credit/usage tracking

### Phase 2 — Differentiation (Weeks 5–10)
- [ ] **Idea Starter Library** — curated app templates by category (business, social, tools, games)
- [ ] **Guided Builder Mode** — step-by-step wizard for non-developers
- [ ] **"Fix It" AI** — one-tap AI debugging and error explanation
- [ ] **Iteration Chat** — conversational UI to refine the app (not just one-shot prompts)
- [ ] **Built-in Security Scan** — check generated code for OWASP top 10 before export

### Phase 3 — Growth Features (Weeks 11–20)
- [ ] **Community Gallery** — browse and remix apps others have built
- [ ] **Collaboration** — invite teammates to co-build
- [ ] **Backend Wizard** — visual DB schema + API builder (no Supabase account required)
- [ ] **App Store Pipeline** — guided EAS build + submission flow
- [ ] **Offline Mode** — local AI inference for privacy-sensitive users

---

## 6. Tech Stack

| Layer | Technology | Reason |
|---|---|---|
| App Framework | React Native + Expo | Same as VibeCode; best ecosystem for generated apps |
| Navigation | Expo Router | File-based, familiar to web devs |
| AI Engine | Claude API (claude-sonnet-4-6) | Best code generation quality |
| Backend | Supabase | Auth + Postgres + realtime + storage |
| Code Preview | react-native-webview + Snack SDK | Run generated code in sandboxed webview |
| Payments | RevenueCat | Cross-platform subscriptions |
| Analytics | PostHog | Privacy-friendly, self-hostable |
| Build/Deploy | Expo EAS | App Store + Play Store submission |

---

## 7. Differentiation Summary

> **"The app builder that doesn't leave you stranded."**

Unlike VibeCode which targets developers who want to move faster, we target **anyone with an idea** — including people who have never written a line of code — and guide them all the way from idea to live App Store listing, with AI assistance at every step, not just at generation time.

Key differentiators:
1. **Guided, not just prompted** — step-by-step wizard mode alongside raw prompting
2. **Iteration-first** — chat-based refinement, not one-shot generation
3. **Idea inspiration** — built-in template library to spark ideas
4. **Security-by-default** — automated vulnerability scanning before export
5. **Flat, transparent pricing** — no credit confusion
6. **Community** — share, discover, and remix apps
