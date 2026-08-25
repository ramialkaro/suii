# Suii

One tap, full stadium.

Tap the pitch and the celebration goes off: the crouch, the launch, the
turn at the top, the heavy landing, and a crowd that erupts around you.
Keep the rhythm and the combo builds — louder shout, bigger shockwave,
longer streak.

No account. No analytics. No network calls at all — Suii works in
airplane mode because it never had anywhere to phone home to.

- **Site:** [suii.ramialkaro.fi](https://suii.ramialkaro.fi)
- **Landing page source:** [`ramialkaro/suii-landing-page`](https://github.com/ramialkaro/suii-landing-page)
- **Design file:** [Suii on Figma](https://www.figma.com/design/yVJ8my3KQszjpeYZ4Wzydm)
- **Bundle ID / Application ID:** `fi.ramialkaro.suii`

## Running it

```sh
flutter pub get
flutter run                 # iOS, Android, or web
flutter test                # unit tests + celebration goldens
flutter analyze
```

## How it is put together

```
lib/
  main.dart                 App entry and the three-tab shell
  theme.dart                Colours and the type ramp
  kit.dart                  The four celebration kits and their unlock thresholds
  celebration_store.dart    Totals, combos, settings — the whole data model
  roar_player.dart          Bundled-asset SFX playback
  screens/
    celebrate_screen.dart   The pitch, the HUD, and the combo window
    styles_screen.dart      Kit picker
    stats_screen.dart       Record, settings, privacy, reset
  widgets/
    celebrant.dart          Paints the figure from the shared geometry
    figure_parts.dart       GENERATED — the figure's paths
    svg_path.dart           The small SVG path parser behind it
    stage.dart              The celebration timeline and its effects
tool/
  generate_roar.py          Synthesises assets/audio/roar.wav from scratch
  figure/figure.js          THE figure — edit the shapes here
  figure/preview.html       Side-by-side preview while iterating
  figure/sizes.html         The same figure from 340px down to 52px
  figure/sync_figure.py     Regenerates the Dart and the landing page's copy
docs/
  STORE_LISTING.md          Everything App Store Connect and Play Console need
  LIKENESS.md               What Suii may and may not ever ship
```

### One controller, one timeline

`StageState` runs the whole celebration from a single 1000 ms
`AnimationController`, with the impact pinned at `t = 0.62`. The jump, the
turn, the squash, the shadow, the shockwave, the sparks, the shout and the
screen shake are all derived from that one value, so they cannot drift
apart. The bundled audio is cut to the same clock — its landing thump sits
at 0.6 s — which is why the sound is fired at tap time rather than
scheduled against the animation.

Three key frames are pinned as golden tests in
`test/stage_golden_test.dart`. If the timing moves, they fail.

```sh
flutter test --update-goldens    # after a deliberate change to the motion
```

### The sound is generated, not sampled

`assets/audio/roar.wav` is rendered by `tool/generate_roar.py` from
filtered noise and oscillators — a crowd swelling through a sweeping
band-pass, a vowel-shaped shout, and a landing thump. Nothing is sampled
and nothing is licensed. The script is deterministic (`random.seed(7)`),
so re-running it reproduces the exact same file.

```sh
python3 tool/generate_roar.py
```

### The figure has one source

The celebrant has to exist in three places — the Flutter painter, the
landing page and the Figma file — and the thing that must never happen is
the three drifting apart. So it is authored once, as SVG, in
`tool/figure/figure.js`:

```sh
open tool/figure/preview.html          # iterate against the old version
open tool/figure/sizes.html            # check it still reads at 52px
python3 tool/figure/sync_figure.py     # regenerate everything downstream
flutter test --update-goldens          # the motion goldens move with it
```

Rather than take an SVG dependency to render it, `svg_path.dart` parses
the handful of commands the figure uses (moveto, lineto, cubic, quadratic,
close — absolute and relative) and refuses anything else instead of
quietly mis-drawing it. The paths are parsed once and cached; only the
fill colours change between kits.

Colours live in `lib/kit.dart` rather than in the generated file, so they
can reference the app's own theme — and `test/kit_palette_test.dart` pins
them against `tool/figure/figure.json` so that split cannot drift either.

The figure is a stylized athlete at realistic proportions with no face, no
number and no crest. See [`docs/LIKENESS.md`](docs/LIKENESS.md) for the
rules that govern every asset in this repo.

## Privacy

Five keys in the platform preference store — total, best combo, chosen
kit, sound, haptics. That is the entire data model. Nothing is collected,
nothing is transmitted, and deleting the app deletes all of it.

## Licence

Source: MIT. Artwork and audio assets: all rights reserved.
