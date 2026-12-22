# Anyline Tire Tread Flutter Plugin

This Flutter plugin provides an interface to the Anyline Tire Tread SDK, allowing you to integrate tire tread scanning capabilities into your Flutter applications.

## Requirements

This SDK requires devices with advanced camera capabilities that provide depth/distance information such as *lens focus distance*. Not all devices support this feature. We recommend testing on your target devices to verify compatibility. In order to use the Anyline Tire Tread SDK Flutter Plugin, please see to it that the following requirements are met:

### Flutter

- Flutter 3.27.0 or later
- Dart 3.6.0 or later

Newer Flutter versions can require newer Android tooling than the minimums listed below. For example, Flutter 3.50 requires Gradle 9.3.1, Android Gradle Plugin 9.1.1 and Kotlin 2.4.10 in your app.

### Android

#### Device

- Android 6.0 - Marshmallow - or newer (API level 23+)
- Decent camera functionality (recommended: ≥ 1080p and adequate **auto focus**)
- 'Flash' capability
- Stable internet connection

#### Environment

Your development/application environment is required to have at least the following tools and versions (or newer) available:

- JDK 17
- Gradle 8.7 (minimum required by Tire Tread SDK 14.0.0+)
  - id 'com.android.application' version '8.7.3' apply false
- Android Gradle Plugin 8.5.1+ (minimum required by Tire Tread SDK 14.0.0+)
- Kotlin 2.2.21 (Kotlin 2.2 or later, required by Tire Tread SDK 17.0.0+)
  - id 'org.jetbrains.kotlin.android' version '2.2.21' apply false
- compileSdk 36 (Android 15, required for 16KB page size compliance)
  - android { compileSdk 36 ...
- targetSdk 36
  - android { targetSdk 36 ...
- minSdk 23
  - ... minSdk 23 ...

> **Note**: Tire Tread SDK 15.0.0+ requires Gradle 8.7+ and AGP 8.5.1+ for Android 15 compliance (16KB page sizes).

> **Note**: Tire Tread SDK 17.0.0+ requires Kotlin 2.2 or later. Apps created with Flutter 3.38 or later already use it. In an older app, raise the version of `org.jetbrains.kotlin.android` in `android/settings.gradle`. With an older Kotlin, the build stops with `anyline_tire_tread_plugin needs Kotlin 2.2 or later on Android`.

### iOS

- iOS Version >= 15.0
- Stable internet connection
- 'Flash' capability

## How it works

The Anyline Tire Tread SDK processes scans asynchronously. Once a scan is completed, the SDK uploads and processes the scan data in the background, allowing integrators to benefit from this behavior.

After initiating and completing a scan, your application can continue with any desired workflow without needing to wait for immediate results. When you need to access the results, such as measurement data or heatmaps, simply query them using the `getResult` or `getHeatMap` methods with the relevant `measurementUUID`.

This design enhances the user experience by keeping the application responsive and separating the scanning process from result retrieval.

## Anyline Tire Tread Flutter Plugin Guide

In this guide, we want to show you how you can make the most out of Anyline Tire Tread using our Flutter plugin. Feel free to contact us if you feel that it is incomplete or particular sections need elaboration.

### Get an Anyline License

To be able to use the Flutter plugin you will have to get a license key by following the steps detailed in our [documentation](https://documentation.anyline.com/main-component/license-key-generation.html).

### Install the Anyline Tire Tread Plugin

Add the following dependency to your `pubspec.yaml` :

```yaml
dependencies:
  anyline_tire_tread_plugin: ^x.y.z
```

### Add the Anyline Tire Tread SDK as dependency

To integrate the Anyline Tire Tread SDK into your Android project, follow these steps:

- Open your project in Android Studio.
- Locate the build.gradle file of your project. This file is typically found in the root directory of your project.
- Add the Anyline Maven registry to your repositories section. This allows your project to access the Anyline Tire Tread SDK from the specified Maven repository. Update your repositories block to include the Anyline Maven registry URL:

```groovy
repositories {
    // ... your other repositories ...
    mavenCentral()
    // Anyline Maven registry
    maven { url "https://europe-maven.pkg.dev/anyline-ttr-sdk/maven" }
}
```

> **_NOTE:_** Find more information about adding Anyline Tire Tread SDK as dependency [here](https://documentation.anyline.com/tiretreadsdk-component/latest/getting-started.html#add-the-anyline-tire-tread-sdk-as-dependency).

On **iOS** there is nothing to add. The plugin brings the Anyline Tire Tread SDK with it, through Swift Package Manager or through CocoaPods, whichever your app uses:

- **Swift Package Manager** (the default since Flutter 3.44; can be turned on from Flutter 3.27): Flutter adds the plugin as a Swift package. The plugin depends on the [Anyline Tire Tread Swift package](https://github.com/Anyline/anyline-tiretread-spm-module) at the exact SDK version it was released with. If your app also adds that package directly, use the same version.
- **CocoaPods** (Swift Package Manager turned off, for example with `flutter config --no-enable-swift-package-manager`): `pod install` downloads a prebuilt `AnylineTireTreadSdk.xcframework` from the Anyline CDN and checks it against a SHA-256 pinned in the plugin's podspec. The two failure modes this introduces are described under [iOS installation troubleshooting](#ios-installation-troubleshooting).

Both ways ship the same SDK binary and the plugin's privacy manifest.

### Install via pub.dev

Install the package dependencies from the command line:

```bash
flutter pub get
```

Alternatively, your IDE might support `flutter pub get`. Check their documentation to learn more.

### iOS installation troubleshooting

With CocoaPods, two things can go wrong specifically because the iOS SDK is downloaded during `pod install`. Neither affects Android or Swift Package Manager.

**The framework is missing and `pod install` will not fetch it again**

If you delete `ios/AnylineTireTreadSdk.xcframework`, or a cleaning script removes it, a later `pod install` may not bring it back. The build then fails with the SDK missing even though `pod install` reported success.

This happens because CocoaPods only runs the plugin's download step when it actually reinstalls the plugin. The framework sits outside `Pods/`, so CocoaPods cannot see that it has gone, and if `Pods/Manifest.lock` still matches `Podfile.lock` it treats the plugin as already installed and skips the download.

The tell is in the `pod install` output: it prints `Pod installation complete!` but **no** `Installing anyline_tire_tread_plugin` line. A successful download prints nothing, so the missing install line is the signal rather than missing download output.

To recover, delete the manifest so CocoaPods performs a real install:

```bash
rm -f ios/Pods/Manifest.lock
cd ios && pod install
```

Deleting the framework on its own is not enough, and neither is `flutter clean`. A plugin version change is not affected, because that changes the podspec and forces a real install.

**`pod install` fails with a checksum mismatch**

The plugin verifies the downloaded archive against a SHA-256 checksum pinned in its podspec, and stops if they differ:

```
error: checksum mismatch for AnylineTireTreadSdk.xcframework <version>
```

Nothing is left half-installed when this happens. The usual cause is a corrupted or truncated download, so retrying `pod install` is worth doing first. A proxy or corporate network appliance that rewrites HTTPS responses will also trigger it.

If it repeats on a clean network, please [contact Anyline support](https://anyline.com/support) and include the version and both checksums from the error. Do not work around it by editing the checksum in the podspec: the check exists to guarantee you are building against the exact binary Anyline published.

### Import Anyline into your Flutter project

Now in your Dart code, bring in Anyline with the following import:

```dart
import 'package:anyline_tire_tread_plugin/anyline_tire_tread_plugin.dart';
```

With this import, you can use the `TireTreadPlugin` class to call methods accessing the SDK and scanning functionality. Proceed by creating an object of this class:

```dart
var tireTreadPlugin = TireTreadPlugin();
```

### Check device support

Before initializing, you can verify that the current device meets the hardware requirements for tire tread scanning. `isDeviceSupported()` returns a `bool`:

```dart
final supported = await tireTreadPlugin.isDeviceSupported();
if (!supported) {
  // This device can't run tire tread scanning.
}
```

> **_NOTE:_** On Android, this check requires the camera permission — it throws a `PlatformException` with code `CAMERA_PERMISSION_DENIED` if it hasn't been granted at call time.

#### Automatic camera permission (Android)

For the SDK to request the camera permission **automatically** when you call `isDeviceSupported()`, your Android host activity must extend `FlutterFragmentActivity` instead of the default `FlutterActivity`:

```kotlin
// android/app/src/main/kotlin/.../MainActivity.kt
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity()
```

If you keep `FlutterActivity`, request the camera permission yourself before calling `isDeviceSupported()`. This is only needed for `isDeviceSupported()` — the tread and sidewall **scanners request the camera permission themselves** and do **not** require it.

### Initialize the SDK

During app startup, before calling any other plugin method, initialize the Anyline Tire Tread SDK by calling the plugin object’s `initialize` method, providing it with your license key:

```dart
try {
    await tireTreadPlugin.initialize(licenseKey);
} catch (error) {
    print("error initializing Anyline Tire Tread SDK: $error");
}
```

Optionally, you can provide a custom tag that will be attached to all measurements:

```dart
await tireTreadPlugin.initialize(licenseKey, customTag: 'my-custom-tag');
```

To receive the shoulder wear estimate (BETA) in your results, set `shoulderWearEnabled` (see [Shoulder wear (BETA)](#shoulder-wear-beta)):

```dart
await tireTreadPlugin.initialize(licenseKey, shoulderWearEnabled: true);
```

### Start scanning

With an instance of `TireTreadPlugin`, call `scan` on it with the config options. The returned `Future` completes with a `ScanOutcome` once the scan finishes, is aborted, or fails:

```dart
scanWithAnyline() async {
  final outcome = await tireTreadPlugin.scan(config: TireTreadConfig());
  switch (outcome) {
    case ScanCompleted():
      // Results can now be queried with outcome.measurementUUID
      print('Scan completed: ${outcome.measurementUUID}');
    case ScanAborted():
      print('Scan aborted by the user');
    case ScanFailed():
      print('Scan failed [${outcome.error.code.name}]: ${outcome.error.message}');
  }
}
```

You can additionally pass `ScanOptions`, e.g. to enable verbose SDK debug logging:

```dart
await tireTreadPlugin.scan(
  config: TireTreadConfig(),
  options: ScanOptions(enableDebugLogging: true),
);
```

### Audio Feedback

The Tire Tread Plugin can provide audio feedback to guide users through the scan process.

To make use of these audio feedbacks, your application needs to provide the audio files in its own project:

1. iOS: add the files to your Runner target's resources (e.g. `ios/Runner/Resources`) so they are copied into the app bundle.
2. Android: place the files in `android/app/src/main/assets`.

The plugin's example app ships sample files in `example/ios/Runner/Resources` and `example/android/app/src/main/assets`.

The audio feedbacks (with their respective files names) on iOS/Android are played on:

Focus Point Found

`tiretread_focuspoint_found.wav`

Scan Started

`tiretread_sound_start.wav`

Scan Stopped

`tiretread_sound_stop.wav`

Phone too close to the Tire

`tiretread_sound_beep_too_close.wav`

Phone too distant from the Tire

`tiretread_sound_beep_too_far.wav`

The SDK only supports these file names, and the .wav extension.

### Configuring the scanning behavior

You can customize how the scanning behavior works by passing in a `TireTreadConfig` object to the `scan` call:

```dart
tireTreadPlugin.scan(config: TireTreadConfig());
```

A `TireTreadConfig` object, constructed without parameters, contains sensible defaults to help you get quickly started. If you're interested in the defaults being used, please consult the documentation here: https://documentation.anyline.com/tiretreadsdk-component/latest/scan-process/overview.html

#### Tire Width Configuration

You can specify the tire width through the scan configuration:

```dart
var config = TireTreadConfig()
  ..scanConfig = (ScanConfig()..tireWidth = 185);
await tireTreadPlugin.scan(config: config);
```

#### Basic UI Configuration

You can configure UI options by setting properties directly on the `TireTreadConfig`'s `uiConfig` object:

```dart
var config = TireTreadConfig()
  ..uiConfig = (UiConfig()
    ..measurementSystem = MeasurementSystem.Imperial
    ..scanSpeed = ScanSpeed.Fast);
await tireTreadPlugin.scan(config: config);
```

#### Full UI Configuration

If needed, you can customize all UI elements and messages displayed during the scanning process:

```dart
var config = TireTreadConfig()
  ..uiConfig = (UiConfig()
    ..measurementSystem = MeasurementSystem.Metric
    ..scanSpeed = ScanSpeed.Fast
    ..distanceIndicatorConfig = (DistanceIndicatorConfig()
      ..textMoveAway = 'Move device away'
      ..textMoveCloser = 'Move device closer'
      ..textOk = 'Hold distance'
      ..textKeepDistanceMetric = 'Hold device 20cm from tire'
      ..textKeepDistanceImperial = 'Hold device 8in from tire'
      ..textKeepDistanceSuffixMetric = 'hold device 20cm from tire'
      ..textKeepDistanceSuffixImperial = 'hold device 8in from tire'
      ..textIncorrectDistance = 'Distance unknown')
    ..focusPointTooltipConfig = (FocusPointTooltipConfig()
      ..text = 'Locating tire...'
      ..smallText = 'Move device closer')
    ..tapToStartScanningTooltipConfig = (TapToStartScanningTooltipConfig()
      ..textNotOkImperial = 'Hold device 8in from tire to start.'
      ..textNotOkMetric = 'Hold device 20cm from tire to start.'
      ..textOk = 'Tap to start recording')
    ..uploadViewConfig = (UploadViewConfig()..text = 'Uploading...')
    ..orientationWarningConfig = (OrientationWarningConfig()
      ..text = 'Rotate device horizontally'
      ..rotationLockHint = 'Make sure auto-rotation is enabled.')
    ..missingPermissionConfig = (MissingPermissionConfig()
      ..title = 'Missing permissions'
      ..text = 'Please grant necessary permissions to use this feature.')
    ..tireWidthInputConfig = (TireWidthInputConfig()
      ..continueButtonText = 'Continue'
      ..explanationText = 'Choose tire width from options or enter manually.'
      ..titleText = 'Tire width'));
await tireTreadPlugin.scan(config: config);
```

#### Additional Context Configuration

You can provide additional context information including tire position and correlation ID:

```dart
var config = TireTreadConfig()
  ..additionalContext = (AdditionalContext()
    ..tirePosition = (TirePosition()
      ..axle = 1
      ..positionOnAxle = 2
      ..side = TireSide.Left)
    ..correlationId = '00000000-0000-0000-0000-000000000000'); // Make sure to only provide valid UUIDs!
await tireTreadPlugin.scan(config: config);
```

#### JSON Configuration

Alternatively, you can load configuration from a JSON file:

```dart
// Load from JSON file
TireTreadConfig config = TireTreadConfig();
var data = await rootBundle.loadString('assets/config.json');
var jsonData = jsonDecode(data) as Map<String, dynamic>;
config = TireTreadConfig.fromJson(jsonData);
await tireTreadPlugin.scan(config: config);
```

More information about the JSON configuration can be found here: https://documentation.anyline.com/tiretreadsdk-component/latest/scan-configuration.html

## Handling the scan outcome

> **_NOTE:_** The event stream (`onScanningEvent`) from plugin 3.x was removed in 15.1.0. The `scan` `Future` now completes directly with a `ScanOutcome` — see [Start scanning](#start-scanning).

A `ScanOutcome` is one of:

```dart
switch (outcome) {
  case ScanCompleted():
    // measurementUUID is non-null; use it to query results
    debugPrint('measurementUUID : ${outcome.measurementUUID}');
  case ScanAborted():
    // The user cancelled the scan; measurementUUID may be null
    debugPrint('measurementUUID : ${outcome.measurementUUID}');
  case ScanFailed():
    // error is a structured SdkError (code, type, message, debug)
    debugPrint('error : ${outcome.error.code.name} - ${outcome.error.message}');
}
```

## Results

### Obtaining the Measurement Results

After a scan completes (a `ScanCompleted` outcome), your measurement results may still take a few seconds to become available. To fetch the results, call the function `getResult`:

```dart
TreadDepthResult? result = await tireTreadPlugin.getResult(measurementUUID: measurementUUID);
```

`getResult` polls until the result is available; you can optionally adjust the polling timeout (default: 60 seconds) with `timeoutSeconds`.

### Shoulder wear (BETA)

> Shoulder wear is a BETA feature. Its shape may change in a future release. The value is an automated estimate from the scan images, not a guaranteed assessment of the tire's condition.

To receive it, pass `shoulderWearEnabled: true` to `initialize`. It is off by default and applies to every result fetched after that initialization; to change it, call `initialize` again.

The first and the last `TreadResultRegion` in `result.regions` then carry a `shoulderWear`, an estimate of whether the tire shoulder next to that region is worn:

- `shoulderWear.isWorn`: `true` if the shoulder is probably worn, `false` if it is probably not.
- `shoulderWear` is `null` on the middle regions and on `global`.
- `shoulderWear` is also `null` when `shoulderWearEnabled` is not set, or when there is no estimate for the measurement.

To send a correction, see [User Corrected Shoulder Wear (BETA)](#user-corrected-shoulder-wear-beta).

```dart
final leftShoulderWorn = result?.regions?.firstOrNull?.shoulderWear?.isWorn;
final rightShoulderWorn = result?.regions?.lastOrNull?.shoulderWear?.isWorn;
```

## User Corrected Values and Comments

### User Comments

To send a comment on a measurement, use the `sendFeedbackComment` function of the TireTreadPlugin.

```dart
await tireTreadPlugin.sendFeedbackComment(measurementUUID: _uuid, comment: comment);
```

### User Corrected Region Values

To send user corrected region values, use the `sendTreadDepthResultFeedback` function from the TireTreadPlugin. The result feedback should be provided as a list of `TreadResultRegion`, ordered from left to right.

> **_IMPORTANT:_** You can only provide feedback for the regions returned by the SDK in the `TreadDepthResult` object.
> The values of all regions need to be added to the list before sending the feedback.

Build each `TreadResultRegion` from millimeters, inches or 32nds of an inch:

```dart
TreadResultRegion regionMm = TreadResultRegion.initMm(available: true, valueMm: 1.2);
TreadResultRegion regionInch = TreadResultRegion.initInch(available: true, valueInch: 0.047);
TreadResultRegion region32nds = TreadResultRegion.initInch32nds(available: true, valueInch32nds: 2);

List<TreadResultRegion> myCorrectedResults = [regionMm, regionInch, region32nds];

await tireTreadPlugin.sendTreadDepthResultFeedback(measurementUUID: _uuid, resultRegions: myCorrectedResults);
```

The feedback sends the millimeter value of each region. `valueInch` and `valueInch32nds` are derived from `valueMm`, and setting either one updates `valueMm`, so you can also correct a region from the scan result by changing its value in any unit.

### User Corrected Shoulder Wear (BETA)

> Shoulder wear is a BETA feature. Its shape may change in a future release.

To send user corrected shoulder wear results, use the `sendShoulderWearFeedback` function from the TireTreadPlugin. It works whether or not `shoulderWearEnabled` is set.

Send the state the user sees, the same way as for the region values:

- For a side the user corrected, pass `ShoulderWear(isWorn: ...)` with the user's correction.
- For a side the user did not change, pass the `shoulderWear` from the result: the first region for `left`, the last region for `right`.
- Leave a side out (or pass `null`) only when there is neither an estimate nor a correction for it.

> **_IMPORTANT:_** At least one side is required. If both sides are `null`, the call throws a `PlatformException` with the code `INVALID_ARGUMENT`.
> Each call replaces the shoulder wear feedback sent before for the same measurement. A side left out clears an earlier correction for that side.

```dart
await tireTreadPlugin.sendShoulderWearFeedback(
  measurementUUID: _uuid,
  left: ShoulderWear(isWorn: true),
  right: result?.regions?.lastOrNull?.shoulderWear,
);
```

## Error Handling

Tire Tread SDK 15 reports structured errors. Scan failures are delivered as a `ScanFailed` outcome carrying an `SdkError` (`code`, `type`, `message`, and optional `debug` details). All other methods (`initialize`, `getResult`, `getHeatMap`, feedback methods) throw a `PlatformException` whose `code` is the name of the SDK `ErrorCode` (e.g. `INVALID_LICENSE`, `NO_CONNECTION`, `TIMEOUT`).

The possible error codes are defined by the `ErrorCode` enum (e.g. `invalidLicense`, `licenseKeyForbidden`, `invalidArgument`, `initializationFailed`, `sdkNotInitialized`, `alreadyRunning`, `cameraPermissionDenied`, `measurementError`, `resultError`, `heatmapError`, `noConnection`, `uploadFailed`, `timeout`, `internalError`, `unknownError`), grouped into `ErrorType` categories (`licenseError`, `configError`, `networkError`, `scanError`, `resultError`).

## Analytics

### Heatmap

After a scan completes (a `ScanCompleted` outcome), your heatmap result may still take a few seconds to become available. To fetch the heatmap, call the function `getHeatMap`. It returns the **URL** of the generated heatmap image:

```dart
String? heatmapUrl = await tireTreadPlugin.getHeatMap(measurementUUID: measurementUUID);
```

`getHeatMap` polls until the heatmap is available; you can optionally adjust the polling timeout (default: 60 seconds) with `timeoutSeconds`.

## Tire Sidewall (TSW) Scanner

The Tire Sidewall scanner reads a tire's sidewall markings (e.g. the tire size) end to end. It presents a guided, full-screen camera experience, **captures the sidewall automatically** once it is correctly framed, uploads the photo to the Anyline Cloud API on your behalf, and returns the structured reading together with the captured image. It is a separate scanner from tire tread and does **not** require `initialize()`.

### What you need

- A **Cloud API client ID** — a string that authenticates the upload to the Anyline Cloud API. This is **separate** from your SDK license key and is provided by Anyline.
- **Camera permission.** The scanner requests it at runtime (no special Android host-activity setup required). On iOS, add an `NSCameraUsageDescription` entry to your `Info.plist`.

### Create the plugin

```dart
import 'package:anyline_tire_tread_plugin/anyline_tire_tread_plugin.dart';

final tireSidewallPlugin = TireSidewallPlugin();
```

### Check device support (optional)

`isSupported()` reports whether the device can run the sidewall scanner and does not require initialization. On Android, if the failure is user-resolvable (e.g. Google Play Services needs updating), call `resolvePlayServices()` to show the system dialog. On iOS it is always supported.

```dart
final support = await tireSidewallPlugin.isSupported();
if (!support.supported) {
  if (support.userResolvable) await tireSidewallPlugin.resolvePlayServices();
  return;
}
```

### Start a scan

Call `scan` with your Cloud API client ID (and an optional `TireSidewallConfig`). The returned `Future` completes once with a `TswScanOutcome`:

```dart
final outcome = await tireSidewallPlugin.scan(clientId: '<YOUR_CLOUD_API_CLIENT_ID>');
switch (outcome) {
  case TswScanCompleted():
    final reading = outcome.resultJson;   // raw cloud reading (JSON string)
    final image = outcome.imageBytes;     // captured image (Uint8List), e.g. Image.memory(image)
    final lighting = outcome.lighting;    // EnvironmentLighting? — Dark / Bright / Good / null
  case TswScanAborted():
    // the user dismissed the scanner before a capture was taken
  case TswScanFailed():
    // outcome.error is a structured SdkError (code, type, message)
    debugPrint('${outcome.error.code.name}: ${outcome.error.message}');
}
```

The captured `imageBytes` is returned in **3:4 (portrait)** orientation — size any preview accordingly. Parse `resultJson` with your JSON library of choice.

### Scan events (optional)

Pass `onEvent` to follow the scan while it runs. It receives `TswScanEvent`s on the main isolate:

- `TswCameraStarted`: the camera shows its first frame. Sent at most once, and not sent when the scanner closes before the camera starts.
- `TswScannerClosed`: the scanner is gone and the camera is released. Sent exactly once for every scan that opened the scanner, also when the scan was aborted or failed. From here on you can show your own screen or open the camera again, for example to start another scan.

`TswScannerClosed` says nothing about the reading: that is still the outcome `scan` completes with, which can arrive before or after `TswScannerClosed`. A scan that is refused before the scanner opens (for example with `ALREADY_RUNNING`) sends no events.

New event types may be added in later versions, so keep a `default` branch when you switch over an event:

```dart
final outcome = await tireSidewallPlugin.scan(
  clientId: '<YOUR_CLOUD_API_CLIENT_ID>',
  onEvent: (event) {
    switch (event) {
      case TswCameraStarted():
        hideLoading();
      case TswScannerClosed():
        // The camera is free: start the next scan, also one that uses the camera.
        startNextScan();
      default:
        // Newer plugin versions may add events.
        break;
    }
  },
);
```

Without `onEvent`, `scan` behaves as before: a second scan is accepted only once the first one's outcome has arrived.

### Configuration (optional)

Pass a `TireSidewallConfig` to override the defaults:

```dart
final config = TireSidewallConfig()
  ..correlationId = '00000000-0000-0000-0000-000000000000' // optional, v4 UUID
  ..texts = (TireSidewallTexts()..alignTire = 'Align the tire'); // optional overlay-string overrides
final outcome = await tireSidewallPlugin.scan(clientId: clientId, config: config);
```

- `correlationId` — an optional **version-4 UUID** used to correlate this scan with a matching Tire Tread scan (the same value is available on the tread scan's `AdditionalContext`). An invalid value fails the scan with `INVALID_UUID`.
- `texts` — overridable strings shown on the scanner overlay (`alignTire`, `holdSteady`, …); any field you leave unset keeps its English default.

### Errors

A `TswScanFailed` carries a structured `SdkError`. Codes a sidewall scan can surface include `INVALID_LICENSE` (client ID missing, invalid, or unauthorized), `CAMERA_PERMISSION_DENIED`, `NO_CONNECTION` / `TIMEOUT`, `UPLOAD_FAILED`, `INVALID_UUID`, and `ALREADY_RUNNING`. See [Error Handling](#error-handling) for the `SdkError` structure.

## Experimental Flags (internal use only)

When a new TTR SDK feature is implemented, it’s sometimes put behind an experimental flag. This enables the engineering team to provide new features to you more quickly, while still being able to change feature APIs before they move to a stable release. The experimental flag is then removed once the feature moves to a stable release.

Using functionality that’s behind an experimental flag requires you to enable the flag, or flags, in your application.

You should always enable/disable the experimental flags before using the functionality provided by it. Changing flags in the middle of the process might result in unexpected behaviour.

> **_WARNING:_** Consuming functionality that’s behind an experimental flag might result in unwanted behaviour in your application.

### Enabling flags

To enable an experimental flag in your project, use the `setExperimentalFlags` function of the TireTreadPlugin.

```dart
await tireTreadPlugin.setExperimentalFlags(experimentalFlags: ["Flag_Name"]);
```

> **_NOTE:_** Trying to set a flag that does not exist will not produce any effect, and the flag will be ignored. You will not be notified.

### Removing flags

To remove all experimental flags from your project, use the `clearExperimentalFlags` function of the TireTreadPlugin.

```dart
await tireTreadPlugin.clearExperimentalFlags();
```

### Experimental Flags available

There are no experimental flags currently available.
