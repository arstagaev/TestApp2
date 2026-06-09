# TestApp2

This repository keeps the generated Xcode project out of source control. The project is generated locally from `project.yml` using XcodeGen.

## Generate Xcode project

### Install XcodeGen

```bash
brew install xcodegen
```

This works on Intel and Apple Silicon Macs when Homebrew is installed correctly and `xcodegen` is available in `PATH`.

### Generate project

```bash
bash scripts/generate_xcodeproj.sh
open TestApp2.xcodeproj
```

### Run on Simulator

Use scheme:

```text
TestApp2
```

Use configuration:

```text
Debug Simulator
```

No paid Apple Developer Program is required for iOS Simulator or visionOS Simulator.

### Run on a real device

Create local signing config:

```bash
cp Config/Signing.local.example.xcconfig Config/Signing.local.xcconfig
```

Edit:

```xcconfig
DEVELOPMENT_TEAM = YOUR_PERSONAL_TEAM_ID
BUNDLE_ID_SUFFIX = .dev.yourname
```

Then regenerate:

```bash
bash scripts/generate_xcodeproj.sh
```

Use configuration:

```text
Debug Device
```

Physical device builds normally require an Apple Account or Personal Team in Xcode.

### Release / TestFlight / App Store

Lead creates local release config:

```bash
cp Config/Signing.release.example.xcconfig Config/Signing.release.xcconfig
```

Edit release signing values locally, including the production bundle identifier, Team ID, signing identity, provisioning profile, and any private release entitlements.

Then regenerate:

```bash
bash scripts/generate_xcodeproj.sh
```

Archive using:

```text
Release
```

Never commit local signing files.

### Public repo audit

Before pushing public changes:

```bash
bash scripts/audit_public_repo.sh
```

## Notes for maintainers

The committed default bundle identifier is a public-safe placeholder. Replace it in local release config with the stable production bundle identifier before archiving.

The original project enabled app sandbox and user-selected read-only file access. Those generic entitlements are committed in `Entitlements/Debug.entitlements` and `Entitlements/Release.example.entitlements`. Add private app groups, iCloud containers, associated domains, push capabilities, or keychain access groups only in ignored local entitlement files.
