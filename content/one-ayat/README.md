# Pages for zilloris.com/one-ayat/

Three files for the studio site, in its own `content/<app>/` shape. The site is
published from the `zilloris-site` repo, so these are handed over rather than
copied in from here.

| File | Goes to | Source it must agree with |
|---|---|---|
| `about.html` | `content/one-ayat/about.html` | `store/LISTING.md` (its claim-check table) |
| `privacy.html` | `content/one-ayat/privacy/` | `app/src/main/assets/legal/privacy.md`, the copy inside the APK |
| `terms.html` | `content/one-ayat/terms/` | `app/src/main/assets/legal/terms.md`, the copy inside the APK |

The published page and the copy in the app have to say the same thing. Change
both, or neither — and when the app's copy changes, the "Updated:" date in both
changes with it.

**The icon** the site needs is drawn, not stored: run
`bash marketing/covers/render.sh icon-512` and take
`marketing/covers/images/icon-512.png`. It is the launcher icon's own geometry,
so it can never drift from the app.

**For `apps.json`:** id `one-ayat`, package `com.zilloris.oneayat`, accent
`#4E6A1F`, line "One ayah of the Qur'an each day." One Ayat is not on Google Play
yet, so `onPlay` stays `false` until the day it is.

**Not in these pages, on purpose:** anything the build does not do (audio, tafsir,
a widget, a mushaf page view) and any claim about money beyond "free, nothing to
buy". The credit to Tanzil and the link to tanzil.net/trans are licence
conditions, not decoration: see `LICENSING.md`.
