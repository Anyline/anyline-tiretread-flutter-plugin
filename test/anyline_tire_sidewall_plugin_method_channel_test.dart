import 'dart:convert';

import 'package:anyline_tire_tread_plugin/anyline_tire_tread_plugin.dart';
import 'package:anyline_tire_tread_plugin/src/anyline_tire_sidewall_plugin_method_channel.dart';
import 'package:anyline_tire_tread_plugin/src/sidewall_constants.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MethodChannelAnylineTireSidewallPlugin platform;
  const MethodChannel channel = MethodChannel('anyline_tire_sidewall_plugin');

  setUp(() {
    platform = MethodChannelAnylineTireSidewallPlugin();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  void setMockHandler(
      Future<Object?>? Function(MethodCall methodCall) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, handler);
  }

  group('scan', () {
    test('returns TswScanCompleted with resultJson, image bytes and lighting',
        () async {
      // The returned value is encoded/decoded by StandardMethodCodec, exactly
      // as on a real device: byte arrays round-trip as Uint8List, nested maps
      // as Map<Object?, Object?>.
      setMockHandler((methodCall) async {
        if (methodCall.method == SidewallConstants.METHOD_SCAN) {
          return <String, dynamic>{
            'kind': 'completed',
            'resultJson': '{"foo":"bar"}',
            'imageBytes': Uint8List.fromList([1, 2, 3, 4]),
            'environmentLighting': 'Dark',
          };
        }
        return null;
      });

      final outcome = await platform.scan(clientId: 'client-1');
      expect(outcome, isA<TswScanCompleted>());
      final completed = outcome as TswScanCompleted;
      expect(completed.resultJson, '{"foo":"bar"}');
      expect(completed.imageBytes, Uint8List.fromList([1, 2, 3, 4]));
      expect(completed.lighting, EnvironmentLighting.Dark);
    });

    test('returns TswScanCompleted with null lighting when absent', () async {
      setMockHandler((methodCall) async {
        return <String, dynamic>{
          'kind': 'completed',
          'resultJson': '{}',
          'imageBytes': Uint8List(0),
        };
      });

      final outcome = await platform.scan(clientId: 'client-1');
      expect(outcome, isA<TswScanCompleted>());
      expect((outcome as TswScanCompleted).lighting, isNull);
    });

    test('returns TswScanAborted when native reports aborted', () async {
      setMockHandler(
          (methodCall) async => <String, dynamic>{'kind': 'aborted'});

      final outcome = await platform.scan(clientId: 'client-1');
      expect(outcome, isA<TswScanAborted>());
    });

    test('returns TswScanFailed when native returns null', () async {
      setMockHandler((methodCall) async => null);

      final outcome = await platform.scan(clientId: 'client-1');
      expect(outcome, isA<TswScanFailed>());
    });

    test('returns TswScanFailed with structured error', () async {
      setMockHandler((methodCall) async {
        return <String, dynamic>{
          'kind': 'failed',
          'error': <String, dynamic>{
            'code': 'UPLOAD_FAILED',
            'type': 'NETWORK_ERROR',
            'message': 'Upload failed',
          },
        };
      });

      final outcome = await platform.scan(clientId: 'client-1');
      expect(outcome, isA<TswScanFailed>());
      final failed = outcome as TswScanFailed;
      expect(failed.error.code, ErrorCode.uploadFailed);
      expect(failed.error.type, ErrorType.networkError);
      expect(failed.error.message, 'Upload failed');
    });

    test('passes clientId and config JSON to the method channel', () async {
      Map<String, dynamic>? capturedArguments;
      setMockHandler((methodCall) async {
        if (methodCall.method == SidewallConstants.METHOD_SCAN) {
          capturedArguments =
              Map<String, dynamic>.from(methodCall.arguments as Map);
          return <String, dynamic>{'kind': 'aborted'};
        }
        return null;
      });

      final config = TireSidewallConfig()
        ..correlationId = 'corr-1'
        ..texts = (TireSidewallTexts()..alignTire = 'Align it');
      await platform.scan(clientId: 'client-7', config: config);

      expect(capturedArguments?[SidewallConstants.EXTRA_CLIENT_ID], 'client-7');
      final configJson =
          capturedArguments?[SidewallConstants.EXTRA_CONFIG_JSON] as String?;
      expect(configJson, isNotNull);
      final decoded = jsonDecode(configJson!) as Map<String, dynamic>;
      expect(decoded['correlationId'], 'corr-1');
      expect(
          (decoded['texts'] as Map<String, dynamic>)['alignTire'], 'Align it');
    });

    test('passes null config JSON when no config provided', () async {
      Map<String, dynamic>? capturedArguments;
      setMockHandler((methodCall) async {
        capturedArguments =
            Map<String, dynamic>.from(methodCall.arguments as Map);
        return <String, dynamic>{'kind': 'aborted'};
      });

      await platform.scan(clientId: 'client-7');

      expect(
          capturedArguments?.containsKey(SidewallConstants.EXTRA_CONFIG_JSON),
          true);
      expect(capturedArguments?[SidewallConstants.EXTRA_CONFIG_JSON], isNull);
    });
  });

  group('scan events', () {
    // Sends an event from "native" to Dart, as the bridges do with
    // invokeMethod on the same channel.
    Future<void> sendEvent(Object? scanId, Object? type) async {
      final data = const StandardMethodCodec().encodeMethodCall(MethodCall(
        SidewallConstants.METHOD_ON_EVENT,
        <String, Object?>{
          SidewallConstants.EXTRA_SCAN_ID: scanId,
          SidewallConstants.EVENT_TYPE: type,
        },
      ));
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(channel.name, data, (_) {});
    }

    int scanIdOf(MethodCall call) =>
        (call.arguments as Map)[SidewallConstants.EXTRA_SCAN_ID] as int;

    tearDown(() {
      // The plugin installs its call handler on the channel; remove it so the
      // next test's plugin instance starts clean.
      channel.setMethodCallHandler(null);
    });

    test('maps CameraStarted and ScannerClosed in the order native sends them',
        () async {
      final log = <String>[];
      setMockHandler((call) async {
        final scanId = scanIdOf(call);
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_CAMERA_STARTED);
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);
        return <String, dynamic>{
          'kind': 'completed',
          'resultJson': '{}',
          'imageBytes': Uint8List(0),
        };
      });

      final outcome = await platform.scan(
        clientId: 'client-1',
        onEvent: (event) => log.add(event.runtimeType.toString()),
      );
      log.add('outcome');

      expect(outcome, isA<TswScanCompleted>());
      expect(log, ['TswCameraStarted', 'TswScannerClosed', 'outcome']);
    });

    test('delivers ScannerClosed only once', () async {
      final events = <TswScanEvent>[];
      setMockHandler((call) async {
        final scanId = scanIdOf(call);
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);
        return <String, dynamic>{'kind': 'aborted'};
      });

      await platform.scan(clientId: 'client-1', onEvent: events.add);

      expect(events.whereType<TswScannerClosed>(), hasLength(1));
    });

    test('ignores an unknown event type', () async {
      final events = <TswScanEvent>[];
      setMockHandler((call) async {
        final scanId = scanIdOf(call);
        await sendEvent(scanId, 'someFutureEvent');
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);
        return <String, dynamic>{'kind': 'aborted'};
      });

      final outcome =
          await platform.scan(clientId: 'client-1', onEvent: events.add);

      expect(outcome, isA<TswScanAborted>());
      expect(events, hasLength(1));
      expect(events.single, isA<TswScannerClosed>());
    });

    test('ignores an event for an unknown scan', () async {
      final events = <TswScanEvent>[];
      setMockHandler((call) async {
        await sendEvent(
            scanIdOf(call) + 100, SidewallConstants.EVENT_TYPE_CAMERA_STARTED);
        return <String, dynamic>{'kind': 'aborted'};
      });

      await platform.scan(clientId: 'client-1', onEvent: events.add);

      expect(events, isEmpty);
    });

    test('a second scan started from ScannerClosed keeps both scans working',
        () async {
      final firstEvents = <TswScanEvent>[];
      final secondEvents = <TswScanEvent>[];
      Future<TswScanOutcome>? second;
      var calls = 0;
      setMockHandler((call) async {
        final scanId = scanIdOf(call);
        calls++;
        if (calls == 1) {
          await sendEvent(scanId, SidewallConstants.EVENT_TYPE_CAMERA_STARTED);
          await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);
          return <String, dynamic>{
            'kind': 'completed',
            'resultJson': '{"first":true}',
            'imageBytes': Uint8List(0),
          };
        }
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_CAMERA_STARTED);
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);
        return <String, dynamic>{'kind': 'aborted'};
      });

      final first = await platform.scan(
        clientId: 'client-1',
        onEvent: (event) {
          firstEvents.add(event);
          if (event is TswScannerClosed) {
            second =
                platform.scan(clientId: 'client-1', onEvent: secondEvents.add);
          }
        },
      );

      expect(first, isA<TswScanCompleted>());
      expect((first as TswScanCompleted).resultJson, '{"first":true}');
      expect(second, isNotNull);
      expect(await second, isA<TswScanAborted>());
      expect(firstEvents.map((e) => e.runtimeType),
          [TswCameraStarted, TswScannerClosed]);
      expect(secondEvents.map((e) => e.runtimeType),
          [TswCameraStarted, TswScannerClosed]);
    });

    for (final refusal in <String, Map<String, dynamic>>{
      'by the plugin': {
        'kind': 'failed',
        'error': {'code': 'INVALID_ARGUMENT', 'message': 'no host'},
        SidewallConstants.OUTCOME_REFUSED: true,
      },
      'by the SDK, already running': {
        'kind': 'failed',
        'error': {'code': 'ALREADY_RUNNING', 'message': 'busy'},
      },
      'by the SDK, invalid correlation ID': {
        'kind': 'failed',
        'error': {'code': 'INVALID_UUID', 'message': 'bad id'},
      },
    }.entries) {
      test('a scan refused ${refusal.key} gets no later event', () async {
        final events = <TswScanEvent>[];
        late int scanId;
        setMockHandler((call) async {
          scanId = scanIdOf(call);
          return refusal.value;
        });

        final outcome =
            await platform.scan(clientId: 'client-1', onEvent: events.add);
        await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);

        expect(outcome, isA<TswScanFailed>());
        expect(events, isEmpty);
      });
    }

    test('a failed scan that presented a scanner still gets ScannerClosed',
        () async {
      final events = <TswScanEvent>[];
      late int scanId;
      setMockHandler((call) async {
        scanId = scanIdOf(call);
        return <String, dynamic>{
          'kind': 'failed',
          'error': {'code': 'UPLOAD_FAILED', 'message': 'offline'},
        };
      });

      await platform.scan(clientId: 'client-1', onEvent: events.add);
      await sendEvent(scanId, SidewallConstants.EVENT_TYPE_SCANNER_CLOSED);

      expect(events.single, isA<TswScannerClosed>());
    });

    test('a scan without onEvent sends no scan id', () async {
      Map<String, dynamic>? capturedArguments;
      setMockHandler((call) async {
        capturedArguments = Map<String, dynamic>.from(call.arguments as Map);
        return <String, dynamic>{'kind': 'aborted'};
      });

      final outcome = await platform.scan(clientId: 'client-1');

      expect(outcome, isA<TswScanAborted>());
      expect(capturedArguments?.containsKey(SidewallConstants.EXTRA_SCAN_ID),
          false);
    });
  });

  group('isSupported', () {
    test('returns supported when native reports supported', () async {
      setMockHandler((methodCall) async {
        if (methodCall.method == SidewallConstants.METHOD_IS_SUPPORTED) {
          return <String, dynamic>{'supported': true};
        }
        return null;
      });

      final support = await platform.isSupported();
      expect(support.supported, true);
      expect(support.error, isNull);
    });

    test('returns unavailable with userResolvable error', () async {
      setMockHandler((methodCall) async {
        if (methodCall.method == SidewallConstants.METHOD_IS_SUPPORTED) {
          return <String, dynamic>{
            'supported': false,
            'userResolvable': true,
            'error': <String, dynamic>{
              'code': 'PLAY_SERVICES_UNAVAILABLE',
              'type': 'SCAN_ERROR',
              'message': 'Play Services unavailable',
            },
          };
        }
        return null;
      });

      final support = await platform.isSupported();
      expect(support.supported, false);
      expect(support.userResolvable, true);
      expect(support.error?.code, ErrorCode.playServicesUnavailable);
    });

    test('returns unsupported when native returns null', () async {
      setMockHandler((methodCall) async => null);

      final support = await platform.isSupported();
      expect(support.supported, false);
    });
  });

  group('resolvePlayServices', () {
    test('invokes the resolve method on the channel', () async {
      var invoked = false;
      setMockHandler((methodCall) async {
        if (methodCall.method ==
            SidewallConstants.METHOD_RESOLVE_PLAY_SERVICES) {
          invoked = true;
        }
        return null;
      });

      await platform.resolvePlayServices();
      expect(invoked, true);
    });
  });

  group('TswScanOutcome.fromMap', () {
    test('maps an unknown kind to TswScanFailed', () {
      final outcome =
          TswScanOutcome.fromMap(<String, dynamic>{'kind': 'something-else'});
      expect(outcome, isA<TswScanFailed>());
      expect((outcome as TswScanFailed).error.code, ErrorCode.unknownError);
    });
  });

  group('EnvironmentLighting.fromName', () {
    test('parses known names and null-safes unknown/absent', () {
      expect(EnvironmentLighting.fromName('Good'), EnvironmentLighting.Good);
      expect(
          EnvironmentLighting.fromName('Bright'), EnvironmentLighting.Bright);
      expect(EnvironmentLighting.fromName(null), isNull);
      expect(EnvironmentLighting.fromName('nope'), isNull);
    });
  });
}
