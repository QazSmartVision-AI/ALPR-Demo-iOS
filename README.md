<div align="center">

<img src="https://github.com/user-attachments/assets/68c41b0f-2298-420b-b847-31165faaa502" alt="QazSmartVision.AI" width="480">

# Vehicle Recognition SDK — iOS sample

**Vehicle and license plate recognition for iOS.**<br>
Everything runs on the device, with no network connection.

![iOS 16+](https://img.shields.io/badge/iOS-16%2B-000000?logo=apple&logoColor=white)
![Arch](https://img.shields.io/badge/arch-arm64%20%7C%20x86__64%20(simulator)-blue)
![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)
![On-device](https://img.shields.io/badge/runs-100%25%20on--device-success)

[SDK highlights](#sdk-highlights) · [Sample app](#sample-app) · [Requirements](#requirements) · [Build and run](#build-and-run) · [Using the SDK](#using-the-sdk-in-the-demo) · [Licenses](#licenses)

</div>

## SDK highlights

- 🚗 **Vehicles and plates.** Finds the vehicles and the plates in a photo or a camera frame, and reads the plate text.
- 🎛️ **Only what you need.** Detection and plate reading always run. Colour, make and model, body style and plate
  country are optional, so each one costs time only when you ask for it.
- 🔍 **Plates inside vehicles.** Keep every plate, or only the plates that sit inside a detected vehicle.
- ⚡ **Fast.** The models load once. After that, each call runs on the phone, fast enough for the live camera.
- 🔒 **Private and offline.** Images never leave the device. There's no server and no network connection to depend on.
- 🧩 **Easy to integrate.** One AAR on Android or one XCFramework on iOS, with no other dependencies. A small API
  that you call from Kotlin, Java or Swift.
- 📱 **Wide device support.** Android 7.0 (API 24) or later, and iOS 16 or later on iPhone and iPad. The Android
  library also includes x86 and x86_64 for emulators.

## Sample app

This repository contains the Vehicle Recognition SDK (`Frameworks/ALPRSDK`, which wraps `ALPRSDK.xcframework`) and one
sample app, **Vehicle Recognition Demo** (`ALPRDemo.xcodeproj`). Point the camera at traffic, or pick a photo, and see
the vehicles and plates the SDK finds.

<p align="center">
  <img src="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/videos/ios-preview.gif" width="640" alt="iOS demo detecting vehicles and reading license plates in highway traffic">
</p>

The sample apps share the same interface. In the gallery example below, the app detects three vehicles and reads one license plate.

<p align="center">
  <a href="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-home.png"><img src="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-home.png" width="24%" alt="ALPR Demo home screen with live camera and gallery options"></a>
  <a href="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-gallery.png"><img src="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-gallery.png" width="24%" alt="Gallery result showing three vehicles and plate 7497"></a>
  <a href="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-settings.png"><img src="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-settings.png" width="24%" alt="Vehicle and plate settings with confidence thresholds"></a>
  <a href="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-quickstart.png"><img src="https://raw.githubusercontent.com/QazSmartVision-AI/ALPR-SDK-Android-iOS/91f0c14d40bf54bc3733f134b49e3fbed6494c8a/docs/screenshots/ios-quickstart.png" width="24%" alt="Quickstart guide with Swift integration code"></a>
</p>

## Requirements

- Xcode 15 or later, with the iOS 16 SDK
- An iPhone or iPad with iOS 16 or later

The demo is written in Swift and SwiftUI. The live camera needs a real device; the iOS Simulator runs the rest of the
demo, and shows "The camera is not available on this device." on the live screen.

## Build and run

1. Clone the repository and open `ALPRDemo.xcodeproj` in Xcode.
2. For a device, set your signing team under **Signing & Capabilities**.
3. Pick a device or a simulator, and press **Run**.

From a terminal:

```sh
xcodebuild -project ALPRDemo.xcodeproj -scheme ALPRDemo -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17e' build CODE_SIGNING_ALLOWED=NO
```

## Using the SDK in the demo

The demo links the local package in `Frameworks/ALPRSDK`, which wraps the XCFramework.

- **One engine.** `ALPRStore` creates the engine once, and every screen shares it. The SDK checks the license when
  the engine is created. A failed check leaves no engine, so the next call checks again.
- **Background calls.** Recognition is called from background tasks. The SDK serialises its calls, so the screens can
  share one engine.
- **Settings.** `AppSettings` reads and writes the settings. The live camera reads them on every frame, and the
  gallery reads its photo again when a setting has changed.

## Licenses

The SDK needs a license to run. Get a license for your app (below), then pass it to `ALPR(license:)` as a string
that starts with `QSVL1.`. The license is for your app's bundle identifier. The sample apps include a development
license, so they run as soon as you build them.

**Free 30-day trial (self-service).** Sign up at [lic.qazsmartvision.com](https://lic.qazsmartvision.com/)
with your company name and work email. The sign-in code arrives by email. Then:

1. Choose **ALPR SDK**, and **iOS**.
2. Enter your bundle identifier, for example `com.yourcompany.yourapp`. You can enter several, one per line or
   separated by commas, or a prefix ending in `.*` to cover every ID under it.
3. Click **Generate trial license**. The key appears in a dialog. Copy it, and it stays under
   **License history**. Download the `.txt` file if you prefer.

**Perpetual license (paid).** For a license with no expiry date, or for longer terms, email
[info@qazsmartvision.com](mailto:info@qazsmartvision.com) with your company, the platforms you need, and your bundle
identifiers. Our team issues the license after payment.

### Licenses in the samples

The demo reads its license in three steps:

1. `ALPRDemo/Licenses.plist` holds one entry per bundle identifier:

   ```xml
   <key>ai.qazsmartvision.alpr.demo.ios</key>
   <string>QSVL1.…</string>
   ```

2. `ALPRStore.license` reads the entry for the app's bundle identifier.

3. `ALPRStore.shared()` passes it to `ALPR(license:)` the first time the engine is needed, on a background task.

## Support

Questions about the SDK, licenses or the samples: [info@qazsmartvision.com](mailto:info@qazsmartvision.com).
