# Release Notes — ILCKL Membership App

## v1.1.1 — In-App Certificates & Cleaner Admin UI

### Changes
- **In-App Certificates Tab**: Added a **Certificates** sub-tab inside **Events & Tickets** (`Events` | `Tickets` | `Certificates`), showing issued certificate numbers with one-tap copy, status badges, event details, MYT attendance date, and direct links to view/download the official PDF on `det.ilckl.org.my`. Wired **My Certificates** from the Sidebar, Dashboard, and Profile straight to this view.
- **Cleaner Staff / Admin UI**: Removed the redundant inline Staff/Admin banners from Dashboard and Events (and the top-bar `Staff Portal` button). `Staff Check-In` now appears only in the desktop sidebar and only for admin accounts.
- **Same-Origin Web API Proxy**: Deployed Cloudflare Worker `/api/v1/*` proxy on `https://dashboard.ilckl.org.my` so Events, Tickets, Certificates, and in-app registration work directly in browsers without CORS errors.
- **Automated Android Releases**: Fixed `.github/workflows/release-apk.yml` to generate `supabase_constants.dart` from repository secrets (`SUPABASE_URL`, `SUPABASE_ANON_KEY`) on CI builds.

### Assets
- `ilckl_membership_v1.1.1.apk` / `app-release.apk` (Android release APK built by GitHub Actions, version `1.1.1+3`)
