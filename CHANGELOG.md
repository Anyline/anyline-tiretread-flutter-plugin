## 17.1.0

### Added

- `TreadResultRegion.initInch32nds` creates a region from a tread depth in 32nds of an inch. Use it to send a correction that the user entered in 32nds.

### Fixed

- Tread depth corrections entered in inches or 32nds of an inch were sent to the backend as 0 mm or as the scanned value. This happened when a region was created with only `valueInch` or `valueInch32nds`, or when one of them was changed after the scan. Now changing either one also updates `valueMm`, which is the value that is sent. The inch values are now calculated the same way as in the Android and iOS SDKs.

### Dependencies

Tire Tread SDK 17.0.0 (unchanged): [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#17-0-0-2026-12-14).

## 17.0.0

### Breaking Changes

- **Minimum Flutter version raised to 3.27.0 (Dart 3.6.0).** The plugin declared Flutter 3.3.0 before, but its Dart constraint already required Flutter 3.24.4.

  **Migration Required**:
  - Upgrade your app to Flutter 3.27.0 or later.
  - If your app stays on a Flutter version older than 3.27.0, it cannot upgrade to this release. `flutter pub get` keeps it on the last plugin version that supports its Flutter version.

- **[Android] Minimum Kotlin version raised to 2.2** (was 2.0.21). The bundled Anyline Tire Tread SDK 17.0.0 uses Ktor 3.6.2, which needs Kotlin 2.2 or later.

  **Migration Required**:
  - In `android/settings.gradle`, set the version of the `org.jetbrains.kotlin.android` plugin to 2.2 or later, for example `id "org.jetbrains.kotlin.android" version "2.2.21" apply false`. Apps created with Flutter 3.38 or later already use Kotlin 2.2 or later.
  - With an older Kotlin, the Android build stops with `anyline_tire_tread_plugin needs Kotlin 2.2 or later on Android`.

### Added

- Tire Sidewall scan events. `TireSidewallPlugin.scan` takes an optional `onEvent` callback that receives `TswCameraStarted` when the camera shows its first frame and `TswScannerClosed` once the scanner is gone and the camera is released. From `TswScannerClosed` on, your app can open the camera again, for example to start the next scan. Calls without `onEvent` behave as before. See "Scan events" in the README.
- [iOS] Swift Package Manager support. With Swift Package Manager on, the default since Flutter 3.44, Flutter adds the plugin as a Swift package and no longer warns that the plugin lacks Swift Package Manager support. The plugin resolves the SDK through the [Anyline Tire Tread Swift package](https://github.com/Anyline/anyline-tiretread-spm-module) at the exact SDK version it ships with. CocoaPods keeps working as before.

### Changed

- Updated the bundled Anyline Tire Tread SDK to 17.0.0 (Android & iOS). It uses Ktor 3.6.2 and no longer brings OkHttp into your Android app. Its changes are listed in this section.
- [iOS] Your app now includes the privacy manifests of the plugin and of the bundled Tire Tread SDK, with Swift Package Manager and with CocoaPods. The plugin's manifest declares no tracking, no collected data and no required-reason APIs. The SDK's manifest declares the data the SDK can collect, so App Store Connect no longer reports missing API declarations for it. After updating, review your app's privacy report in Xcode. See [iOS Privacy Manifest](https://documentation.anyline.com/tiretreadsdk-component/latest/advanced/ios-privacy-manifest.html).

### Deprecated

- The Classic appearance (`Appearance.Classic`, or `"appearance": "Classic"` in a JSON config) is deprecated and will be removed in the next major release. Use `Neon`, the default. Classic keeps working until it is removed; Dart code that uses `Appearance.Classic` gets a deprecation warning.

### Fixed

- [Android] Fixed the Tire Sidewall Scanner failing right after the camera opened in release builds made with Android Gradle Plugin 9 and R8 ("Couldn't find TensorFlow Lite runtime's InterpreterFactoryImpl class"). The bundled Tire Tread SDK now ships the R8 rules TensorFlow Lite needs.

### Security

- The bundled Tire Tread SDK 17.0.0 uses Ktor 3.6.2, which fixes CVE-2024-49580, CVE-2025-29904 and the Ktor CVEs published in 2026. Dependency scanners reported the first two for earlier versions.

### Dependencies

Tire Tread SDK 17.0.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#17-0-0-2026-12-14).

## 16.2.0

### Added

- BETA: Added `sendShoulderWearFeedback` to send user corrected shoulder wear results for the left and the right shoulder, each as a `ShoulderWear`. It works whether or not `shoulderWearEnabled` is set. See [User Corrected Shoulder Wear (BETA)](https://pub.dev/packages/anyline_tire_tread_plugin#user-corrected-shoulder-wear-beta) in the README.

### Changed

- Updated the bundled Anyline Tire Tread SDK to 16.2.0 (Android & iOS). Its changes are listed in this section.

### Dependencies

Tire Tread SDK 16.2.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#16-2-0-2026-11-05).

## 16.1.0

### Added

- BETA: Added a shoulder wear estimate to the result, enabled with the new `shoulderWearEnabled` argument of `initialize` (off by default). The first and the last `TreadResultRegion` in `TreadDepthResult.regions` carry a `shoulderWear` with `isWorn`, an estimate of whether the tire shoulder next to that region is probably worn. It is `null` on the middle regions, on the global result, when it is not enabled, and when there is no estimate. See [Shoulder wear (BETA)](https://pub.dev/packages/anyline_tire_tread_plugin#shoulder-wear-beta) in the README.
- Added `DistanceIndicatorConfig` texts for the distance messages of the Neon UI, so they can be localized: `textKeepDistanceMetric` and `textKeepDistanceImperial` before the scan, `textKeepDistanceSuffixMetric` and `textKeepDistanceSuffixImperial` after `textMoveAway` / `textMoveCloser` during the scan, and `textIncorrectDistance`. When a text is not set, the scan screen shows the same text as before.

### Changed

- Updated the bundled Anyline Tire Tread SDK to 16.1.0 (Android & iOS). Its changes are listed in this section.
- Changed the reported error for failed frame uploads in tread depth scans. When a frame upload fails because of the network (for example a timeout or no connection), the `SdkError` now has `ErrorType.networkError` and `ErrorCode.uploadFailed`. Before, it had `ErrorType.scanError` and `ErrorCode.internalError`. If you show a message per error code, check how you handle `ErrorCode.uploadFailed`. Backend measurement errors still report `ErrorCode.measurementError`.

### Fixed

- Fixed tread depth scans failing with `NO_IMAGES_UPLOADED` on slow connections. Since 15.0.0, a scan failed if no frame had finished uploading when the scan countdown ended, even though the uploads were still running. An upload that takes longer than `uploadTimeoutMillis` still fails the scan. A scan that captured no frames still fails with `NO_IMAGES_UPLOADED`.

### Dependencies

Tire Tread SDK 16.1.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#16-1-0-2026-11-02).

## 16.0.0

### Breaking Changes

- **Minimum iOS version raised from 13.4 to 15.0** (iOS). Xcode 27 rejects deployment targets below 15.0, so the plugin now declares 15.0.

  **Migration Required**:
  - Set your app's iOS deployment target to 15.0 or later, in the Runner target and in your `Podfile` (`platform :ios, '15.0'`).
  - If your app must support iOS versions below 15.0, stay on 15.5.0.

### Changed

- Updated the bundled Anyline Tire Tread SDK to 16.0.0 (Android & iOS). Notable SDK changes:
  - [iOS] Fixed landscape scanning in apps built with Xcode 27 and running on iOS 27.
  - [iOS] Fixed the scan screen closing when the app lost focus before a scan had started.
  - [iOS] Fixed the torch staying on after closing the scan screen shortly after opening it.

### Dependencies

Tire Tread SDK 16.0.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#16-0-0-2026-09-30).

## 15.5.0

### Changed

- Updated the bundled Anyline Tire Tread SDK to 15.5.0 (Android & iOS). No functional SDK changes in this version.
- The Anyline Tire Tread SDK is now bundled as a prebuilt `xcframework` that the plugin downloads during `pod install`, instead of being resolved from CocoaPods Trunk (iOS). The download is verified against a SHA-256 checksum pinned in the plugin's podspec. Integration steps are unchanged: install the plugin and run `pod install`. The README now covers the two installation failure modes this introduces, a deleted framework that is not re-fetched while `ios/Pods` is up to date, and a checksum mismatch.
- If your app's `Podfile` declares `pod 'AnylineTireTreadSdk'`, you can remove that line (iOS). The plugin now supplies the SDK itself.

### Dependencies

Tire Tread SDK 15.5.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#15-5-0-2026-08-31).

## 15.4.0

### Changed

- Updated the bundled Anyline Tire Tread SDK to 15.4.0 (Android & iOS). Notable SDK changes:
  - Tire Sidewall Scanner: the scan result `details` can now include `runflat`, `threePeakMountainSnowflake` (the 3PMSF marking), and `mudAndSnow` (the M+S marking) when they can be reliably determined for the recognized tire. This is a backend-side change - the fields arrive in `resultJson` on every SDK version; a missing field means unknown, not `false`.
  - `Response.Error` and `Response.Exception` now provide a human-readable `toString()`, surfacing the error code, error message, and wrapped exception.

### Dependencies

Tire Tread SDK 15.4.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#15-4-0-2026-08-26).

## 15.3.3

### Changed

- Updated the bundled Anyline Tire Tread SDK to 15.3.3 (Android & iOS). Notable SDK changes:
  - Tire Sidewall Scanner (iOS): more robust camera-preview orientation handling on iPad, particularly in multi-window and split-view layouts.

### Fixed

- Bundled SDK — iOS: Tire Sidewall Scanner could fail to open on a fresh app installation, showing a black screen until the OS terminated the app after about 10 seconds; subsequent attempts would gradually start working.

### Dependencies

Tire Tread SDK 15.3.3: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#15-3-3-2026-07-21).

## 15.3.2

### Changed

- Updated the bundled Anyline Tire Tread SDK to 15.3.2 (Android & iOS). Notable SDK changes since 15.3.0:
  - Tire Sidewall Scanner: drastically faster scanner start, especially on older devices.
  - Tire Sidewall Scanner: more reliable captures when the device moves slightly during the capture.

### Fixed

- Bundled SDK — Android: Tire Sidewall Scanner ANR/crash when closing during an active scan; scanner opening with a black preview that never recovers.
- Bundled SDK — iOS: Tire Sidewall Scanner camera staying active after close; camera preview keeping a stale orientation on 180° rotation; `isDeviceSupported()` false-negative on iOS patch versions such as 18.1.1 (from SDK 15.3.1).

### Dependencies

Tire Tread SDK 15.3.2: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#15-3-2-2026-07-16).

## 15.3.0

### Added

- **Configurable upload timeout** — new optional `uploadTimeoutMillis` named argument on `TireTreadPlugin.initialize(...)` for tuning the per-attempt image-upload timeout. Default is 20 s. See the [Getting Started](https://documentation.anyline.com/tiretreadsdk-component/latest/getting-started.html) page.

### Dependencies

Tire Tread SDK 15.3.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#_15_3_0).

## 15.2.0

### Added

- **Tire Sidewall (TSW) scanner** — a new on-device scanner exposed over a dedicated `anyline_tire_sidewall_plugin` channel via `TireSidewallPlugin`:
  - `scan({required String clientId, TireSidewallConfig? config})` completes with a `TswScanOutcome` (`TswScanCompleted` carrying the raw result JSON, the captured image bytes, and the detected `EnvironmentLighting`; `TswScanAborted`; or `TswScanFailed` with a structured `SdkError`).
  - `isSupported()` returns a `TireSidewallSupport` (on Android it checks Google Play Services + the TFLite runtime; on iOS it is always supported). Does not require SDK initialization.
  - `resolvePlayServices()` shows the Google Play Services resolution dialog after a user-resolvable `isSupported()` failure (Android only; no-op on iOS).
  - New types: `TireSidewallConfig`, `TireSidewallTexts`, `TireSidewallSupport`, `TswScanOutcome`, and the `EnvironmentLighting` enum.

### Dependencies

Tire Tread SDK 15.2.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#_15_2_0).

## 15.1.0

> **Major version jump (3.0.1 → 15.1.0).** Plugin versioning is now aligned with the underlying Anyline Tire Tread SDK version: the previous release (3.0.1) wrapped TTR SDK 14.0.1, and from this release the plugin's `X.Y.Z` mirrors the bundled SDK release.

For native-side details on the v14 → v15 transition, see the SDK [v14 → v15 Migration Guide](https://documentation.anyline.com/tiretreadsdk-component/latest/migration-guide/v14_v15.html).

### Breaking Changes

- **Updated to Anyline Tire Tread SDK 15.1.0** (Android & iOS).

- **`scan()` now returns a `ScanOutcome`**: The scan `Future` completes directly with `ScanCompleted`, `ScanAborted`, or `ScanFailed` (carrying a structured `SdkError`). Await the outcome instead of listening to events.

- **Event stream removed**: `onScanningEvent` and the `ScanEvent` types (`ScanStarted`, `ScanProcessCompleted`) no longer exist. `ScanAborted` and `ScanFailed` are now `ScanOutcome` variants; `ScanFailed.error` is a structured `SdkError` instead of a `String`.

- **Removed config options dropped by SDK 15**: `UiConfig.countdownConfig`, `UiConfig.scanDirectionConfig`, `UiConfig.tireOverlayConfig`, and `ScanConfig.showMeasuringSpots`. Remove these keys from any JSON configs. See the [Scan Configuration reference](https://documentation.anyline.com/tiretreadsdk-component/latest/scan-configuration.html) for the current options.

- **`getHeatMap` returns the heatmap URL** of the generated image.

- **Result/heatmap polling timeout default changed from 30 to 60 seconds**, and is now configurable per call via `timeoutSeconds` on `getResult` and `getHeatMap`.

- **Structured error codes**: Failures surface SDK 15 `ErrorCode` names (e.g. `INVALID_LICENSE`, `ALREADY_RUNNING`, `TIMEOUT`) instead of the previous numeric plugin codes (`1000`, `1001`). Starting a scan while one is in progress resolves with `ScanFailed` (`alreadyRunning`) instead of throwing. See the [SDK Error Handling reference](https://documentation.anyline.com/tiretreadsdk-component/latest/errors.html) for the full list of codes and categories.

### Added

- `ScanOptions` parameter on `scan()` (e.g. `enableDebugLogging`).
- `customTag` parameter on `initialize()` for tagging measurements.
- `sendTireIdFeedback()` for tire ID feedback.
- `isDeviceSupported()` — checks whether the current device meets the hardware requirements for tire tread scanning. Call this before `initialize()` to verify compatibility. On Android, throws a `PlatformException` with code `CAMERA_PERMISSION_DENIED` if camera permission has not been granted at call time.
- `SdkError`, `ErrorCode`, and `ErrorType` types — see the [SDK Error Handling reference](https://documentation.anyline.com/tiretreadsdk-component/latest/errors.html).

### Dependencies

Tire Tread SDK 15.1.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#_15_1_0).

## 3.0.1

### Fixed

- [Android] System bars are now hidden during scanning in the Flutter wrapper scan Activity to prevent scan instruction UI overlap with the navigation bar on some devices.

### Dependencies

Tire Tread SDK 14.0.1: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#14-0-1)

## 3.0.0

### Breaking Changes

- **Updated to Anyline Tire Tread SDK 14.0.0**

- **UI Configuration API Change**: The `useDefaultUi` and `useDefaultHaptic` boolean properties in `UIConfig` have been replaced with a unified `appearance` enum property.

  **Migration Required**:
  - Replace `"useDefaultUi": true` with `"appearance": "Neon"` (or omit, as Neon is the new default)
  - Replace `"useDefaultUi": false` with `"appearance": "None"`

  **New Appearance Options**:
  - `"Neon"` - New neon UI appearance with haptic feedback (new default)
  - `"Classic"` - Classic UI appearance with haptic feedback (the previous default UI style)
  - `"None"` - Disables both UI and haptic feedback (replaces `useDefaultUi: false`)

### Added

- Support for new "Neon" UI theme with modern visual design
- Support for "Classic" UI theme (the previous default UI style)

### Deprecated

- [Android] The `skipButtonText` property in `TireWidthInputConfig` is now deprecated and will be removed in the next major SDK release. Tire width must be provided either via integration or through the SDK's UI input.

### Changed

- [Android] Build requirements increased:
  - Minimum Gradle version: 8.7 (up from 8.2.1)
  - Minimum Android Gradle Plugin: 8.5.1 (up from 8.2.1)
  - compileSdk: 36 (up from 34)
  - targetSdk: 36 (up from 34)
  - **Reason**: Compliance with Android 15+ page size requirements (see [Android Developer Guide](https://developer.android.com/guide/practices/page-sizes))

### Dependencies

Tire Tread SDK 14.0.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#14-0-0)

## 2.0.2

### Fixed

- [Android] Fixed an issue that prevented the tire width to be set via the TireWidthInput screen.

### Dependencies

Tire Tread SDK 13.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#13-0-3)

## 2.0.1

### Changed

- UI Behaviour is now aligned between Android and iOS. When the Default UI is disabled, no UI will be displayed neither on Android nor on iOS.

## 2.0.0

### Breaking Changes

- The `ScanOptions` class was removed.

  - The `tireTreadPlugin.scan()` function can now receive an instance of the new `TireTreadConfig` class to configure the Plugin instead.

### Added

- The `TireTreadConfig` class was introduced, enabling the configuration of a scan. It consists of:

  - `uiConfig`: Configuration for all UI-related settings and elements
  - `scanConfig`: Configuration for the scanning process parameters
  - `additionalContext`: Additional contextual information required for measurements

- The previous UI config properties have been reorganized under `uiConfig`:
  - `scanSpeed`
  - `measurementSystem`
  - `useDefaultUi`
  - `distanceIndicatorConfig`
  - `focusPointTooltipConfig`
  - `tapToStartScanningTooltipConfig`
  - `tireOverlayConfig`
  - `uploadViewConfig`
  - `orientationWarningConfig`
  - `countdownConfig`
  - `scanDirectionConfig`
  - `tireWidthInputConfig`
  - `missingPermissionConfig`

### Fixed

- Fixed a potential crash when parsing measurements with empty regional results
- Fixed NSInvalidArgumentException crash when using both the Anyline Mobile and Tire Tread SDKs in a single project.

### Dependencies

Tire Tread SDK 13.0: [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#13-0-2-2025-06-18)

## 1.2.1

### Added

- A new event is sent upon successfully starting scanning: `ScanStarted`.

### Fixed

- [Android] A `ScanAborted` event is now sent upon aborting a scan, even if the scan was not successfully started before.

### Dependencies

Tire Tread SDK 12.1.0 : [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#12-1-0-2025-04-23)

## 1.2.0

### Changed

- The default scan speed is now ScanSpeed.Fast.
  - The scan process will now, by default, take 7 seconds to be completed (instead of 10 seconds).
  - This configuration can still be changed by setting the scanSpeed property of the TireTreadScanView to ScanSpeed.Slow.

### Added

- The TireTreadScanView can now also be initialized without any config object/string.
  - In this scenario, the default config values will be used.
  - For more details, refer to the Scan Process - Overview page.

#### iOS

- Added support for iOS Simulator builds when using the SPM package
  - While the camera and scanning capabilites cannot be used in the simulator, the package from SPM now can also run on x64 and arm64 simulators, allowing running automated tests, or testing other features in your application.

### Dependencies

Tire Tread SDK 12.1.0 : [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#12-1-0-2025-04-23)

## 1.1.0

### Breaking Changes

#### Android

- Minimum required Gradle version and AGP version is 8.2.1

### Added

- Added a new MissingPermission screen to the DefaultUI, which can be configured via the MissingPermissionConfig
  - If DefaultUI is not used, a black screen will be shown, when the user denies camera permission.
- Added edge-to-edge support in the DefaultUI for Android API 35 and above

### Dependencies

Tire Tread SDK 12.0.1 : [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#12-0-1-2025-04-07)

## 1.0.0

This release officially marks the Anyline Tire Tread Flutter Plugin as feature complete, stable, and fully supported for the Anyline Tire Tread SDK.

### Added

- Introduced a new feature allowing users to send feedback values in 32" from the plugin. This will help us gather valuable insights and continuously improve the plugin.

### Fixed

- Resolved minor bugs to enhance overall performance and stability.

### Dependencies

Tire Tread SDK 11.2.0 : [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#11-2-0-2025-02-28)

## 0.0.3

### Added

- Introduced a new feature allowing users to send feedback comments directly from the plugin. This will help us gather valuable insights and continuously improve the plugin.

### Changed

- `tireTreadPlugin.getResult` now returns a `TreadDepthResult` object instead of a string. This change provides a more structured and detailed result.

### Fixed

- Resolved minor bugs to enhance overall performance and stability.

### Dependencies

Tire Tread SDK 11.1.0 : [Release Notes](https://documentation.anyline.com/tiretreadsdk-component/latest/release-notes.html#11-1-0-2025-02-13)

## 0.0.2

### Breaking Changes

#### Updated ScanEvent Handling:

There are changes in `ScanEvent` which now provides the current state of the scanning process. Some events have been removed and consolidated with new events:

- `UploadAborted` event has been removed and consolidated into `ScanAborted` to simplify communication with the app.
- `UploadCompleted` event has been removed and consolidated into `ScanProcessCompleted` to simplify communication with the app.
- `UploadFailed` event has been removed and consolidated into `ScanFailed` to simplify communication with the app.

## 0.0.1

- Initial stable release of the Anyline Tire Tread Flutter Plugin.

## 0.0.1-alpha.3

- Fix pub.dev scores.

## 0.0.1-alpha.2

- Fix pub.dev scores.

## 0.0.1-alpha.1

- Initial alpha release of the Anyline Tire Tread Flutter Plugin. Please see the included Readme.md for details and usage instructions.
