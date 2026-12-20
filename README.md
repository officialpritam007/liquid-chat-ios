# Liquid Chat iOS

Production-structured SwiftUI messaging app: Supabase Auth, conversations,
messaging, contacts, calls signalling + call UI, settings, error handling,
Keychain session storage, unit tests, and a GitHub Actions unsigned-IPA build.

## Backend setup (Supabase)
1. Create a Supabase project.
2. Run `supabase/schema.sql` in the SQL editor (tables + row-level security).
3. Copy `Config.xcconfig.example` to `Config.xcconfig` and fill
   `SUPABASE_URL` and `SUPABASE_ANON_KEY` (anon key only, never service_role).
   `Config.xcconfig` is git-ignored. For CI, add both as GitHub Actions secrets
   with the same names.
4. Without config the app runs in a clearly labelled demo mode.

## Build unsigned IPA (no Mac needed)
1. Upload this folder to a GitHub repository (private is fine).
2. Actions tab -> **Build Unsigned IPA** -> download the artifact.
3. Sign/install with AltStore, Sideloadly, or your Apple Developer certificate.
   An unsigned IPA does not install directly on a stock iPhone.

## Honest scope
- Auth, messaging data layer, RLS schema, call signalling and call UI are real.
- Live voice/video media needs a WebRTC engine linked behind
  `CallMediaEngine` (see `LiquidChat/Services/CallService.swift`) plus
  TURN credentials; it is not faked.
- Push notifications need an APNs key in your Apple Developer account and a
  server sender; entitlements and background modes are already declared.
