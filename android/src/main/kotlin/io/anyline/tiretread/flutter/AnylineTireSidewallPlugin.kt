package io.anyline.tiretread.flutter

import android.app.Activity
import android.content.Context
import android.os.Handler
import android.os.Looper
import io.anyline.tiretread.sdk.api.AnylineTireSidewallScanner
import io.anyline.tiretread.sdk.api.ErrorCode
import io.anyline.tiretread.sdk.api.SdkError
import io.anyline.tiretread.sdk.api.TswScanEvent
import io.anyline.tiretread.sdk.api.TswScanResult
import io.anyline.tiretread.sdk.api.TswSupportStatus
import io.anyline.tiretread.sdk.tsw.ui.configs.TswScannerConfig
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.launch
import kotlinx.serialization.json.Json
import kotlinx.serialization.json.JsonObject
import kotlinx.serialization.json.contentOrNull
import kotlinx.serialization.json.jsonObject
import kotlinx.serialization.json.jsonPrimitive

/**
 * Bridges the Tire Sidewall (TSW) scanner to Flutter over the dedicated
 * `anyline_tire_sidewall_plugin` channel.
 *
 * Registered and driven by [AnylineTireTreadPlugin], which forwards the
 * FlutterPlugin and ActivityAware lifecycle to this handler (a Flutter package
 * declares a single `pluginClass` per platform, so the second channel is set
 * up from the first plugin).
 */
class AnylineTireSidewallPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {

    private lateinit var channel: MethodChannel
    private var applicationContext: Context? = null
    private var activityPluginBinding: ActivityPluginBinding? = null

    // MethodChannel replies and calls must be on the main thread. The SDK already
    // delivers sidewall results and events there; onMain keeps this true if that
    // ever changes.
    private val mainHandler by lazy { Handler(Looper.getMainLooper()) }
    private val mainScope = CoroutineScope(Dispatchers.Main + SupervisorJob())

    private fun onMain(block: () -> Unit) {
        if (Looper.myLooper() == Looper.getMainLooper()) {
            block()
        } else {
            mainHandler.post(block)
        }
    }

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        applicationContext = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, SidewallConstants.CHANNEL)
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        applicationContext = null
        mainScope.cancel()
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            SidewallConstants.METHOD_SCAN -> {
                val clientId = call.argument<String>(SidewallConstants.EXTRA_CLIENT_ID) ?: ""
                val configJson = call.argument<String>(SidewallConstants.EXTRA_CONFIG_JSON)
                val scanId = call.argument<Int>(SidewallConstants.EXTRA_SCAN_ID)
                scan(clientId, configJson, scanId, result)
            }
            SidewallConstants.METHOD_IS_SUPPORTED -> isSupported(result)
            SidewallConstants.METHOD_RESOLVE_PLAY_SERVICES -> resolvePlayServices(result)
            else -> result.notImplemented()
        }
    }

    // ActivityAware

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activityPluginBinding = binding
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activityPluginBinding = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activityPluginBinding = binding
    }

    override fun onDetachedFromActivity() {
        activityPluginBinding = null
    }

    private fun hostContext(): Context? =
        activityPluginBinding?.activity ?: applicationContext

    // SDK methods

    // [scanId] is set when the Dart caller passed onEvent; only then does the
    // SDK get an onEvent, so a scan without it behaves as before events
    // existed. Each scan replies through its own [result]; the single-flight
    // guard is the SDK's, which refuses a second scan with ALREADY_RUNNING and
    // accepts one started from ScannerClosed.
    private fun scan(clientId: String, configJson: String?, scanId: Int?, result: Result) {
        val context = hostContext()
        if (context == null) {
            result.success(
                refusedOutcome(ErrorCode.INVALID_ARGUMENT, "Plugin is not attached to a context"),
            )
            return
        }

        val onResult: (TswScanResult) -> Unit = { scanResult ->
            onMain { result.success(serialize(scanResult)) }
        }
        val scanner = AnylineTireSidewallScanner()
        val config = buildConfig(configJson)
        if (scanId == null) {
            scanner.scan(from = context, clientId = clientId, config = config, onResult = onResult)
        } else {
            scanner.scan(
                from = context,
                clientId = clientId,
                config = config,
                onEvent = { event -> onMain { sendEvent(scanId, event) } },
                onResult = onResult,
            )
        }
    }

    // Forwards a known SDK event to Dart. An event type this plugin version
    // does not know is not forwarded.
    private fun sendEvent(scanId: Int, event: TswScanEvent) {
        val type = when (event) {
            is TswScanEvent.CameraStarted -> SidewallConstants.EVENT_TYPE_CAMERA_STARTED
            is TswScanEvent.ScannerClosed -> SidewallConstants.EVENT_TYPE_SCANNER_CLOSED
            else -> return
        }
        channel.invokeMethod(
            SidewallConstants.METHOD_ON_EVENT,
            mapOf(SidewallConstants.EXTRA_SCAN_ID to scanId, SidewallConstants.EVENT_TYPE to type),
        )
    }

    private fun isSupported(result: Result) {
        mainScope.launch {
            val status = runCatching { AnylineTireSidewallScanner.isSupported() }
                .getOrElse { t ->
                    TswSupportStatus.Unavailable(
                        error = SdkError(
                            code = ErrorCode.INTERNAL_ERROR,
                            message = t.message ?: "Failed to check device support",
                        ),
                        userResolvable = false,
                    )
                }
            result.success(serialize(status))
        }
    }

    private fun resolvePlayServices(result: Result) {
        val activity: Activity? = activityPluginBinding?.activity
        if (activity != null) {
            AnylineTireSidewallScanner.resolvePlayServices(activity)
        }
        // No-op when no Activity is available (or already resolvable elsewhere).
        result.success(null)
    }

    // Serialization

    private fun serialize(result: TswScanResult): Map<String, Any?> = when (result) {
        is TswScanResult.Completed -> mapOf(
            "kind" to "completed",
            "resultJson" to result.resultJson,
            // ByteArray is Flutter-codec-safe → surfaces as Uint8List in Dart.
            "imageBytes" to result.imageBytes,
            "environmentLighting" to result.scanMetadata.environmentLighting?.name,
        )
        is TswScanResult.Failed -> mapOf(
            "kind" to "failed",
            "error" to result.error.toMap(),
        )
        TswScanResult.Aborted -> mapOf("kind" to "aborted")
    }

    private fun serialize(status: TswSupportStatus): Map<String, Any?> = when (status) {
        is TswSupportStatus.Unavailable -> mapOf(
            "supported" to false,
            "userResolvable" to status.userResolvable,
            "error" to status.error.toMap(),
        )
        else -> mapOf("supported" to true)
    }

    // A scan the plugin refused before presenting a scanner: no event follows.
    private fun refusedOutcome(code: ErrorCode, message: String): Map<String, Any?> = mapOf(
        "kind" to "failed",
        "error" to SdkError(code = code, message = message).toMap(),
        SidewallConstants.OUTCOME_REFUSED to true,
    )

    private fun buildConfig(configJson: String?): TswScannerConfig {
        val config = TswScannerConfig()
        if (configJson.isNullOrBlank()) return config

        val root = runCatching { Json.parseToJsonElement(configJson).jsonObject }
            .getOrNull() ?: return config

        (root["correlationId"]?.jsonPrimitive?.contentOrNull)?.let { config.correlationId = it }

        (root["texts"] as? JsonObject)?.let { texts ->
            fun str(key: String): String? = texts[key]?.jsonPrimitive?.contentOrNull
            str("initializing")?.let { config.texts.textInitializing = it }
            str("alignTire")?.let { config.texts.textAlignTire = it }
            str("moveCloser")?.let { config.texts.textMoveCloser = it }
            str("moveAway")?.let { config.texts.textMoveAway = it }
            str("faceTire")?.let { config.texts.textFaceTire = it }
            str("ready")?.let { config.texts.textReady = it }
            str("holdSteady")?.let { config.texts.textHoldSteady = it }
            str("focusing")?.let { config.texts.textFocusing = it }
            str("calibratingWhiteBalance")?.let { config.texts.textCalibratingWhiteBalance = it }
            str("calibratingExposure")?.let { config.texts.textCalibratingExposure = it }
            str("tooDark")?.let { config.texts.textTooDark = it }
        }
        return config
    }
}
