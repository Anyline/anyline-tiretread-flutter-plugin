// ignore_for_file: avoid_dynamic_calls, inference_failure_on_untyped_parameter

import 'package:anyline_tire_tread_plugin/src/enum/measurement_status.dart';
import 'package:anyline_tire_tread_plugin/src/models/additional_context.dart';
import 'package:anyline_tire_tread_plugin/src/models/measurement_metadata.dart';

/// Represents the complete tread depth measurement result from a tire scan.
///
/// Contains global measurements, regional measurements, and metadata about
/// the measurement process.
class TreadDepthResult {
  /// Creates a new instance of [TreadDepthResult].
  ///
  /// All parameters are optional and can be null if not available.
  TreadDepthResult(
      {this.global,
      this.regions,
      this.measurementInfo,
      this.measurementMetadata});

  /// Creates a [TreadDepthResult] from a JSON map.
  ///
  /// Parses global measurements, regional measurements, and measurement metadata.
  TreadDepthResult.fromJson(Map<String, dynamic> json) {
    global = json['global'] != null
        ? TreadResultRegion.fromJson(json['global'] as Map<String, dynamic>)
        : null;
    if (json['regions'] != null) {
      regions = (json['regions'] as List)
          .cast<Map<String, dynamic>>()
          .where((regionMap) => regionMap.isNotEmpty)
          .map((regionMap) => TreadResultRegion.fromJson(regionMap))
          .toList();
    }
    measurementInfo = json['measurementInfo'] != null
        ? MeasurementInfo.fromJson(
            json['measurementInfo'] as Map<String, dynamic>)
        : null;
    measurementMetadata = json['measurementMetadata'] != null
        ? MeasurementMetadata.fromJson(
            json['measurementMetadata'] as Map<String, dynamic>)
        : null;
  }

  /// Global (average) tread depth measurement across the entire tire.
  TreadResultRegion? global;

  /// List of regional tread depth measurements for specific tire sections.
  List<TreadResultRegion>? regions;

  /// Metadata about the measurement, including UUID and status.
  MeasurementInfo? measurementInfo;

  /// Capture metadata (e.g. movement direction). New in SDK v15.
  MeasurementMetadata? measurementMetadata;

  /// Gets the region with the minimum tread depth value.
  ///
  /// Returns the region with the lowest measurement among available regions,
  /// or the global measurement if no regional data is available.
  TreadResultRegion? get minimumValue {
    final availableRegions =
        regions?.where((region) => region.available).toList();
    if (availableRegions == null || availableRegions.isEmpty) {
      return global;
    }
    return availableRegions.reduce(
        (current, next) => current.valueMm < next.valueMm ? current : next);
  }

  /// Converts this result to a JSON map.
  ///
  /// Only includes non-null values in the output.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (global != null) {
      data['global'] = global!.toJson();
    }
    if (regions != null) {
      data['regions'] = regions!.map((v) => v.toJson()).toList();
    }
    if (measurementInfo != null) {
      data['measurementInfo'] = measurementInfo!.toJson();
    }
    if (measurementMetadata != null) {
      data['measurementMetadata'] = measurementMetadata!.toJson();
    }
    return data;
  }
}

/// Metadata about a tire tread measurement.
///
/// Contains the unique identifier for the measurement and its processing status.
class MeasurementInfo {
  /// Creates a new instance of [MeasurementInfo].
  MeasurementInfo({this.measurementUUID, this.status, this.additionalContext});

  /// Creates a [MeasurementInfo] from a JSON map.
  ///
  /// Parses the measurement UUID, typed [status] and any [additionalContext]
  /// the SDK echoes back.
  MeasurementInfo.fromJson(Map<String, dynamic> json) {
    measurementUUID = json['measurementUUID'] as String?;
    final rawStatus = json['status'] as String?;
    status = rawStatus == null ? null : MeasurementStatus.fromString(rawStatus);
    additionalContext = json['additionalContext'] != null
        ? AdditionalContext.fromJson(
            json['additionalContext'] as Map<String, dynamic>)
        : null;
  }

  /// Unique identifier for this measurement.
  String? measurementUUID;

  /// Typed processing status of the measurement.
  MeasurementStatus? status;

  /// Context the SDK echoes back (correlation ID, tire position).
  AdditionalContext? additionalContext;

  /// Converts this measurement info to a JSON map.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['measurementUUID'] = measurementUUID;
    if (status != null) data['status'] = status!.name;
    if (additionalContext != null) {
      data['additionalContext'] = additionalContext!.toJson();
    }
    return data;
  }
}

/// Represents a tread depth measurement for a specific region or the entire tire.
///
/// The value is stored in millimeters, like in the native SDK. [valueInch]
/// and [valueInch32nds] are derived from [valueMm], and setting either one
/// sets [valueMm]. Only the millimeter value is sent with
/// `sendTreadDepthResultFeedback`.
class TreadResultRegion {
  /// Creates a new instance of [TreadResultRegion].
  ///
  /// Without arguments, the region is not available and its value is 0. The
  /// value is taken from `valueMm` when it is given, else from `valueInch`,
  /// else from `valueInch32nds`.
  TreadResultRegion({
    this.available = false,
    double? valueMm,
    double? valueInch,
    int? valueInch32nds,
  }) : valueMm = valueMm ??
            (valueInch != null
                ? _inchToMillimeter(valueInch)
                : valueInch32nds != null
                    ? _inch32ndsToMillimeter(valueInch32nds)
                    : 0.0);

  /// Creates a [TreadResultRegion] from a millimeter value.
  TreadResultRegion.initMm({required this.available, required this.valueMm});

  /// Creates a [TreadResultRegion] from an inch value.
  TreadResultRegion.initInch(
      {required this.available, required double valueInch})
      : valueMm = _inchToMillimeter(valueInch);

  /// Creates a [TreadResultRegion] from a value in 32nds of an inch.
  TreadResultRegion.initInch32nds(
      {required this.available, required int valueInch32nds})
      : valueMm = _inch32ndsToMillimeter(valueInch32nds);

  /// Creates a global (average) measurement from a millimeter value.
  TreadResultRegion.initGlobalMm(double value)
      : this.initMm(available: true, valueMm: value);

  /// Creates a global (average) measurement from an inch value.
  TreadResultRegion.initGlobalInch(double value)
      : this.initInch(available: true, valueInch: value);

  /// Creates a [TreadResultRegion] from a JSON map.
  ///
  /// SDK v15 omits fields that equal their defaults (`available=false`,
  /// `value_mm=0.0`, ...) from the serialized JSON, so every field must be
  /// treated as optional. The inch values are derived from `value_mm`;
  /// `value_inch` and `value_inch_32nds` in the map are not read.
  TreadResultRegion.fromJson(Map<String, dynamic> json)
      : available = json['available'] as bool? ?? false,
        valueMm = (json['value_mm'] as num?)?.toDouble() ?? 0.0,
        shoulderWear = json['shoulder_wear'] != null
            ? ShoulderWear.fromJson(
                json['shoulder_wear'] as Map<String, dynamic>)
            : null;

  /// Whether this measurement is available and valid.
  bool available;

  /// Tread depth value in millimeters.
  double valueMm;

  /// Tread depth value in inches, derived from [valueMm].
  double get valueInch => _millimeterToInch(valueMm);

  /// Sets [valueMm] from an inch value.
  set valueInch(double value) => valueMm = _inchToMillimeter(value);

  /// Tread depth value in 32nds of an inch (common US tire measurement),
  /// derived from [valueMm].
  int get valueInch32nds => _millimeterToInch32nds(valueMm);

  /// Sets [valueMm] from a value in 32nds of an inch.
  set valueInch32nds(int value) => valueMm = _inch32ndsToMillimeter(value);

  /// BETA: Shoulder wear estimate, set only on the first and the last region.
  ///
  /// Null on the middle regions, on the global result, when
  /// `shoulderWearEnabled` was not set on `TireTreadPlugin.initialize`, and
  /// whenever there is no estimate.
  ShoulderWear? shoulderWear;

  /// Does nothing: [valueInch32nds] is always derived from [valueMm]. Kept
  /// so that existing calls still compile.
  void millimeterToInch32nds() {}

  /// Converts this region to a JSON map.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['available'] = available;
    data['value_mm'] = valueMm;
    data['value_inch'] = valueInch;
    data['value_inch_32nds'] = valueInch32nds;
    if (shoulderWear != null) {
      data['shoulder_wear'] = shoulderWear!.toJson();
    }
    return data;
  }
}

// Unit conversions as in the native SDK (DistanceUnitConvert.kt), in the same
// order of operations, so both give the same values.
double _inchToMillimeter(double inch) => inch * 25.4;

double _millimeterToInch(double millimeter) => millimeter / 25.4;

double _inch32ndsToMillimeter(int inch32nds) =>
    _inchToMillimeter(inch32nds / 32.0);

int _millimeterToInch32nds(double millimeter) =>
    _roundHalfEven(_millimeterToInch(millimeter) * 32);

// Kotlin's round() rounds ties to the even integer; Dart's round() rounds them
// away from zero.
int _roundHalfEven(double value) {
  final floor = value.floor();
  final fraction = value - floor;
  if (fraction > 0.5) return floor + 1;
  if (fraction < 0.5) return floor;
  return floor.isEven ? floor : floor + 1;
}

/// BETA: Shoulder wear estimate for the tire shoulder next to an outer region.
///
/// It is an automated estimate from the scan images, not a guaranteed
/// assessment of the tire's condition.
class ShoulderWear {
  /// Creates a new instance of [ShoulderWear].
  ShoulderWear({required this.isWorn});

  /// Creates a [ShoulderWear] from a JSON map.
  ShoulderWear.fromJson(Map<String, dynamic> json)
      : isWorn = json['worn'] as bool;

  /// Whether the tire shoulder is probably worn.
  final bool isWorn;

  /// Converts this estimate to a JSON map.
  Map<String, dynamic> toJson() => <String, dynamic>{'worn': isWorn};
}
