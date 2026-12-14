// ignore_for_file: constant_identifier_names

/// Method and argument keys for the `anyline_tire_sidewall_plugin` channel.
///
/// Kept separate from the tire-tread `Constants` because the Tire Sidewall
/// (TSW) scanner is a distinct product exposed over its own method channel.
class SidewallConstants {
  static const String METHOD_SCAN = 'METHOD_SIDEWALL_SCAN';
  static const String METHOD_IS_SUPPORTED = 'METHOD_SIDEWALL_IS_SUPPORTED';
  static const String METHOD_RESOLVE_PLAY_SERVICES =
      'METHOD_SIDEWALL_RESOLVE_PLAY_SERVICES';

  // Native to Dart: a scan event. Arguments: EXTRA_SCAN_ID and EVENT_TYPE.
  static const String METHOD_ON_EVENT = 'METHOD_SIDEWALL_ON_EVENT';

  static const String EXTRA_CLIENT_ID = 'EXTRA_CLIENT_ID';
  static const String EXTRA_CONFIG_JSON = 'EXTRA_CONFIG_JSON';
  // Sent with `scan` only when the caller passed onEvent; events carry it back.
  static const String EXTRA_SCAN_ID = 'EXTRA_SCAN_ID';

  static const String EVENT_TYPE = 'eventType';
  static const String EVENT_TYPE_CAMERA_STARTED = 'cameraStarted';
  static const String EVENT_TYPE_SCANNER_CLOSED = 'scannerClosed';

  // Keys present in the outcome map returned by the native `scan` handler.
  static const String OUTCOME_KIND = 'kind';
  static const String OUTCOME_RESULT_JSON = 'resultJson';
  static const String OUTCOME_IMAGE_BYTES = 'imageBytes';
  static const String OUTCOME_ENVIRONMENT_LIGHTING = 'environmentLighting';
  static const String OUTCOME_ERROR = 'error';
  // true when the plugin refused the scan before any scanner was presented.
  static const String OUTCOME_REFUSED = 'refused';

  static const String KIND_COMPLETED = 'completed';
  static const String KIND_ABORTED = 'aborted';
  static const String KIND_FAILED = 'failed';

  // Keys present in the support-status map returned by `isSupported`.
  static const String SUPPORT_SUPPORTED = 'supported';
  static const String SUPPORT_USER_RESOLVABLE = 'userResolvable';
  static const String SUPPORT_ERROR = 'error';
}
