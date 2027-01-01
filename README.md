# NexaOsmium for HarmonyOS NEXT

**English** | [简体中文](README.zh-Hans.md) | [繁體中文](README.zh-Hant.md) | [日本語](README.ja.md) | [한국어](README.ko.md) | [Français](README.fr.md) | [Deutsch](README.de.md) | [Español](README.es.md) | [Русский](README.ru.md) | [Português](README.pt.md)

**NexaOsmium** is a third-party community project for Osmium, dedicated to building the best Osmium client on HarmonyOS NEXT. Built with **ArkTS** and **ArkUI**, it connects to official Osmium accounts and signaling services. The application itself is operated and maintained by **NexaCloud**, the kernel is maintained by **Osmium Team**, and the project participates in the **SinoFlare NorthStar Initiative**.

- Application name: **NexaOsmium**
- Client version: **1.2.0**
- Kernel version: **1.3.1.0**
- Protocol version: **1.3.1.0**
- Official GitHub: [github.com/nexacloud-cn/nexaosmium](https://github.com/nexacloud-cn/nexaosmium)
- Official website: none
- Operator & maintainer: **NexaCloud** (application) · **Osmium Team** (kernel)
- Feedback & help: **support@nexacloud.cn** or [GitHub Issues](https://github.com/nexacloud-cn/nexaosmium/issues)
- License: **NexaOsmium Noncommercial License 1.0** (see [LICENSE](LICENSE))
- A project participating in the **SinoFlare NorthStar Initiative**

## Features

- **First-launch onboarding**: language selection (HarmonyOS-style circular radio buttons with search, covering 10 languages) → device form selection (phone, tri-fold, PC, foldable PC, tablet). The choice is persisted and can be changed in Settings; no splash animation or welcome page is shown on launch.
- **Device-form adaptation**: PC and foldable PC use a Windows-style layout (sidebar + title bar); tri-fold, tablet and phone reflow adaptively by window width and fold state.
- **Visual design**: Ink & Paper monochrome editorial style — warm charcoal `#111110` / warm paper `#F1EFE9` dual themes; no high-saturation accent colors; primary actions are flat ink-inversion buttons (ivory fill with dark text in dark theme, near-black fill with paper text in light theme), with hairline borders and tightened radii (buttons 10, chips 6, cards 12), keeping only muted semantic colors for status dots and error hints; geometric “N” logo and a full app icon set; all icons use `SymbolGlyph` (`sys.symbol.*`, mapped through `Icons.ets`).
- **Real account flows**: sign in, sign up, email verification codes, password reset, two-factor authentication (2FA), passkey sign-in, passkey management and CAPTCHA challenges, all backed by official Osmium APIs.
- **Third-party linking and sign-in**: sign in with Google / QQ / WeChat, and link or unlink third-party accounts in “Me”; authorization completes in the system browser and the app polls for the result automatically. Binding status and available providers are returned live by the server.
- **Real streaming**: WSS signaling, UDP transport, AES-256-GCM encrypted media and native video decoding; device discovery, pairing, connection history and quick launch all use real official data. The session provides a control center (quality presets, audio forwarding, disconnect) and a bottom toolbar (touch control, keyboard, request keyframe refresh, controls, disconnect).
- **App lock**: off by default; can be enabled in Settings. The 4-digit PIN is stored only on the device and never uploaded. Keys are derived with PBKDF2-SHA256 (100,000 iterations) and a random salt, with built-in failed-attempt limits, cooldown lockout and automatic legacy hash upgrade.
- **Stylus pressure detection**: “Settings → Controls & Input → Stylus pressure” provides a pressure test canvas based on native HarmonyOS touch events, showing input source (stylus / finger / mouse / other), normalized pressure and peak, raw pressure, tilt angles and coordinates in real time, with stroke width varying by pressure. Actual pressure depends on the device and a compatible stylus; the Osmium streaming protocol does not yet define a pressure field.
- **QR scanning**: HarmonyOS Scan Kit camera preview and gallery recognition, plus manual device-code entry.
- **Multilingual**: 简体中文, 繁體中文, English, 日本語, 한국어, Français, Deutsch, Español, Русский, Português — switching takes effect immediately.

## Version Information

| Component | Version |
| --- | --- |
| NexaOsmium | 1.2.0 |
| Osmium kernel | 1.3.1.0 |
| Protocol version | 1.3.1.0 |
| License | NexaOsmium Noncommercial License 1.0 |

## Changelog

### 1.2.0

1. Desktop shell and pages rebuilt with a WinUI structure and HarmonyOS Design tokens: NavigationView sidebar, title bar, detail-list devices page, two-column connect page, refreshed typography, radii and motion.
2. Mobile pages rebuilt for Harmony Design: 28vp page titles, 16vp cards, translucent blurred bottom dock, larger touch targets and smoother page transitions.
3. Layout mode now adapts automatically to window size and aspect ratio, with a new “Interface mode” setting (Auto / Mobile / Desktop).
4. Removed the local App Lock feature (AppLock service, AppLock page and PinPad) and its settings entry and route.
5. Added Beta feature “Tap to share screen”: uses Share Kit harmonyShare knock-share to send a screen-sharing invite; receiving devices open the invite link and connect through the normal session flow. Marked as Beta and not planned for the main release.
6. Updated version info: client 1.2.0, kernel 1.3.1.0, protocol 1.3.1.0, build date 2027-01-01; added the 1.2.0 changelog and New Year greeting in Settings and About.
7. Project repository moved to `github.com/nexacloud-cn/nexaosmium`; in-app GitHub, issue and feedback links updated.
8. Fixed display and layout issues found in the desktop/mobile previews and connection form; added missing icon definitions and improved anti-aliasing.

### 1.1.0

1. Rebranded as NexaOsmium with a new logo, app name, splash and login page.
2. Rebuilt the UI of all pages and unified the light / dark design language.
3. Added first-launch onboarding: global language selection → device form selection.
4. Adapted layouts to device form; PC form uses a Windows-style sidebar and title bar.
5. Redesigned the app lock with stronger security (PBKDF2-SHA256, failed-attempt limits and cooldown lockout).
6. Ported the registration, password reset, 2FA and passkey flows from the GitHub Android version (real APIs).
7. Added third-party account linking and sign-in (Google / QQ / WeChat, real OAuth flows).
8. HarmonyOS Design components: system controls, hairline dividers, flat full-width bottom tab bar, unified light / dark themes and secondary pages.
9. Updated project information and multilingual copy.
10. Fixed bottom navigation overlap: reserved safe height for the system gesture area and bottom padding for all four tabs, so the navigation bar is always visible and never covers content.
11. Pure black / pure white monochrome visuals: dark `#000000`, light `#FFFFFF` canvas, neutral gray cards and hairline dividers, with a single cobalt accent only for buttons, switches and links; removed all decorative gradients, glows, blurred blobs and colored shadows; bottom navigation became a flat full-width tab bar.
12. The registration page now shows a clear notice when server-side registration is closed and offers Google sign-in (the server currently only enables Google OAuth; the email registration endpoint returns closed).
13. Tabs support horizontal swipe switching; bottom navigation stays fixed and syncs the selected state in real time; content automatically avoids the system gesture area.
14. Added the “Stylus pressure” test page (Settings → Controls & Input): identifies the stylus input source via ArkUI touch events, shows pressure percentage, peak pressure, raw pressure (0–65535), tilt X/Y and coordinates in real time, and adjusts canvas stroke width by pressure; finger input draws normally and reports that no stylus is detected. Because the Osmium streaming protocol has no pressure field, pressure is currently detected and displayed locally only.
15. Visual and interaction redesign: removed the splash animation and first-launch welcome page; introduced the warm charcoal / warm paper palette with an ember orange design system, redrew the geometric “N” logo and the full app icon set; rebuilt the device action sheet (“Connect to device” primary action + grouped secondary actions), sidebar and top bar; redid the streaming session HUD, control center panel, bottom toolbar, keyboard input bar and connecting / error / disconnect screens; replaced the unimplemented “Screenshot” entry in the session toolbar with a real, working “Refresh” (re-requesting keyframes from the host); removed microphone / clipboard placeholder toggles in the control panel that had no protocol implementation; unified switch accents in Settings to ember orange; removed leftover hard-coded cold blue colors across pages.
16. Third visual redesign “Ink & Paper”: completely removed ember orange and other high-saturation accents and gradients; the interface became a monochrome editorial layout; primary actions unified as flat ink-inversion buttons (left-aligned label + trailing arrow; ivory fill in dark theme, near-black fill in light theme); cards and sheets tightened to 10–12 radii with hairline borders; switches, sliders, segmented controls, radio buttons, step indicators and bottom navigation active states all became neutral ink; error / success hints became neutral outlined bars with muted semantic icons; Settings, Me, About, Login, Register, Forgot Password, 2FA, Passkeys, App Lock, QR Scan, Host, Stylus pressure and Message Center were all converted to monochrome; GitHub links in “About” and the help entry were updated to `github.com/nexacloud-cn/nexaosmium`.
17. License and documentation update: switched from MIT to the **NexaOsmium Noncommercial License 1.0** (noncommercial use, modification and redistribution permitted with notices kept; publishing or distributing through app stores, marketplaces, package managers, software sharing sites or similar channels is prohibited unless separately authorized in writing by NexaCloud; the Additional Restriction takes precedence over any conflicting provision). Added a multilingual README with English as the default and translations for 10 languages, and updated the in-app About page and multilingual license text.
18. Project information update: the official repository is now github.com/nexacloud-cn/nexaosmium; clarified that NexaOsmium is a third-party community project for Osmium aiming to be the best Osmium client on HarmonyOS NEXT, that the application is operated and maintained by NexaCloud, the kernel is maintained by Osmium Team, and the project participates in the SinoFlare NorthStar Initiative; removed the website entry and added a Feedback & Help dialog (email support@nexacloud.cn or GitHub Issues); added the Afdian support link in the README only (not shown in the app); expanded the license Additional Restriction to cover APK, HAP, IPA, APPX/MSIX and any other installation package as well as software sharing sites, and to state that listing on app stores without NexaCloud's authorization is prohibited.

## Build Environment

- HarmonyOS NEXT SDK 6.0.2 (API 22) or later
- HarmonyOS command-line build tools (hvigor)
- Node.js 18+

## Build

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

The unsigned package is output to:

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

Sign the package with your own HarmonyOS signing certificate and profile before installing it on a device.

## Project Structure

```text
AppScope/                     App-level configuration and icon resources
entry/src/main/ets/
  common/                     Theme, icon mapping, i18n, responsive layout
  components/                 Shared UI components and first-launch onboarding
  models/                     Account, device, session and API data models
  pages/                      Pages (home, session, settings, about, language, app lock, ...)
  services/                   Osmium API, device identity, session control and host services
  services/proto/             Protocol implementation (wire, crypto, UDP, signaling)
  views/                      Main tab views
entry/src/main/resources/     Icons and static resources
docs/                         Protocol and host documentation
```

## Security and Privacy

- The repository contains no account credentials, access tokens, device keys, host names or device codes.
- Login state and pairing keys are generated at runtime and stored only in the app sandbox (HarmonyOS Preferences).
- The app lock PIN is stored only as a salted derived hash on the device and is never uploaded.
- The client connects only to official Osmium endpoints and contains no telemetry or third-party analytics.

## Development & Operations

- **NexaCloud** — application operation and maintenance — [github.com/nexacloud-cn/nexaosmium](https://github.com/nexacloud-cn/nexaosmium)
- **Osmium Team** — kernel maintenance
- A project participating in the **SinoFlare NorthStar Initiative**

## Feedback & Help

- Email: [support@nexacloud.cn](mailto:support@nexacloud.cn)
- GitHub Issues: [github.com/nexacloud-cn/nexaosmium/issues](https://github.com/nexacloud-cn/nexaosmium/issues)
- Support the project: [Afdian — ifdian.net/a/singapore](https://ifdian.net/a/singapore) (listed in the README only; not shown in the app)

## License

Licensed under the **NexaOsmium Noncommercial License 1.0**. The full English license text is in [LICENSE](LICENSE).

- Noncommercial use, modification and redistribution are permitted, provided the copyright and license notices are kept.
- **Additional Restriction — Application Store, Marketplace, Package and Software Sharing Site Distribution**: notwithstanding any other provision of this license, you may not publish, distribute or make available the software or any derivative work in any form — including but not limited to APK, HAP, IPA, APPX/MSIX or any other installation package — through any application store, application marketplace, package manager, software sharing site, download portal, repository or similar distribution channel. This prohibition includes, but is not limited to:
  - Huawei AppGallery
  - Google Play Store
  - Apple App Store
  - F-Droid
  - Amazon Appstore
  - Any third-party APK, HAP, IPA or other package hosting site, software sharing site, download portal, repository or marketplace (including free and paid software sharing sites)
- This prohibition applies regardless of whether the distribution is free of charge or for commercial purposes. Any distribution through such channels requires separate written authorization from NexaCloud (the copyright holder). For the purposes of this Additional Restriction, the copyright holder is NexaCloud. Without NexaCloud's authorization, listing this project on any app store is prohibited.
- Precedence: in the event of any conflict between this Additional Restriction and any other provision of this license, this Additional Restriction controls.

## Disclaimer

NexaOsmium is a community client for the Osmium ecosystem. Use it only to access devices and accounts that you own or are explicitly authorized to access.
