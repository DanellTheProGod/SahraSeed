# SahraSeed

**Team Aethera** · Danell Koshy Gijo (Leader) & Habel Jacob Gijo  
**Tatweer Hackathon — Track 2: Community (Liwa, Al Dhafra, UAE)**

- **Live Web Sanctuary (GitHub Pages):** https://danelltheprogod.github.io/SahraSeed/prototype/
- **Repository:** https://github.com/DanellTheProGod/SahraSeed
- **iOS Mobile Project:** `ios/SahraSeed.xcodeproj`
- **iOS App Demo Video:** https://drive.google.com/file/d/1FVc6UXfJu0fwr6sVexaTj8PHI_c5wHAD/view?usp=sharing

## Overview

SahraSeed is a dual-platform sustainability and community experience designed around **Liwa Oasis** and **Tal Moreeb** in Al Dhafra. It pairs a Three.js 3D web sanctuary with a native SwiftUI/RealityKit iOS app so visitors and local guides can turn desert cleanup into soil restoration, upcycled crafts, cross-language conversation, and native tree stewardship.

## Repository Layout

- `prototype/index.html` — Final 3D web sanctuary (Gold-channel intro, auth/role setup, 5-stage 3D tree progression, 7-tab dock, beacons, Voice/TTS translator, and local persistence).
- `ios/` — Native iOS SwiftUI/RealityKit project (`SahraSeed.xcodeproj`) synced from the team's Xcode workspace.
- `docs/milestone-3-testing.md` — External community testing log and takeaways.

## Features Implemented & Updated

### 1. Opening Channel Intro & Dual-Role Onboarding
- **Animated Gold Intro:** Stroke-drawn `SAHRASEED` wordmark, emblem, dune filaments, and dust motes before entering the sanctuary, with a **Skip** control and replay support.
- **Visitor & Local Guide Accounts:** Sign-up and sign-in flow (`Visitor` and `Local Guide` roles) with display name, area, bio, shareable items, and `localStorage` persistence.
- **Guided 7-Page Tour:** Step-by-step walkthrough covering Map, Feed, Online, Whispers, AI, Satchel, and Voice.

### 2. Center-Stage 3D Liwa Tree & 5-Stage Progression
- **Stage 1 — Seed (Soil Lock):** Starts as a bare seed with no soil; entering valid polymer/plastic types (PET, HDPE, LDPE, PP, bottles, bags, caps) unlocks soil and advances to Stage 2 (+15 Seeds).
- **Stage 2 — Sprout:** Logs Liwa cultural identities and hidden gems experienced (+15 Seeds).
- **Stage 3 — Plant:** Records community and local exchanges with privacy checks blocking personal contact details (+20 Seeds).
- **Stage 4 — Little Tree:** Tracks designated planting zones and botanical traits (leaves, venation/reticulation, bark, roots, blossoms) (+25 Seeds).
- **Stage 5 — Complete Tree:** Full canopy with golden blossoms, stage-note recap, and an interactive **1–5 memorability rating**.

### 3. Map Beacons, 7-Tab Dock & Per-Tab Awakening
- **Floating Map Beacons:** Quick Post, Who's Online, AI Coach, Fast Whisper, Guide, and the live Grove stage pill over the Liwa coordinate HUD (`23°08'N · 53°46'E`).
- **7-Tab Bottom Dock:** `Map`, `Feed`, `Online`, `Whispers`, `AI`, `Satchel`, and `Voice`, each paired with a channel-drawn canvas awakening animation.
- **Seed Economy & Notifications:** `+10` per validated post, `+2` per like, `+5` per reply, plus stage-unlock rewards and an unread notification drawer.

### 4. Community Feed, Whispers, Satchel & AI Coaching
- **Field Dispatches:** Rule-based validation filtering spam, links, and low-effort strings, with likes and threaded replies.
- **Online Roster & Direct Whispers:** Real signed-up member directory, Online Only filter, unread badges, and satchel-item attachments on messages.
- **Shared Satchel & Settings:** Add/remove shareable items, edit profile details, view alerts, and sign out.
- **Steward Counsel (AI Coach):** Local coaching for stage unlocks, PET/HDPE sorting, and Seed progression.

### 5. Voice Dictation, Translation & Plastic-to-Art Concept
- **Multilingual TTS Translator:** Live English speech dictation (`SpeechRecognition`), translation across Arabic, Hindi, Urdu, Malayalam, Japanese, Chinese, and Korean, and `speechSynthesis` playback.
- **Plastic-to-Art & Liwa Craft Focus:** Designed around reclaiming festival plastics into keepsakes, home decor, and kid-safe crafts alongside external community testing.

### 6. External Community Testing
Tested independently by **Surya R Jacob** and **Gijo V John** (neither had visited Liwa before). Both collected plastic bottles, explored Al Dhafra heritage (noting surprise at Tal Moreeb's scale), and individually made **2 upcycled arts-and-crafts pieces**.

> *Simulation Note:* 3D terrain, dune views, and location indicators in the web prototype are simulated for hackathon demonstration.
