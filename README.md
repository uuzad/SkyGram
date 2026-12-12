# AppleTok

AppleTok is an independent iOS app project. The GitHub repository is temporarily named **SkyGram** and will be renamed later.

## Current status

The starter SwiftUI app and an automated unsigned IPA build workflow are being prepared. This repository does not contain TikTok's proprietary source code or private APIs.

## Build artifact

After the GitHub Actions workflow completes, download the `AppleTok-unsigned-ipa` artifact from the workflow run. The IPA is unsigned and must be signed with a compatible certificate/install method before it can run on a device.

## Project structure

- `AppleTok/App/AppleTokApp.swift` — app entry point
- `AppleTok/App/ContentView.swift` — starter interface
- `project.yml` — XcodeGen project definition
- `.github/workflows/ios-build.yml` — automated iOS build

## Build locally

Requires macOS, Xcode, and XcodeGen:

```sh
xcodegen generate
xcodebuild -project AppleTok.xcodeproj -scheme AppleTok -configuration Release -sdk iphoneos -derivedDataPath build CODE_SIGNING_ALLOWED=NO build
mkdir -p Payload
cp -R build/Build/Products/Release-iphoneos/AppleTok.app Payload/
(cd Payload/.. && /usr/bin/zip -r AppleTok-unsigned.ipa Payload)
```
