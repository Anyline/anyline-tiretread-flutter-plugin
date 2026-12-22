import 'package:anyline_tire_tread_plugin/src/enum/measurement_status.dart';
import 'package:anyline_tire_tread_plugin/src/enum/movement_direction.dart';
import 'package:anyline_tire_tread_plugin/src/models/tread_depth_result.dart';
import 'package:flutter_test/flutter_test.dart';

/// SDK v15 serializes results with kotlinx `encodeDefaults=false`, so any
/// field that equals its default (`available=false`, `value_mm=0.0`,
/// `value_inch=0.0`, `value_inch_32nds=0`) is OMITTED from the JSON.
/// Parsing must tolerate partially-present region maps.
void main() {
  group('TreadResultRegion.fromJson (v15 partial JSON)', () {
    test('parses fully populated region', () {
      final region = TreadResultRegion.fromJson({
        'available': true,
        'value_mm': 4.2,
        'value_inch': 0.16535433070866143,
        'value_inch_32nds': 5,
      });
      expect(region.available, true);
      expect(region.valueMm, 4.2);
      expect(region.valueInch32nds, 5);
    });

    test('tolerates omitted "available" (default false, non-zero value)', () {
      // SDK omits available=false; value_mm present.
      final region = TreadResultRegion.fromJson({
        'value_mm': 3.0,
        'value_inch': 0.11811023622047245,
        'value_inch_32nds': 4,
      });
      expect(region.available, false);
      expect(region.valueMm, 3.0);
    });

    test('tolerates omitted value fields (available=true, 0.0 mm reading)', () {
      // Fully worn tire: value_mm == 0.0 is omitted by the SDK serializer.
      final region = TreadResultRegion.fromJson({'available': true});
      expect(region.available, true);
      expect(region.valueMm, 0.0);
      expect(region.valueInch, 0.0);
      expect(region.valueInch32nds, 0);
    });

    test('tolerates integer-encoded numeric values', () {
      final region = TreadResultRegion.fromJson({
        'available': true,
        'value_mm': 4,
        'value_inch_32nds': 5,
      });
      expect(region.valueMm, 4.0);
    });
  });

  group('MeasurementInfo (v15 typed status + additionalContext)', () {
    test('parses typed status and additionalContext', () {
      final info = MeasurementInfo.fromJson({
        'measurementUUID': 'uuid-2',
        'status': 'ResultReady',
        'additionalContext': {'correlationId': 'corr-1'},
      });
      expect(info.measurementUUID, 'uuid-2');
      expect(info.status, MeasurementStatus.ResultReady);
      expect(info.additionalContext?.correlationId, 'corr-1');
    });

    test('status parsing is case-insensitive', () {
      final info = MeasurementInfo.fromJson({'status': 'resultandreportready'});
      expect(info.status, MeasurementStatus.ResultAndReportReady);
    });

    test('unrecognized status -> Unknown; absent status -> null', () {
      expect(MeasurementInfo.fromJson({'status': 'wat'}).status,
          MeasurementStatus.Unknown);
      expect(MeasurementInfo.fromJson({'measurementUUID': 'x'}).status, isNull);
    });
  });

  group('MeasurementMetadata / MovementDirection (v15)', () {
    test('parses measurementMetadata.movementDirection', () {
      final result = TreadDepthResult.fromJson({
        'global': {'available': true, 'value_mm': 4.0},
        'measurementMetadata': {'movementDirection': 'LeftToRight'},
      });
      expect(result.measurementMetadata?.movementDirection,
          MovementDirection.LeftToRight);
    });

    test('movementDirection case-insensitive; metadata absent -> null', () {
      expect(
          TreadDepthResult.fromJson({
            'measurementMetadata': {'movementDirection': 'righttoleft'}
          }).measurementMetadata?.movementDirection,
          MovementDirection.RightToLeft);
      expect(
          TreadDepthResult.fromJson({
            'global': {'available': true}
          }).measurementMetadata,
          isNull);
    });
  });

  group('TreadResultRegion global initializers', () {
    test('initGlobalMm sets available + value and derives units', () {
      final region = TreadResultRegion.initGlobalMm(7.5);
      expect(region.available, true);
      expect(region.valueMm, 7.5);
      expect(region.valueInch, closeTo(7.5 / 25.4, 1e-9));
      expect(region.valueInch32nds, (7.5 / 25.4 * 32).round());
    });

    test('initGlobalInch sets available + value and derives mm', () {
      final region = TreadResultRegion.initGlobalInch(0.25);
      expect(region.available, true);
      expect(region.valueInch, 0.25);
      expect(region.valueMm, closeTo(0.25 * 25.4, 1e-9));
      expect(region.valueInch32nds, 8);
    });
  });

  group('ShoulderWear (BETA)', () {
    test('parses shoulder_wear on a region', () {
      final region = TreadResultRegion.fromJson({
        'available': true,
        'value_mm': 4.0,
        'shoulder_wear': {'worn': true},
      });
      expect(region.shoulderWear?.isWorn, true);
    });

    test('absent or null shoulder_wear -> null', () {
      expect(
          TreadResultRegion.fromJson({'value_mm': 4.0}).shoulderWear, isNull);
      expect(
          TreadResultRegion.fromJson({'value_mm': 4.0, 'shoulder_wear': null})
              .shoulderWear,
          isNull);
    });

    test('toJson writes shoulder_wear only when set', () {
      final withEstimate = TreadResultRegion.fromJson({
        'shoulder_wear': {'worn': false}
      });
      expect(withEstimate.toJson()['shoulder_wear'], {'worn': false});
      expect(
          TreadResultRegion.fromJson(withEstimate.toJson())
              .shoulderWear
              ?.isWorn,
          false);
      expect(TreadResultRegion.initGlobalMm(4.2).toJson(),
          isNot(contains('shoulder_wear')));
    });

    test('result carries shoulder wear on the outer regions only', () {
      final result = TreadDepthResult.fromJson({
        'global': {'available': true, 'value_mm': 4.5},
        'regions': [
          {
            'available': true,
            'value_mm': 4.0,
            'shoulder_wear': {'worn': true}
          },
          {'available': true, 'value_mm': 5.0},
          {
            'available': true,
            'value_mm': 4.5,
            'shoulder_wear': {'worn': false}
          },
        ],
      });
      expect(result.regions!.first.shoulderWear?.isWorn, true);
      expect(result.regions![1].shoulderWear, isNull);
      expect(result.regions!.last.shoulderWear?.isWorn, false);
      expect(result.global?.shoulderWear, isNull);
    });
  });

  group('TreadDepthResult.fromJson (v15 payload)', () {
    test('parses result with empty (all-defaults) regions filtered out', () {
      final result = TreadDepthResult.fromJson({
        'global': {'available': true, 'value_mm': 4.2},
        'regions': [
          <String, dynamic>{},
          {'available': true, 'value_mm': 3.1},
        ],
        'measurementInfo': {
          'measurementUUID': 'uuid-1',
          'status': 'ResultReady',
        },
      });
      expect(result.global?.valueMm, 4.2);
      expect(result.regions, hasLength(1));
      expect(result.measurementInfo?.measurementUUID, 'uuid-1');
    });

    test('minimumValue falls back to global when no region is available', () {
      final result = TreadDepthResult.fromJson({
        'global': {'available': true, 'value_mm': 4.2},
        'regions': [
          {'value_mm': 2.5}, // available omitted -> false
        ],
      });
      expect(result.minimumValue?.valueMm, 4.2);
    });

    test('minimumValue picks lowest available region', () {
      final result = TreadDepthResult.fromJson({
        'global': {'available': true, 'value_mm': 4.2},
        'regions': [
          {'available': true, 'value_mm': 3.1},
          {'available': true, 'value_mm': 2.8},
          {'value_mm': 0.5}, // not available, must be ignored
        ],
      });
      expect(result.minimumValue?.valueMm, 2.8);
    });

    test('parses result with partial region maps without crashing', () {
      final result = TreadDepthResult.fromJson({
        'global': {'available': true},
        'regions': [
          {'value_mm': 2.5},
          {'available': true},
        ],
      });
      expect(result.regions, hasLength(2));
      expect(result.regions![0].available, false);
      expect(result.regions![0].valueMm, 2.5);
      expect(result.regions![1].available, true);
      expect(result.regions![1].valueMm, 0.0);
    });
  });

  /// The native SDK keeps the value in millimeters and derives the inch values
  /// from it. Only `value_mm` reaches the backend, so every way of
  /// setting a value must end up in `valueMm` and in `toJson()['value_mm']`.
  group('TreadResultRegion millimeters as source of truth', () {
    const mmPer32nd = 25.4 / 32;

    test('initInch32nds derives mm and round-trips the 32nds', () {
      final region =
          TreadResultRegion.initInch32nds(available: true, valueInch32nds: 10);
      expect(region.available, true);
      expect(region.valueMm, closeTo(10 * mmPer32nd, 1e-9));
      expect(region.valueInch, closeTo(10 / 32, 1e-9));
      expect(region.valueInch32nds, 10);
      expect(region.toJson()['value_mm'], closeTo(7.9375, 1e-9));
    });

    test('default constructor with only valueInch32nds sends the matching mm',
        () {
      final region = TreadResultRegion(available: true, valueInch32nds: 10);
      expect(region.toJson()['value_mm'], closeTo(7.9375, 1e-9));
    });

    test('default constructor with only valueInch sends the matching mm', () {
      final region = TreadResultRegion(available: true, valueInch: 0.25);
      expect(region.valueMm, closeTo(6.35, 1e-9));
      expect(region.valueInch32nds, 8);
    });

    test('default constructor prefers valueMm, then valueInch', () {
      expect(
          TreadResultRegion(valueMm: 3.0, valueInch: 1.0, valueInch32nds: 1)
              .valueMm,
          3.0);
      expect(TreadResultRegion(valueInch: 0.25, valueInch32nds: 1).valueMm,
          closeTo(6.35, 1e-9));
    });

    test('default constructor without arguments is unavailable and 0', () {
      final region = TreadResultRegion();
      expect(region.available, false);
      expect(region.valueMm, 0.0);
      expect(region.valueInch, 0.0);
      expect(region.valueInch32nds, 0);
    });

    test('editing 32nds or inches on a scanned region updates the mm sent', () {
      final region =
          TreadResultRegion.fromJson({'available': true, 'value_mm': 4.0});
      region.valueInch32nds = 10;
      expect(region.toJson()['value_mm'], closeTo(7.9375, 1e-9));
      region.valueInch = 0.25;
      expect(region.toJson()['value_mm'], closeTo(6.35, 1e-9));
    });

    test('inch values follow a changed valueMm', () {
      final region = TreadResultRegion.initMm(available: true, valueMm: 4.0);
      region.valueMm = 7.9375;
      expect(region.valueInch, closeTo(0.3125, 1e-9));
      expect(region.valueInch32nds, 10);
    });

    test('fromJson derives the inch values from value_mm', () {
      final region = TreadResultRegion.fromJson({
        'available': true,
        'value_mm': 4.0,
        'value_inch': 9.0,
        'value_inch_32nds': 99,
      });
      expect(region.valueInch, closeTo(4.0 / 25.4, 1e-9));
      expect(region.valueInch32nds, 5);
    });

    test('32nds round half to even, like Kotlin round() in the native SDK', () {
      // Both values give exactly x.5 32nds; Dart's round() would give 1 and 7.
      expect(TreadResultRegion.initGlobalMm(0.396875).valueInch32nds, 0);
      expect(TreadResultRegion.initGlobalMm(5.159375).valueInch32nds, 6);
    });

    test('millimeterToInch32nds no longer changes the region', () {
      final region = TreadResultRegion.initMm(available: true, valueMm: 4.0);
      region.millimeterToInch32nds();
      expect(region.valueMm, 4.0);
      expect(region.valueInch32nds, 5);
    });
  });
}
