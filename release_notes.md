# Release Notes — ILCKL Membership App

## v1.1.0 — Redesigned Portal & DET Events Integration

### New Features
- **DET Events & Tickets Tab**: Browse active Disability Equality Training (DET) and ILCKL events directly from `https://events.ilckl.org.my/api/v1`, with phase badges (`Upcoming`, `Today · Walk-In`, `Concluded`), search, and phase filter chips.
- **One-Tap Event Registration (Mobile)**: Prefilled registration form using your ILCKL member profile, with optional accessibility needs & dietary requirements, inline validation (`422`), rate-limit cooldown (`429`), capacity check (`409`), and automatic lookup for existing tickets.
- **Offline QR Tickets & Certificates**: View and cache your `PAR-XXXXXX` event tickets and HMAC-signed `qr_payload` QR codes offline via secure storage, tap to enlarge for scanning, copy ticket codes, view MYT (`Asia/Kuala_Lumpur`) check-in status, and open issued certificates on `det.ilckl.org.my`.
- **Official ILCKL Redesign**: Refreshed mobile app and responsive desktop web portal around the official ILCKL logo, Navy/Teal/Gold palette, and `PPM-007-14-09062026` branding.
- **Accessibility Controls**: Built-in persistent **High Contrast Mode** and **Text Size** scaling (`100%` / `115%` / `130%`) accessible from every screen and Profile.
- **Upgraded Digital Membership Card & PDF**: Redesigned navy/gold digital pass with tap-to-enlarge QR code and matching branded PDF export.
- **Profile & Auth Polish**: Case-insensitive dropdown handling, synced photo uploads, split-screen web auth shell, and fixed password-recovery navigation.

### Web Portal Note
- Live on Cloudflare Workers at `https://dashboard.ilckl.org.my` (`ilckl-membership` Worker), with a same-origin `/api/v1/*` proxy to `https://events.ilckl.org.my` so browsing events, viewing tickets, and registering all work directly in the browser.

### Assets
- `ilckl_membership_v1.1.0.apk` / `app-release.apk` (Android release APK built by GitHub Actions)
