# Shipping Obi to Android and iOS

December 2026. A plan and checklist. **Step 1 (installable, offline web app) was done on 14 December 2026**: own font copy, manifest, offline cache `sw.js`, icons in `icons/` (including `appstore-icon-1024.png` with no transparency), and privacy and support pages, all deployed by `deploy.sh`. Store rules change often. The dates and numbers below were checked in December 2026, but confirm each one in Play Console and App Store Connect before submitting.

## The short version

| Step | What | Cost | Ships to |
|---|---|---|---|
| 1 | Make the game an installable, offline **PWA** (manifest, service worker, icons, self-hosted font) | Free | Any phone, via "Add to Home Screen" |
| 2 | **Custom domain** (or a `tonywatters.github.io` user site) so Android can verify the app | About €10–15 a year | Needed by step 3 |
| 3 | **Android: Trusted Web Activity (TWA)** built with Bubblewrap, package `ie.obi.game` | $25 once | Google Play |
| 4 | **iOS: Capacitor** app bundling the same HTML file | $99 a year | App Store |

**Why this split:**
- A TWA is Chrome showing the live website full screen, so every `deploy.sh` run updates the Android app with no store review.
- Apple has no TWA equivalent, and it rejects apps that are just a website in a wrapper (guideline 4.2, minimum functionality). Capacitor bundles the game inside the app, so it works offline and can use native haptics. That also fixes iOS having no vibration in the browser.
- A simpler option is to use Capacitor for both platforms (one project, fully offline). The cost is that every update has to go through both stores. That's a reasonable choice if you'd rather have one build process than instant Android updates.

## 1. PWA: installable and offline

The game is one HTML file, and it stays one. A PWA needs a few small files next to it on GitHub Pages (none of them change the game file itself, apart from a few `<head>` tags and one line to register the service worker):

```
index.html              the game (gets 4 small additions, below)
manifest.webmanifest    name, colours, icons, display mode
sw.js                   service worker: caches the game for offline play
icons/                  icon-192.png, icon-512.png, icon-maskable-512.png, apple-touch-icon-180.png, favicon.svg
fonts/                  Fredoka 500 and 700 as .woff2 (self-hosted)
```

**Additions to `index.html`:**
- `<link rel="manifest" href="manifest.webmanifest">`
- `<meta name="theme-color" content="#…">`
- `<link rel="apple-touch-icon" href="icons/apple-touch-icon-180.png">`
- A one-line `navigator.serviceWorker.register('sw.js')`.

**Manifest:**
- `"name": "Obi"`, plus a `"short_name"`.
- `"start_url": "./"` and `"scope": "./"`. Relative paths matter because the game lives at `/obi-game/`.
- `"display": "fullscreen"`, falling back to `"standalone"`.
- `"orientation": "any"`. The game handles both, and pauses if the phone is rotated mid-run.
- `background_color` and `theme_color` matching the sky colour, so the launch screen blends in.
- The icons, including one marked `"purpose": "maskable"` for Android's rounded and squircle icon shapes.

**Service worker:**
- Pre-cache `index.html`, the manifest, the icons and the fonts.
- Serve "cache first, update in the background", and put a version number in the cache name so each deploy replaces the old cache.
- `deploy.sh` should change that version on every deploy. Otherwise players can be stuck on an old build until the browser checks again.

**Self-host the font:**
- Fredoka currently loads from Google Fonts, so offline play falls back to a system font.
- It also means every player's IP address goes to Google, which the privacy policy would have to mention.
- Fredoka is under the SIL Open Font License, so bundling it is fine. Include the licence file.

**Keep saves safe:**
- Progress (hot dogs, levels, shop, playtest log) lives in `localStorage`.
- Safari can clear a website's storage after 7 days without a visit. Home-screen apps are treated better, but there's no guarantee.
- Call `navigator.storage.persist()` once after the first run.
- A future "export or import save" option would protect players fully.

**iOS as a PWA only:**
- Players can install from Safari via **Share → Add to Home Screen**. Nothing is listed in the App Store.
- It's free and works today once step 1 is done. Players don't find it by searching a store, and there's no native haptics.
- It's a good fallback while the Capacitor app is in review, and a link to share with testers.

**Splash screens:**
- **Android:** builds the splash from the manifest's icon and `background_color`. There's nothing extra to make.
- **iOS PWA:** needs a separate `apple-touch-startup-image` for every device size. It isn't worth it; the plain background colour is fine.
- **Capacitor apps:** use the Splash Screen plugin, which needs one 2732×2732 image centred on the background colour.

## 2. A domain Android can verify

A TWA hides the browser bar only if the website proves it belongs to the app. It does this with a **Digital Asset Links** file at `https://<host>/.well-known/assetlinks.json`, at the root of the host.

**The catch:** the game lives at `tonywatters.github.io/obi-game/`, but the file has to be at `tonywatters.github.io/.well-known/`. A project repo like `obi-game` can't serve that. Two fixes:

- **Recommended: a custom domain**, for example `obigame.ie` or `playobi.com`, pointed at GitHub Pages (a `CNAME` file in the repo plus DNS records). Store listings look more trustworthy with a real domain, and the privacy policy can live there too. If the app is ever moved off GitHub, the domain moves with it.
- **Free:** create a repo named `tonywatters/tonywatters.github.io` that serves only `.well-known/assetlinks.json`.

Without this, the Android app still runs, but it shows a Chrome address bar at the top.

## 3. Android: Trusted Web Activity

**Tooling:**
- Use **Bubblewrap**, Google's command-line tool (`npm i -g @bubblewrap/cli`), with the commands `bubblewrap init --manifest https://<domain>/manifest.webmanifest` and then `bubblewrap build`.
- It creates the Android project, the signing key and the `.aab` file that Play wants.
- PWABuilder (pwabuilder.com) does the same job from a web page, if you'd rather not use the command line.

**Choices to make:**
- **Package name:** `ie.obi.game` (confirmed 14 Dec 2026, also the iOS bundle ID). It can never be changed after the first upload.
  - It's conventional to use a reversed domain you control. If you buy `obigame.ie`, the matching name would be `ie.obigame.app`.
  - `ie.obi.game` is allowed either way, as long as nobody else on Play has it.
- **App name** "Obi", launcher icon (from the maskable icon), and the splash background colour.
- **Orientation:** `default` lets players choose.
- **Signing:** use Play App Signing. Google keeps the release key; you keep the upload key that Bubblewrap creates.
  - Back the upload key and its password up somewhere safe. Losing it means a support request to Google.
  - Put the SHA-256 fingerprints from Play Console (App integrity) into `assetlinks.json`. Use the **app signing key** fingerprint, plus the upload key's if you test builds you've signed locally.
- **Target API level:** Play requires new apps and updates to **target Android 16 (API level 36)**. That's been the rule since 31 August 2026, with extensions available to 1 November 2026. Make sure Bubblewrap's generated `targetSdkVersion` meets whatever the current level is.
- **Haptics:** Android Chrome supports the Vibration API, so the game's existing `navigator.vibrate` keeps working in a TWA.
- **Updates:** game changes go live with `deploy.sh`. A new `.aab` is only needed for Android-side changes: icon, name, target API level, or the splash.

**Getting past Play's testing gate:**
- Personal developer accounts created after 13 November 2023 must run a **closed test with at least 12 testers opted in continuously for 14 days** before production access is granted.
- Recruit 15–20 testers, so a couple dropping out doesn't restart the clock.
- Testers must join through the Play testing link and install from Play.
- Organization accounts are exempt, but need a D-U-N-S number, which can take weeks.

## 4. iOS: Capacitor (or PWA only)

| | PWA only | Capacitor app |
|---|---|---|
| In the App Store | No | Yes |
| Cost | Free | $99 a year (Apple Developer Program) |
| Offline | After the first visit | Always (game bundled in the app) |
| Haptics | None (no Vibration API on iOS) | Yes (Capacitor Haptics plugin) |
| Updates | Instant on deploy | Through App Store review |
| Storage clearing | Possible (Safari's 7-day rule) | No (app data stays) |
| Review risk | None | Low if it's clearly a game with offline content; a live-website wrapper risks guideline 4.2 |

**Recommendation:** ship the PWA now, and build the Capacitor app once the economy and difficulty have settled from playtesting, so updates through review are rare.

**Capacitor steps:**
1. `npm init @capacitor/app`, with app ID `ie.obi.game` (the same ID on both platforms keeps things tidy) and web folder `www/`, containing `index.html`, the fonts and the icons.
2. Add `@capacitor/ios`. Plugins: `@capacitor/haptics` (calls it where the game currently uses `navigator.vibrate`), `@capacitor/splash-screen` and `@capacitor/status-bar` (hidden).
3. Small game-side adjustments for the native app:
   - When the haptics plugin is available, use it instead of the iOS checkbox "tick" trick.
   - Hide the Full screen button (the app is already full screen).
   - Keep the audio unlock on first tap. WKWebView has the same rule as Safari.
4. Open in Xcode (already on your Mac):
   - Set the team, bundle ID, version and build number.
   - Supported orientations: all.
   - Requires full screen: yes.
5. **Privacy manifest** (`PrivacyInfo.xcprivacy`):
   - Declare no tracking and no collected data.
   - Capacitor and its plugins ship their own manifests. Check the combined report in Xcode (Product → Archive → Generate Privacy Report).
6. Export compliance: add `ITSAppUsesNonExemptEncryption = NO` to Info.plist. The game uses no encryption beyond the operating system's HTTPS.
7. Archive, upload to App Store Connect, test with TestFlight (internal testers need no review), then submit.

## 5. What each store requires

### Both stores

- **Privacy policy URL:** both stores require one, even for an app that collects nothing. Host it as a page on the game's site. It should say:
  - Obi collects no personal data, and has no accounts, ads, analytics or tracking.
  - Progress and the optional playtest log are stored only on the device, and leave it only if the player copies and sends them.
  - The font is served from the game's own site (after step 1), or from Google Fonts until then.
  - Give a contact email, ideally one made for the game rather than a personal address.
- **Age rating:** both use a questionnaire rather than choosing a rating yourself. Obi's honest answers are:
  - Cartoon slapstick only (bonks, objects knocked over, nothing hurt), and toilet humour (farts).
  - No blood, fear, gambling, purchases, chat, user-generated content, location or ads.
  - Expect **PEGI 3 / ESRB Everyone** on Play (IARC), and **4+** on the App Store. Some IARC systems treat crude humour as PEGI 7.
- **Target audience:** a cartoon dog appeals to children.
  - On Play, ticking "under 13" in Target audience and content puts the app under the **Families policy**. That means extra rules, but Obi already meets them: no ads, no data collection, no external links that leave the app unexpectedly.
  - On Apple, "Made for Kids" adds parental-gate rules for links and purchases.
  - **Simplest:** target **13 and over** in both stores, and let the age rating show it's suitable for everyone. Choose "includes children" only if you want to market to kids, and then check the Share button and any links against the families rules.
- **Name and trademark:** search both stores and the EU trademark database for "Obi" in games. If it's crowded, use a store name like "Obi: Long Dog Run" and keep "Obi" on the home-screen icon.
- **Support URL:** a page with contact details (App Store requires one; Play asks for a contact email).

### Google Play

- Developer account: **$25 one-time**, with identity verification (ID document, and a phone and email that are verified).
- **Data safety form:**
  - "No data collected" and "No data shared".
  - Data that stays on the device isn't "collected" under Google's definitions, and the playtest log is exported only by the player.
  - If Google Fonts is still in use at submission, read the form's guidance on third-party requests. Self-hosting the font first avoids the question.
- **Content rating:** the IARC questionnaire in Play Console.
- **Target audience and content:** see above. Declare **no ads**.
- **App access:** everything is available without logging in.
- **Store listing:**
  - App name (up to 30 characters), short description (80) and full description (4,000).
  - App icon: 512×512 PNG.
  - **Feature graphic: 1024×500**.
  - **At least 2 phone screenshots** (16:9 or 9:16, each side 320–3,840 px). Upload 4–8 for a better listing, plus 7- and 10-inch tablet screenshots to appear as tablet-ready.
  - Optional promo video (YouTube link).
- **Release:**
  - `.aab` with Play App Signing, and the target API level above.
  - Closed test: 12 or more testers for 14 days, then apply for production.
  - Then a staged rollout.

### Apple App Store

- **Apple Developer Program: $99 a year** (individual, or organization with a D-U-N-S number).
- **App Privacy "nutrition label"** in App Store Connect: **Data Not Collected**. It must match the privacy manifest.
- **Age rating:** Apple's updated questionnaire, with tiers 4+, 9+, 13+, 16+ and 18+ (12+ and 17+ were retired). It has applied to all submissions since 31 January 2026. Expect 4+.
- **Screenshots:**
  - A **6.9-inch iPhone** set is the required one: portrait 1320×2868, 1290×2796 or 1260×2736. Smaller iPhone sizes are scaled down from it.
  - Up to 10 screenshots. Take them in the iOS Simulator at the right sizes.
  - If the app runs on iPad, a 13-inch iPad set is needed too. Either supply one, or make the app iPhone-only. Obi works well on iPad, so supplying iPad screenshots is better.
- **App icon:** 1024×1024 PNG, no transparency, no rounded corners (Apple rounds them).
- **Metadata:**
  - Name (30 characters) and subtitle (30).
  - Description, keywords (100 characters), support URL, privacy policy URL.
  - Category: Games → Arcade, with Casual as secondary.
  - Copyright line.
- **Review notes:** say it's a self-contained offline game with no login, so reviewers don't look for an account.
- **Export compliance:** No (non-exempt encryption).

## Assets to make

| Asset | Size | Used by |
|---|---|---|
| Icon master | 1024×1024, no transparency, Obi's face on the sky colour | Everything below |
| PWA icons | 192, 512 | Manifest |
| Maskable icon | 512, artwork inside the middle 80% | Manifest and Android launcher |
| Apple touch icon | 180 | iOS home screen |
| Favicon | SVG or 32 px | Browser tab |
| Play icon | 512×512 PNG | Play listing |
| Feature graphic | 1024×500 | Play listing |
| App Store icon | 1024×1024 PNG, no alpha | App Store |
| Splash image (Capacitor) | 2732×2732, logo centred | iOS app |
| Phone screenshots | 9:16 (Play), 1320×2868 (App Store) | Both listings |
| Tablet screenshots | 7-inch and 10-inch (Play), 13-inch iPad 2064×2752 (App Store) | Both listings |

The game's share-card renderer already draws Obi to a canvas, so a small one-off page could produce the icons and feature graphic from the game's own drawing code, keeping them matched to the game's look.

## Checklist

### Before either store
- [ ] Decide on a custom domain (recommended) or a `tonywatters.github.io` user site.
- [x] Self-host Fredoka (.woff2 plus licence) and remove the Google Fonts links.
- [x] Add `manifest.webmanifest`, `sw.js` (versioned cache) and icons. Add the head tags and service-worker registration.
- [x] Make `deploy.sh` change the service-worker cache version and copy the extra files.
- [x] Call `navigator.storage.persist()`. Consider save export and import.
- [x] Test offline play: install, switch to airplane mode, relaunch. (Headless Chrome, 14 Dec: 13 files cached, reload with network off works. Still to try on a real phone.)
- [x] Lighthouse PWA check passes: installable, works offline, maskable icon.
- [x] Write and publish the privacy policy and support pages (`privacy.html`, `support.html`; contact is GitHub issues until there's a game email).
- [x] Make the icon master and all the assets in the table above. (14 Dec: all in `obi-game/store/`, outside this repo. Screenshots are landscape, staged from real gameplay by a headless-Chrome rig; App Store images have no transparency.)
- [x] Take screenshots: a long Obi, a stomp, all three bosses, ×5 combo in the city, the shop, the level map (8 per size: iPhone 6.9", iPad 13", Play phone, 7" and 10" tablet).
- [ ] Check the name "Obi" on both stores and the EU trademark database.
- [ ] Settle the economy and difficulty from playtest logs first (see ECONOMY.md), so store builds don't need early updates.

### Google Play (TWA)
- [x] Create the Play developer account ($25) and complete identity verification.
- [ ] `bubblewrap init` with package `ie.obi.game` (final: it can never change), and `bubblewrap build`.
- [ ] Back up the upload key and its password.
- [ ] Check `targetSdkVersion` meets Play's current requirement (API 36 as of December 2026).
- [ ] Publish `/.well-known/assetlinks.json` with the Play app-signing SHA-256. Confirm there's no address bar on a real phone.
- [ ] Create the app in Play Console and upload the `.aab` to a closed testing track.
- [ ] Recruit 15–20 testers and keep at least 12 opted in for 14 days in a row.
- [ ] Data safety: no data collected or shared.
- [ ] IARC content rating questionnaire.
- [ ] Target audience: 13 and over (or follow the Families policy). Ads: none.
- [ ] App access: no login needed.
- [ ] Store listing: name, descriptions, 512 icon, 1024×500 feature graphic, phone and tablet screenshots.
- [ ] Privacy policy URL and contact email.
- [ ] Apply for production access, then a staged rollout.

### Apple App Store (Capacitor)
- [x] Join the Apple Developer Program ($99 a year).
- [x] Create the Capacitor project (`ie.obi.game`, web folder `www/`) and add the iOS platform. (14 Dec: `obi-game/app`, Capacitor 9 with Swift Package Manager, no CocoaPods. See `app/README.md`.)
- [x] Add the Haptics and Splash Screen plugins and wire haptics into the game's vibration calls. The status bar is hidden by Info.plist instead of the Status Bar plugin.
- [x] Hide the Full screen button inside the app. (Audio on first tap still to check on a real iPhone.)
- [ ] Xcode: team (needs your account). Done: bundle ID, version 1.0 build 1, all orientations. Deliberately *not* "requires full screen": the game resizes to any window, and Apple is phasing that key out.
- [x] `PrivacyInfo.xcprivacy`: no tracking, no data collected. (Check the generated privacy report when archiving.)
- [x] `ITSAppUsesNonExemptEncryption = NO`.
- [ ] Test on a real iPhone (and iPad): notch and home bar, audio, haptics, rotating mid-run, saves surviving a relaunch.
- [ ] TestFlight, internal testers first.
- [x] App Store Connect: App Privacy "Data Not Collected", age-rating questionnaire (9+), category Games → Casual / Family. (14 Dec; see `store/app-store/listing.md`.)
- [x] iPhone screenshots (Apple's main slot is now 6.3-inch, 2622×1206) and 13-inch iPad, subtitle, keywords, support and privacy URLs.
- [ ] Review notes: offline game, no login.
- [ ] Submit for review.

### After launch
- [ ] Android picks up game changes on every `deploy.sh` run. iOS needs a new build and review, so batch iOS updates.
- [ ] Keep the Play target API level current. Google raises it every year.
- [ ] Re-answer Apple's age-rating questionnaire whenever it changes.

## Sources checked (December 2026)

- Google Play target API level: [Play Console Help](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en), [Android Developers](https://developer.android.com/google/play/requirements/target-sdk)
- Google Play testing requirement for new personal accounts: [Play Console Help](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en)
- App Store screenshot sizes: [App Store Connect Help](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)
- App Store age ratings: [Apple Developer news](https://developer.apple.com/news/?id=ks775ehf), [Upcoming requirements](https://developer.apple.com/support/upcoming-requirements/requirement-20260131a)


**14 Dec 2026:** iOS 1.0 (build 1) submitted for App Review as "Obi: Long Dog Run" (Medisnap Limited), free, 9+, 173 countries (China mainland and Vietnam excluded: game licences), automatic release on approval.

**14 Dec 2026:** Android app built (Capacitor, `ie.obi.game` 1.0 code 1), tested in an emulator, signed bundle ready at `app/build/obi-1.0-1.aab`. Upload key in `app/android-keys/` (back it up). Next: create the app in Play Console under the existing Medisnap developer account, enrol in Play App Signing, upload to internal testing.

**15 Dec 2026:** Google Play: "Obi: Long Dog Run" created in the Medisnap-dev organisation account (app ID 4974748929078842038), Game › Casual, free. Store listing, graphics, privacy policy, data safety (no data collected), target audience 13+ and content rating (PEGI 3, ESRB Everyone, USK 6) done. Internal testing release 1 (1.0) is live for the "Obi testers" list; testers join at https://play.google.com/apps/internaltest/4700168310033822544. Still to do: the account owner declares trader status (trader: Medisnap Limited), then production (or closed testing) and review.

**15 Dec 2026 (later):** Android 1.0.1 (code 2) rolled out to internal testing: levels hold their first obstacle until the intro text clears, hot-dog arcs collect on any jump through them, a "pounce" (Obi dives onto a critter his paws pass over) and slower crabs make stomps easier, and Obi grows one segment per two hot dogs (mission "Grow to 45" is now 35). Same changes are live on the web. iOS: Apple asked for more information under guideline 2.1, including a screen recording on a physical device; draft reply in store/app-store/review-reply-2.1.md. The fixes ship on iOS as build 2.

## 2026-12-15: Android 1.0.2 (code 3) on internal test
- Jumps now collect any floating hot dog Obi's front end sweeps past (bot: floating tap catch 21 -> 34 of 41 timings).
- Chomp animation: mouth opens for an incoming hot dog, snaps shut with a nod, cheek puff, crumbs, happy squint on streaks.
- Declan (medisnapireland@gmail.com) added to the "Obi testers" list and emailed install + playtest-log instructions.

## 2026-12-15: Android 1.0.3 (code 4) on internal test
- From Tony's level 1-12 playtest (Galaxy A25): dog-catcher van was off screen in portrait (drawn behind an off-screen tail); now always peeks in from the left and creeps toward Obi, with roof lights and a headlight.
- Night levels: pool of street light under each road obstacle, stronger rim light, yellow "!" edge arrows for anything under 0.9 s away (also during and after zoomies), fainter zoomies speed lines drawn behind obstacles.
- Fart jumps shrink Obi by FART_SHRINK=2 sausages (min 7); free toots don't.

## Android 1.0.4 (versionCode 5) — 15 Dec 2026
Internal testing, published 15 Dec 17:50. Bundle: `app/build/obi-1.0.4-5.aab`.
- Dog-catcher boss: siren scatters rats and birds on screen when the van arrives; no new obstacles for 1.5 s; van closes at 32/s (was 40); flashing "BARK! He's close!" panel, Escape progress bar, Woof button pulses when the van is near.
- Night walk (level 9): start speed 340 (was 360), ramp 7 (was 8), max 580 (was 600).
