import 'package:anyline_tire_tread_plugin/src/sidewall_constants.dart';

/// An event from a running Tire Sidewall (TSW) scan, delivered to the
/// `onEvent` callback of `TireSidewallPlugin.scan`.
///
/// Mirrors the SDK's `TswScanEvent`. New event types may be added in later
/// plugin versions, so a `switch` over a [TswScanEvent] needs a `default`
/// branch. Apps cannot create or extend events.
abstract base class TswScanEvent {
  const TswScanEvent._();
}

/// The scanner's camera delivered its first frame.
///
/// Sent at most once per scan, always before [TswScannerClosed]. Not sent when
/// the camera never starts, for example when the user closes the scanner
/// first.
final class TswCameraStarted extends TswScanEvent {
  const TswCameraStarted._() : super._();

  @override
  String toString() => 'TswCameraStarted';
}

/// The scanner is completely finished with the screen and the camera: its
/// screen is gone and the camera is released.
///
/// Sent exactly once for every scan that presented a scanner, also when the
/// scan was aborted or failed. From here on it is safe to show your own
/// screen or to start another camera-based scan, also another
/// `TireSidewallPlugin.scan`. Says nothing about the reading itself: that is
/// the outcome `scan` completes with, which can arrive before or after this
/// event. The SDK waits at most 2 seconds for the camera to close, then sends
/// this event anyway.
final class TswScannerClosed extends TswScanEvent {
  const TswScannerClosed._() : super._();

  @override
  String toString() => 'TswScannerClosed';
}

/// Maps a wire event type to its event, or `null` for a type this plugin
/// version does not know. Internal: not exported from the package.
TswScanEvent? tswScanEventFromType(Object? type) {
  switch (type) {
    case SidewallConstants.EVENT_TYPE_CAMERA_STARTED:
      return const TswCameraStarted._();
    case SidewallConstants.EVENT_TYPE_SCANNER_CLOSED:
      return const TswScannerClosed._();
    default:
      return null;
  }
}
