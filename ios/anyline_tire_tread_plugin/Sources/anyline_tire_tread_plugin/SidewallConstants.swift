import Foundation

/// Method and argument keys for the `anyline_tire_sidewall_plugin` channel.
/// Kept separate from `Constants` because the Tire Sidewall (TSW) scanner is a
/// distinct product exposed over its own method channel.
struct SidewallConstants {
    static let CHANNEL = "anyline_tire_sidewall_plugin"

    static let METHOD_SCAN = "METHOD_SIDEWALL_SCAN"
    static let METHOD_IS_SUPPORTED = "METHOD_SIDEWALL_IS_SUPPORTED"
    static let METHOD_RESOLVE_PLAY_SERVICES = "METHOD_SIDEWALL_RESOLVE_PLAY_SERVICES"

    // Native to Dart: a scan event. Arguments: EXTRA_SCAN_ID and EVENT_TYPE.
    static let METHOD_ON_EVENT = "METHOD_SIDEWALL_ON_EVENT"

    static let EXTRA_CLIENT_ID = "EXTRA_CLIENT_ID"
    static let EXTRA_CONFIG_JSON = "EXTRA_CONFIG_JSON"
    // Sent with METHOD_SCAN only when the Dart caller passed onEvent; events carry it back.
    static let EXTRA_SCAN_ID = "EXTRA_SCAN_ID"

    static let EVENT_TYPE = "eventType"
    static let EVENT_TYPE_CAMERA_STARTED = "cameraStarted"
    static let EVENT_TYPE_SCANNER_CLOSED = "scannerClosed"

    // Outcome key: true when the plugin refused the scan before presenting a scanner.
    static let OUTCOME_REFUSED = "refused"
}
