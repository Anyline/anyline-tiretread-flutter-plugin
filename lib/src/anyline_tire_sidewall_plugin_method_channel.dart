import 'dart:convert';

import 'package:anyline_tire_tread_plugin/src/anyline_tire_sidewall_plugin_platform_interface.dart';
import 'package:anyline_tire_tread_plugin/src/models/sdk_error.dart';
import 'package:anyline_tire_tread_plugin/src/models/tire_sidewall_config.dart';
import 'package:anyline_tire_tread_plugin/src/models/tire_sidewall_support.dart';
import 'package:anyline_tire_tread_plugin/src/sidewall_constants.dart';
import 'package:anyline_tire_tread_plugin/src/tire_sidewall_outcome.dart';
import 'package:anyline_tire_tread_plugin/src/tire_sidewall_scan_event.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Method-channel implementation for the Tire Sidewall (TSW) scanner.
///
/// Talks over the dedicated `anyline_tire_sidewall_plugin` channel, kept
/// separate from the tire-tread channel.
class MethodChannelAnylineTireSidewallPlugin
    extends AnylineTireSidewallPluginPlatform {
  @visibleForTesting
  final methodChannel = const MethodChannel('anyline_tire_sidewall_plugin');

  // onEvent callbacks of the scans that can still send events, by scan id.
  // A scan's entry goes when its ScannerClosed arrives, or with its outcome
  // when the scan was refused and no scanner was presented. The channel's
  // call handler itself stays installed, so a scan started from onEvent
  // cannot take it away from the scan that is still delivering events.
  final Map<int, void Function(TswScanEvent)> _eventCallbacks = {};
  int _lastScanId = 0;
  bool _callHandlerInstalled = false;

  @override
  Future<TswScanOutcome> scan(
      {required String clientId,
      TireSidewallConfig? config,
      void Function(TswScanEvent event)? onEvent}) async {
    int? scanId;
    if (onEvent != null) {
      _installCallHandler();
      scanId = ++_lastScanId;
      _eventCallbacks[scanId] = onEvent;
    }
    final Map<String, dynamic>? result;
    try {
      result = await methodChannel
          .invokeMapMethod<String, dynamic>(SidewallConstants.METHOD_SCAN, {
        SidewallConstants.EXTRA_CLIENT_ID: clientId,
        SidewallConstants.EXTRA_CONFIG_JSON:
            config == null ? null : jsonEncode(config.toJson()),
        if (scanId != null) SidewallConstants.EXTRA_SCAN_ID: scanId,
      });
    } catch (_) {
      if (scanId != null) _eventCallbacks.remove(scanId);
      rethrow;
    }
    if (result == null) {
      if (scanId != null) _eventCallbacks.remove(scanId);
      return const TswScanFailed(
        error: SdkError(
          code: ErrorCode.unknownError,
          type: ErrorType.scanError,
          message: 'Sidewall scan returned null',
        ),
      );
    }
    final outcome = TswScanOutcome.fromMap(result);
    if (scanId != null && _wasRefused(result, outcome)) {
      _eventCallbacks.remove(scanId);
    }
    return outcome;
  }

  /// Whether the scan ended before a scanner was presented, so no event will
  /// follow: the plugin refused it, or the SDK did (one already running, or an
  /// invalid correlation ID, both checked before the scanner opens).
  static bool _wasRefused(Map<String, dynamic> result, TswScanOutcome outcome) {
    if (result[SidewallConstants.OUTCOME_REFUSED] == true) return true;
    if (outcome is! TswScanFailed) return false;
    return outcome.error.code == ErrorCode.alreadyRunning ||
        outcome.error.code == ErrorCode.invalidUuid;
  }

  void _installCallHandler() {
    if (_callHandlerInstalled) return;
    _callHandlerInstalled = true;
    methodChannel.setMethodCallHandler(_handleNativeCall);
  }

  Future<void> _handleNativeCall(MethodCall call) async {
    if (call.method != SidewallConstants.METHOD_ON_EVENT) return;
    final arguments = call.arguments;
    if (arguments is! Map) return;
    final scanId = arguments[SidewallConstants.EXTRA_SCAN_ID];
    final type = arguments[SidewallConstants.EVENT_TYPE];
    final callback = _eventCallbacks[scanId];
    if (callback == null) return;
    // ScannerClosed is the last event of a scan.
    if (type == SidewallConstants.EVENT_TYPE_SCANNER_CLOSED) {
      _eventCallbacks.remove(scanId);
    }
    final event = tswScanEventFromType(type);
    if (event != null) callback(event);
  }

  @override
  Future<TireSidewallSupport> isSupported() async {
    final result = await methodChannel.invokeMapMethod<String, dynamic>(
        SidewallConstants.METHOD_IS_SUPPORTED);
    if (result == null) {
      return const TireSidewallSupport(supported: false);
    }
    return TireSidewallSupport.fromMap(result);
  }

  @override
  Future<void> resolvePlayServices() async {
    await methodChannel
        .invokeMethod<void>(SidewallConstants.METHOD_RESOLVE_PLAY_SERVICES);
  }
}
