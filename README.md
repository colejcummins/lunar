# Lunar

A minimal, dark-mode iOS app for setting **daily Screen Time limits** on apps, categories, and websites — then blocking them with Managed Settings shields once the budget is used. Built as a personal, open-source alternative to apps like Refocus.

Lunar uses Apple’s Screen Time stack:

| Framework | Role |
| --- | --- |
| **FamilyControls** | Individual authorization + `FamilyActivityPicker` selections (opaque tokens) |
| **DeviceActivity** | Daily schedule + per-limit usage thresholds; usage report extension |
| **ManagedSettings** | Shields apps / web domains when a threshold is hit |

> **Physical device required.** Family Controls / Device Activity / Managed Settings do **not** work meaningfully in the Simulator.

---

## Requirements

- macOS with **Xcode 15+** (iOS 17 SDK)
- A physical iPhone or iPad on **iOS 17+**
- An Apple Developer account (free for device debug; paid for TestFlight / App Store)
- The **Family Controls** capability enabled on your App ID(s)

### Family Controls entitlement (distribution)

`com.apple.developer.family-controls` is a **restricted** entitlement. For local development Xcode can usually provision it when you enable the capability. For **TestFlight or App Store**, you must request approval from Apple (Developer → Certificates, Identifiers & Profiles → Identifiers → your App ID → Additional Capabilities → Family Controls, or via the entitlement request form Apple documents for Screen Time API distribution).

Without that approval, Archive / distribution builds will fail signing even if Debug on a personal team works.

---

## Open / generate the project

The repo includes a ready-to-open Xcode project **and** an XcodeGen spec.

### Option A — open directly

```bash
open Lunar.xcodeproj
```

### Option B — regenerate with XcodeGen (recommended if you rearrange targets)

```bash
brew install xcodegen   # if needed
xcodegen generate       # reads project.yml → Lunar.xcodeproj
open Lunar.xcodeproj
```

You can also re-run the checked-in generator (no macOS-only binary required to *author* the project file):

```bash
python3 Scripts/generate_xcodeproj.py
```

---

## Configure signing, bundle IDs, and App Group

Placeholders are intentionally generic:

| Target | Bundle ID |
| --- | --- |
| Lunar (app) | `com.example.lunar` |
| LunarShared | `com.example.lunar.sharedkit` |
| LunarMonitor | `com.example.lunar.monitor` |
| LunarReport | `com.example.lunar.report` |
| LunarShieldConfiguration | `com.example.lunar.shield-configuration` |
| LunarShieldAction | `com.example.lunar.shield-action` |
| App Group | `group.com.example.lunar.shared` |

**Change these before shipping:**

1. In Xcode → each target → **Signing & Capabilities**
   - Set your **Team**
   - Rename bundle identifiers to your reverse-DNS
   - Ensure **Family Controls** and **App Groups** are present on the app + extensions that need them
2. Update the App Group string in **every** `.entitlements` file **and** in  
   `LunarShared/Sources/LunarConstants.swift` (`appGroupID`) so they stay identical.
3. If you use `project.yml`, update bundle IDs there too and re-run `xcodegen generate`.

---

## Run on a device

1. Select the **Lunar** scheme and your physical device.
2. Build & run.
3. Tap **Allow Screen Time** and approve with Face ID / Touch ID / passcode.
4. Create a limit: pick apps / categories / websites, set daily minutes, save.
5. Use those apps until the threshold fires — the Device Activity Monitor extension applies shields; the custom Shield Configuration UI appears when you open a blocked app/site.
6. Limits reset at local midnight (new `DeviceActivity` interval).

**Tips**

- After changing limits, Lunar re-registers monitoring automatically.
- `includesPastActivity: true` means usage earlier today already counts toward a newly created limit.
- Device Activity caps how many threshold events you can monitor at once; keep the number of enabled limits modest (on the order of a couple dozen).
- Check **Settings → Screen Time → [Apps with Screen Time Access]** if authorization was revoked.

---

## Architecture

```
Lunar.app
├── LunarShared.framework     # limits store, monitoring helpers, shield helper (App Group)
├── LunarMonitor.appex        # DeviceActivityMonitor — threshold → shield, midnight → clear
├── LunarReport.appex         # DeviceActivityReport — today’s app/site usage UI
├── LunarShieldConfiguration.appex
└── LunarShieldAction.appex   # primary button dismisses the shield sheet
```

**Data flow**

1. App saves `UsageLimit` values (name, minutes, encoded `FamilyActivitySelection`) into the App Group.
2. `MonitoringService` starts a repeating daily `DeviceActivitySchedule` (00:00–23:59) with one `DeviceActivityEvent` per enabled limit.
3. When `eventDidReachThreshold` fires, `LunarMonitor` marks that limit blocked and unions its tokens into a named `ManagedSettingsStore` (`lunar`).
4. At interval start/end (day boundary), blocked state and shields are cleared.
5. The main app embeds `DeviceActivityReport` with context `LunarUsage`; `LunarReport` renders durations.

---

## UI

Dark-only (`UIUserInterfaceStyle = Dark`, `.preferredColorScheme(.dark)`). Near-black background, off-white type, a single muted silver accent. The shield screen mirrors the same palette.

---

## License

MIT — see [LICENSE](LICENSE).
