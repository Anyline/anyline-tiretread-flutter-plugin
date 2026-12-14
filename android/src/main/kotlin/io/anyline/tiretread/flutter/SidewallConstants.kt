package io.anyline.tiretread.flutter

/// Method and argument keys for the `anyline_tire_sidewall_plugin` channel.
/// Kept separate from [Constants] because the Tire Sidewall (TSW) scanner is a
/// distinct product exposed over its own method channel.
object SidewallConstants {
    const val CHANNEL = "anyline_tire_sidewall_plugin"

    const val METHOD_SCAN = "METHOD_SIDEWALL_SCAN"
    const val METHOD_IS_SUPPORTED = "METHOD_SIDEWALL_IS_SUPPORTED"
    const val METHOD_RESOLVE_PLAY_SERVICES = "METHOD_SIDEWALL_RESOLVE_PLAY_SERVICES"

    // Native to Dart: a scan event. Arguments: EXTRA_SCAN_ID and EVENT_TYPE.
    const val METHOD_ON_EVENT = "METHOD_SIDEWALL_ON_EVENT"

    const val EXTRA_CLIENT_ID = "EXTRA_CLIENT_ID"
    const val EXTRA_CONFIG_JSON = "EXTRA_CONFIG_JSON"
    // Sent with METHOD_SCAN only when the Dart caller passed onEvent; events carry it back.
    const val EXTRA_SCAN_ID = "EXTRA_SCAN_ID"

    const val EVENT_TYPE = "eventType"
    const val EVENT_TYPE_CAMERA_STARTED = "cameraStarted"
    const val EVENT_TYPE_SCANNER_CLOSED = "scannerClosed"

    // Outcome key: true when the plugin refused the scan before presenting a scanner.
    const val OUTCOME_REFUSED = "refused"
}
