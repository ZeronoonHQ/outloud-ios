# OutLoud for iOS

Think out loud with a voice AI. You talk, an AI assistant talks back, and OutLoud keeps the conversation as a
note with a summary, key points and action items.

Built by Fort Michael / Zeronoon Limited.

## What it does

**Speak**
- One button starts a live voice conversation with an AI assistant (Vapi). The latest line of the transcript is
  shown large on screen while you talk.
- Each conversation is a session. If you talked within the last six hours, the new session is added to the same
  "Outloud" note instead of starting a new one.

**Outlouds (notes)**
- When a call ends, the full transcript is appended to the note and sent to an LLM, which returns a 2-3 sentence
  summary, 3-5 key points and any action items.
- A list of all your Outlouds; open one to see the summary, key points, action items and the full transcript,
  rename it, edit its text, or delete it. New empty Outlouds can be created by hand.

**Account**
- Sign in with Apple, Google or email, or start as a guest (anonymous session that can be upgraded later).
- Profile with a photo stored in Supabase Storage, account deletion, subscription paywall (Superwall + RevenueCat).

## How it works

```mermaid
flowchart LR
    App["OutLoud iOS app<br/>(SwiftUI)"]
    Vapi["Vapi<br/>voice assistant"]
    SB["Supabase<br/>Auth, Postgres, Storage"]
    LLM["OpenAI chat API<br/>summaries"]
    RC["RevenueCat + Superwall"]

    App -- "call + live transcript events" --> Vapi
    App -- "sessions, transcript chunks, outlouds, summaries" --> SB
    App -- "full transcript" --> LLM
    App --> RC
```

1. `CallManager` starts a Vapi call with a configured assistant and listens to its event stream.
2. On `callDidStart` it creates a `sessions` row and finds or creates the current `outlouds` row.
3. Every transcript event is saved as a row in `transcripts`.
4. On `callDidEnd` the session gets its end time and duration, the transcript is stitched together and appended
   to the Outloud, and `OpenAIService` asks the model for a JSON summary that is stored in `summaries` and on the
   Outloud.

Tables used: `profiles`, `sessions`, `transcripts`, `outlouds`, `summaries` (plus `plans`, carried over from the
goal-plan onboarding), and the storage bucket `profile-images`.

## Tech stack

- Swift / SwiftUI, iOS 18.2+, Xcode 16 (synchronized project folders)
- Vapi iOS SDK for the real-time voice assistant
- Supabase Swift SDK (auth incl. anonymous users, PostgREST, realtime, storage)
- OpenAI chat completions for summaries
- RevenueCat + Superwall for subscriptions
- Google Sign-In and Sign in with Apple

## Project structure

```
OutLoud/
  OutLoudApp.swift           app entry, RevenueCat + Superwall setup, navigation
  AppConfig.swift            keys/URLs read from Info.plist (filled from Secrets.xcconfig)
  Auth/                      Apple / Google / email / guest sign-in
  Models/
    CallManager.swift        Vapi call lifecycle -> sessions, transcripts, outlouds
    SupabaseManager.swift    database access for sessions and outlouds
    OpenAIService.swift      transcript -> summary, key points, action items
    OutloudsViewModel.swift  list / edit / delete Outlouds
  View/
    ContentView.swift        "Speak" screen
    OutloudsView.swift       Outlouds list
    OutloudDetailView.swift  summary, key points, action items, transcript
    Onboarding/              video onboarding and plan personalisation
    Settings.swift, EditProfile.swift
Config.xcconfig              base build settings, includes Secrets.xcconfig
Secrets.example.xcconfig     every key/URL the app needs (copy to Secrets.xcconfig)
```

## Setup

1. Open `OutLoud.xcodeproj` in Xcode 16 or newer; Swift packages resolve on first open.
2. `cp Secrets.example.xcconfig Secrets.xcconfig` and fill it in. `Secrets.xcconfig` is gitignored.
   Write URLs as `https:/$()/host` (xcconfig treats `//` as a comment).

   | Setting | What it is |
   | --- | --- |
   | `DEVELOPMENT_TEAM` | your Apple team ID, for signing |
   | `SUPABASE_URL`, `SUPABASE_ANON_KEY` | your Supabase project |
   | `OPENAI_API_KEY` | used for summaries (see the note below) |
   | `VAPI_PUBLIC_KEY`, `VAPI_ASSISTANT_ID` | your Vapi public key and assistant |
   | `REVENUECAT_API_KEY`, `SUPERWALL_API_KEY` | public SDK keys |
   | `GOOGLE_CLIENT_ID`, `GOOGLE_REVERSED_CLIENT_ID` | Google Sign-In iOS client |
   | `PRIVACY_POLICY_URL` | linked from Settings |
   | `DELETE_ACCOUNT_URL` | optional server endpoint that deletes the signed-in user |

3. Change the bundle identifier (`com.zeronoon.OutLoud`) if you sign with your own team.
4. Optional: the app references the fonts `BowlbyOneSC-Regular.ttf` and `BreeSerif-Regular.ttf` (Google Fonts,
   OFL); add them to the `OutLoud/` folder or iOS falls back to the system font.

Note: the summary call goes straight from the app to OpenAI, so the key you configure ends up inside the app
bundle. That is fine for local development; for a release, move the call behind your own server (the approach
the sibling app [Nerdly](https://apps.apple.com/app/id6746238888) takes).

## Status

A 2025 prototype, not released on the App Store. Some screens (goal-plan onboarding, a placeholder leaderboard view)
are carried over from an earlier Zeronoon app the project started from. Published as a portfolio snapshot; the
working repository is private.

## License

MIT, see [LICENSE](LICENSE).
