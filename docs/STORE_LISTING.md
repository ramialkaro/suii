# Suii — store listing

Everything App Store Connect and Google Play Console need, ready to paste.
Nothing here is applied automatically: the App Store Connect API cannot
create an app record, so the Bundle ID and the app itself are registered
by hand first (steps below), after which the metadata can be pushed with
the `app-store-connect` MCP server.

## Identifiers

| Field | Value |
| --- | --- |
| App name (App Store) | `Suii` |
| Subtitle (30 max) | `One tap, full stadium` |
| Bundle ID / Application ID | `fi.ramialkaro.suii` |
| SKU | `fi.ramialkaro.suii` |
| Version / build | `1.0.0 (1)` |
| Primary language | English (U.S.) |
| Support / privacy contact | hello@rami-alkaro.com |

## Categories

- Primary: `ENTERTAINMENT`
- Secondary: `GAMES_CASUAL`

`GAMES_SPORTS` is deliberately avoided — Suii is not a sports game and the
category invites comparison against licensed football apps.

## Age rating

`4+`. No violence, no user-generated content, no web access, no gambling,
no unrestricted web. Answer every questionnaire item "None".

## Description

> One tap. That's the whole app.
>
> Tap the pitch and the celebration goes off: the crouch, the launch, the
> turn at the top, the heavy landing, and a stadium that erupts around
> you. Then tap again. And again. Keep the rhythm going and the combo
> builds — louder shout, bigger shockwave, longer streak.
>
> Suii opens straight onto the pitch. No sign-up, no onboarding carousel,
> no permission wall, no feed. It works in airplane mode because it never
> touches the network at all.
>
> • The signature move — hand-tuned frame by frame, not a looping video
> • The roar — a crowd that swells with your combo, generated on device
> • Combo streaks — your longest run is kept, on your phone, forever
> • Four kits — two free, two unlocked by the celebrations you rack up
> • Nothing tracked — no account, no analytics, no network requests
>
> Suii is an independent app. It is not affiliated with, endorsed by or
> connected to any football club, league, federation or player. All
> artwork and audio in the app are original works made for it.

## Keywords (100 characters max)

```
celebration,goal,football,soccer,cheer,crowd,roar,stadium,tap,fun,combo,streak,offline
```

(83 characters. Deliberately excludes any player name, club name or
trademark — see `LIKENESS.md`.)

## Promotional text (170 max)

> Tap the pitch. The jump, the turn, the landing, the roar — the whole
> celebration in under a second. No account, no tracking, works offline.

## What's new (1.0.0)

> First release. Tap the pitch, build a combo, unlock kits. That's it.

## Privacy

**Data collected: none.** In the App Privacy questionnaire answer
"Data Not Collected" for every category.

- No account, no login, no identifiers.
- No analytics SDK, no advertising SDK, no crash reporter.
- No network requests of any kind — the binary contains no networking code
  beyond what the Flutter engine links by default.
- Totals, best combo, chosen kit and the sound/haptics switches are stored
  in the platform preference store on device only.
- No `NSUserTrackingUsageDescription`, because ATT does not apply.
- Privacy policy URL: `https://suii.ramialkaro.fi/privacy`
- Support URL: `https://suii.ramialkaro.fi/support`
- Marketing URL: `https://suii.ramialkaro.fi`

## Review notes

> Suii is a single-screen novelty app. Tap anywhere on the pitch to play
> the celebration. There is no account and no server; the app makes no
> network requests, so it can be reviewed in airplane mode.
>
> The figure, the kits and the audio are original works created for this
> app. No real person's name, likeness, image or voice is used, and the
> app is not affiliated with any club, league or player.

## Screenshots to capture

| Slot | Frame | Caption |
| --- | --- | --- |
| 1 | Celebrate at rest, counter at 0 | One tap. Full stadium. |
| 2 | Mid-air, apex of the turn | The jump. The turn. The landing. |
| 3 | Landing frame, SUII! and shockwave, combo ×6 | Build the combo. Raise the roof. |
| 4 | Styles tab, Champion locked | Four kits. Two you have to earn. |
| 5 | Stats tab | Nothing leaves your phone. |

Sizes: 6.9" (1320 × 2868) and 6.5" (1242 × 2688) for iPhone;
`flutter run` on the matching simulator, or reuse
`test/goldens/*.png` as the composition reference.

## Manual steps before any of this can be pushed

1. Apple Developer → Certificates, Identifiers & Profiles → Identifiers →
   register `fi.ramialkaro.suii` (no capabilities needed).
2. App Store Connect → Apps → **+** → New App. Platform iOS, name `Suii`,
   primary language English (U.S.), the Bundle ID from step 1, SKU
   `fi.ramialkaro.suii`.
3. Then the rest can be applied from here:
   - `asc_set_app_categories` — `ENTERTAINMENT` / `GAMES_CASUAL`
   - `asc_set_age_rating` — all "None"
   - `asc_set_version_metadata` — description, keywords, promo text
   - `asc_set_review_details` — the review notes above
   - `asc_set_content_rights` — contains no third-party content
   - `asc_upload_screenshot` — the five frames above

## Google Play

| Field | Value |
| --- | --- |
| Application ID | `fi.ramialkaro.suii` |
| Category | Entertainment |
| Content rating | Everyone (IARC questionnaire: all "No") |
| Data safety | No data collected, no data shared |
| Short description (80) | One tap and your phone becomes a stadium. The whole celebration, offline. |

Full description: reuse the App Store description above.
