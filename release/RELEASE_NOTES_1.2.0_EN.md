# NexaOsmium 1.2.0 — What's New

- Client version: 1.2.0
- Kernel / protocol version: 1.3.1.0
- Build date: 2027-01-01

## Changes

- Rebuilt the desktop UI with a WinUI-style layout and HarmonyOS Design visual tokens: sidebar navigation, title bar, device list, two-column connect page, unified typography, radii, colors and motion.
- Rebuilt the mobile UI for Harmony Design: larger page titles, softer card corners, floating frosted-glass bottom navigation, larger touch targets and smoother transitions.
- Added automatic mobile/desktop layout switching based on window size and aspect ratio, plus a new **Settings → Device → Interface mode** option (Auto / Mobile / Desktop).
- Removed the App Lock feature, including its service, page, PIN pad, settings entry and route.
- Added Beta feature **Tap to share screen** (Settings → Experimental → Tap to share screen): uses Share Kit knock-share to send a screen-sharing invite; the receiving device opens the invite link and connects directly to the host session. Labeled as a Beta feature not planned for the main release.
- Updated version information: client 1.2.0, kernel 1.3.1.0, protocol 1.3.1.0, build date 2027-01-01. Settings and About now include the 1.2.0 changelog and a New Year greeting.
- Migrated the project repository to `github.com/nexacloud-cn/nexaosmium` and updated all in-app GitHub, issue and feedback links and multilingual READMEs.
- Fixed UI display and layout issues in the desktop/mobile previews and connect form, added missing icon definitions, and improved anti-aliasing and animations.

Happy New Year!
