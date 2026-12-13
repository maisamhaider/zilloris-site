# Zilloris — the brand

Zilloris is a quiet umbrella. Each app keeps its own name, look, colours and voice;
the studio is the quiet "by Zilloris" underneath, and the promises below are the
only thing every app shares. A promise goes here only when it is true, in code,
for **every** app on Google Play. If one app breaks a promise, the promise goes,
not the truth.

Checked 7 Dec 2026 against the apps with `onPlay: true` in `apps.json`: One Page,
Manuscript, Note Bolt, Sabr, Arkiv. One Ayat is checked too, so the promises still
hold the day it goes live. Note Bolt is Raheel's app: its repo was read, not changed.

## Changed by the owner, 13 Dec 2026: not promises for ever

The owner: "say Mobile App studio not android, because iOS will come too" and
"ads free and no accounts are only for one year". So:

- The studio is **a mobile app studio**. Do not say iOS apps exist until one does.
- Free, no ads and no account are true **today**, not for ever. In public always
  say "today", never "never", "always" or "not one".
- The exact end date is not set. Before ads, prices or accounts start, change the
  site, the bios, the Play listings and the policies of the apps concerned first.

## The promises

### 1. Simple apps for everyday problems.
Each app says what it is for in one line.

**Not a public promise any more (owner, 13 Dec 2026):** "One app, one job" and "one
app, one problem". Apps grow, and a broken promise costs trust. It stays an internal
rule for deciding what to build; never write it on the site, in bios, posts or listings.

| App | Its one line (`apps.json`) |
|---|---|
| One Page | Read one page a day. |
| Manuscript | Write one page a day until the draft is done. |
| Note Bolt | A notepad and to-do lists. |
| Sabr | Quit one habit, build another. |
| Arkiv | A safe place for your family's papers. |
| One Ayat | One ayah a day, and the whole Qur'an to read. |

The internal rule (owner, 5 Oct 2026) counts problems, not features.
It is a design rule, so code can't prove it; the one-line test above is the check.

### 2. Free. No ads. Nothing to buy.
- **No ads:** no ad SDK in any app (`com.google.android.gms.ads`, AdMob, AdView,
  MobileAds: no match in any `app/src/main` or build file). Every app that pulls in
  Firebase Analytics strips the advertising-ID permissions in its manifest
  (`AD_ID`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION` with
  `tools:node="remove"`: One Page, Manuscript, Sabr, Arkiv). Note Bolt has no
  Analytics and its policy says "shows no ads, uses no advertising identifiers".
- **Nothing to buy:** no Play Billing library (`com.android.billingclient`) in any
  app, so nothing can be sold inside them: no paywall, no subscription, no "Pro".
- **Free:** the Play price is set in Play Console, not in code. All apps are free
  until the owner's degree is done (studio rule: no earning until M2). When that
  rule ends, this promise must be re-checked before any app adds a price.

### 3. No account needed.
- One Page, Manuscript, Sabr, Arkiv, One Ayat: no sign-in code at all (no
  `firebase-auth`, no Credential Manager, no Google ID library).
- Note Bolt has an optional Google sign-in (`cloud/GoogleAccountClient.kt`), but
  the app works without it; its first screen says "No account needed."
  (`splash_first_body` in `strings.xml`).
- Watch: Kasrat will have accounts. Before it goes on Play, it must work without
  one, or this promise is cut.

### 4. Every app has its own look.
Each app has its own palette, type and world, registered in the Design Registry
(`design-registry/registry.json`) and checked for clashes before it is approved.
On zilloris.com each app's About, Privacy and Terms are set in that app's own
theme (`src/themes/<id>.css`) and fonts. The studio itself stays neutral grey, so
it never competes with them.

## Promises cut, and why

| Candidate | Why it was cut |
|---|---|
| "We collect nothing" / "No tracking" | One Page, Manuscript, Sabr and Arkiv ship Firebase Analytics; every app ships Crashlytics. Only One Ayat has no Analytics. |
| "Works offline" / "No internet" | One Page fetches books from Gutenberg; Manuscript, Sabr and Note Bolt have `INTERNET`; Arkiv's no-internet promise was withdrawn when Firebase went in. |
| "Your data never leaves your phone" | True in spirit for most, but Note Bolt can sync to Google (Firestore) after sign-in, and crash reports leave every app. Too many footnotes to be a promise. |
| "A real person answers" | Can't be checked in code. It is how support@zilloris.com works today, but it stays a habit, not a promise. |

## How the site uses this

- The home page headline is the studio's purpose, in the owner's words (7 Dec
  2026): "Apps for problems worth solving." Under it, the promises as a numbered
  line: "Simple apps for everyday problems.", then "Today: free, no ads, no account needed.",
  then its own look (shown too: every app on the shelf is in its own colours).
- Any new public sentence about the studio goes through this file first.
- Re-check every promise when an app goes on Play (`onPlay: true`), and when an
  app adds a dependency for ads, billing or sign-in.

## Changed by the owner, 13 Dec 2026: logo, heading font, background

New logo (name in Baloo 2 with the dot with eyes as its "o"), headings in Baloo 2,
and the name wall behind the headline on wide screens, one coloured dot per app on
Google Play. This replaces Bricolage Grotesque for the studio. Files and rules:
review/brand/zilloris/2026-12/final-dot/README.md.

## The studio's own look (home page, 7 Dec 2026)

Owner picked direction B, "Spines": a dark, neutral studio page; every app on
the shelf stands in its own accent colour and display type, with a Play link and
a Play QR code (QR hidden on phones). Headline "Apps for problems worth solving." (owner, 7 Dec 2026; never "small
apps": bigger apps will come), with "Simple apps for everyday problems." as the first line (13 Dec 2026). The founder, Maisam Haider, is named; no one else.

Design Registry clash check (`clash-check.pl`, studio colours #141618 #ECEDE8
#A3A89F #2C3034): colours pass, all near-neutral, nearest is Naqosh "Muted"
(dE 9.2, close but grey). The type flags as "too close" to One Page and
Manuscript: the studio has used Bricolage Grotesque + Instrument Sans since the
site began, and those two apps use them too. Not changed here; it is the owner's
call whether the studio gets its own type.
