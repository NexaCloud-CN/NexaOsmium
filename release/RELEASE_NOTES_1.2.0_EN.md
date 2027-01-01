# NexaOsmium 1.2.0 Release Notes

- Application: NexaOsmium for HarmonyOS NEXT
- Client version: 1.2.0
- Kernel version: 1.3.1.0
- Protocol version: 1.3.1.0
- Build date: 2027-01-01
- Official repository: https://github.com/nexacloud-cn/nexaosmium
- Feedback & help: support@nexacloud.cn or https://github.com/nexacloud-cn/nexaosmium/issues
- License: NexaOsmium Noncommercial License 1.0

## Release Package

This release is provided as **source + unsigned HAP**:

- `NexaOsmium-1.2.0-source.zip`
- `NexaOsmium-1.2.0-unsigned.hap` (also bundled at the root of the extracted archive)

The HAP was compiled successfully with **HarmonyOS Command Line Tools 6.1.1** (HarmonyOS 6.1.1 Beta1, API 24) using **hvigor 6.24.1**. The project target and compatible SDK remain **6.0.2 (API 22)**. No `signingConfigs` profile is configured in the project, so the HAP is **unsigned**. Sign it with your own HarmonyOS certificate and profile before installing it on a device.

### Package Contents

```text
NexaOsmium-1.2.0/
├── AppScope/                         App-level configuration and icon resources
├── entry/                            App module (ArkTS sources, C++ sources, resources, native libs)
├── docs/                             Protocol and host documentation
├── hvigor/                           Build configuration
├── preview/                          Static desktop / mobile UI preview page
├── README*.md                        Multilingual project documentation
├── RELEASE_NOTES_1.2.0.md            Chinese release notes
├── RELEASE_NOTES_1.2.0_EN.md         English release notes (this document)
├── NexaOsmium-1.2.0-unsigned.hap     Unsigned HAP package
├── build-profile.json5               Build configuration
├── code-linter.json5                 Linter configuration
├── hvigorfile.ts                     Root build script
├── oh-package.json5                  Project package metadata (version 1.2.0)
└── LICENSE                           License
```

The archive does **not** include the `signing/` directory, `.git`, build caches, or previously signed HAPs. Keep your certificate and profile files secure in your own environment.

## Build Information

- Tool: `hvigorw` from HarmonyOS Command Line Tools
- Command:

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

- Result: `BUILD SUCCESSFUL`
- Output path: `entry/build/default/outputs/default/entry-default-unsigned.hap`
- HAP size: 4,176,038 bytes (about 4.0 MB)
- HAP SHA-256: `E854EB37A060BD1EA4AE76AF56BE0D072BF9D9706D78E5EADEEA2B64A0656A84`
- Build note: the first build failed because `SessionPage.ets` still referenced `C.radius` after the App Lock removal; it was fixed to `12` and the rebuild succeeded.
- Warnings: 206 ArkTS warnings remain (mostly deprecated `showToast` / `router.back` / `getContext` usage and exception-handling hints). They do not block the build.

## What's New in 1.2.0

1. **Desktop shell and pages rebuilt** with a WinUI structure and HarmonyOS Design tokens: NavigationView-style sidebar, title bar, detail-list devices page, two-column connect page, and unified typography, radii, colors and motion.
2. **Mobile pages rebuilt for Harmony Design**: 28vp page titles, 16vp card radii, floating frosted-glass bottom navigation, larger touch targets and smoother page transitions.
3. **Automatic layout mode**: mobile / desktop layout now adapts to window size and aspect ratio, with a new **Settings → Device → Interface mode** option (Auto / Mobile / Desktop).
4. **App Lock removed**: deleted the AppLock service, App Lock page, PinPad component, settings entry and route.
5. **New Beta feature — Tap to share screen**:
   - Path: Settings → Experimental → Tap to share screen
   - Clearly labeled: *Beta feature, not planned for the main release*
   - Implementation: registers `harmonyShare.on('knockShare')` from Share Kit; on a knock, the sender enables host mode and sends an invite link containing its device code and temporary access code through `systemShare.SharedData`; the receiving device opens the `nexaosmium://connect` link and connects through the normal session flow
   - Requirements: both HarmonyOS devices must be awake and unlocked with Huawei Share enabled; the sender grants screen-capture permission on first connection; the receiver must open the invite link with NexaOsmium
6. **Version info updated**: client 1.2.0, kernel 1.3.1.0, protocol 1.3.1.0, build date 2027-01-01. Settings and About keep the version info, add the 1.2.0 changelog, and include a New Year greeting.
7. **Project repository migrated** to `github.com/nexacloud-cn/nexaosmium`; in-app GitHub, issue and feedback links plus all multilingual READMEs were updated.
8. **Display and motion fixes**: fixed layout issues in the desktop/mobile previews and connect form, added missing icon definitions, and improved anti-aliasing and transitions.

## Signing and Installation

1. Sign `NexaOsmium-1.2.0-unsigned.hap` with your HarmonyOS signing certificate and profile.
2. Install the signed HAP on a HarmonyOS NEXT device using your normal deployment flow (DevEco Studio, `hdc install`, or an authorized distribution channel).

To rebuild from source:

```bash
hvigorw assembleHap --mode module -p product=default -p module=entry@default --no-daemon
```

Unsigned output:

```text
entry/build/default/outputs/default/entry-default-unsigned.hap
```

## Known Limitations

- The bundled HAP is unsigned and must be signed before installation.
- **Tap to share screen** is a Beta feature and requires `SystemCapability.Collaboration.HarmonyShare`. If the receiving device hands the custom-scheme link to a browser instead of NexaOsmium, an App Linking domain must be configured for true one-step opening.
- Host screen capture requires system authorization; screen capture callbacks may not work on emulators, so verify on a real device.
- License: NexaOsmium Noncommercial License 1.0 allows noncommercial use, modification and redistribution with notices preserved. Publishing or distributing installation packages through app stores, marketplaces, software sharing sites or similar channels without written authorization from NexaCloud is prohibited.

## New Year Greeting

Happy New Year to everyone!
