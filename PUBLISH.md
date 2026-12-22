# Pixel Horde - build & publish checklist

## 1. Open and test (5 min)
1. Install **Godot 4.3+** (standard build, not .NET).
2. Open this folder (`project.godot`) and press F5. Move with mouse drag or arrow keys.
3. In debug, rewarded ads and "Remove ads" are simulated so you can test the whole flow.

## 2. Wire real ads + IAP (required before earning money)
Release builds do NOT grant ad rewards until you fill in the hooks at the bottom of `monetization.gd`.
- **Ads:** install an AdMob plugin for Godot 4 (e.g. "Poing Studios Godot AdMob" from the Asset Library). Create an AdMob account, an app, a rewarded unit and an interstitial unit. Replace the TEST ids in `monetization.gd`.
  Fill `_plugin_ready`, `_plugin_show_rewarded`, `_plugin_show_interstitial`; call `reward_earned()` / `reward_failed()` from the plugin callbacks.
- **IAP:** install the official **Godot Google Play Billing** plugin. In Play Console create a one-time in-app product with id `remove_ads` ($2.99). Fill `_plugin_billing_ready`, `_plugin_purchase`, and call `grant_remove_ads()` after a verified purchase (also check owned purchases on startup to restore it).
- Use Google's TEST ad ids until you publish. Never click your own live ads.

## 3. Export
1. Project > Install Android Build Template.
2. Editor Settings > Export > Android: set Android SDK path + JDK 17.
3. Create a keystore (`keytool -genkey -v -keystore release.keystore -alias pixelhorde -keyalg RSA -keysize 2048 -validity 10000`). KEEP IT SAFE. Enter it in Project > Export > Android (release).
4. Export as **.aab** (preset `Android` is included, package `com.pixelanims.pixelhorde`, change it to your own).

## 4. Play Console (Uzbekistan developer)
- Pay the one-time $25 developer fee; complete identity verification.
- Create a merchant/payments profile (Play Console > Download reports > Financial > Set up merchant account) and add a bank account, USD preferred, plus tax info.
- New personal accounts must run a **closed test with 12+ testers for 14 days** before production. Start this early.
- Fill: Data safety (declares ads + purchases), content rating (IARC), ads declaration, target audience (13+ is simplest; avoids Families policy), privacy policy URL (host the text below on GitHub Pages).
- Upload from `store/`: `icon_512.png`, `feature_graphic_1024x500.png`, `screenshot_*.png` (replace with real gameplay screenshots from your phone).

## 5. Store listing text
**Title:** Pixel Horde: Survivor
**Short:** Survive endless pixel hordes. One thumb, 3-minute runs, huge builds.
**Long:** Move with one thumb while your weapons fire automatically. Collect gems, level up, pick powerful upgrades, beat bosses and unlock permanent boosts. Quick runs, easy to learn, hard to put down. Magic bolts, spinning blades, fire aura, frost nova and more.

## 6. Privacy policy (starter)
Pixel Horde uses Google AdMob to show ads and Google Play Billing for purchases. AdMob may collect device identifiers and approximate location to serve ads. We do not collect personal information ourselves. Contact: YOUR_EMAIL.

## 7. Getting downloads (the part that decides revenue)
Revenue needs installs. Post run clips as Shorts/TikTok/Reels (e.g. "boss at 5:00"), use your Pixel Anims channel, link the Play listing, and iterate on retention using Play Console stats. Realistic goal: soft-launch, measure day-1 retention (aim 35%+), then scale what works.
