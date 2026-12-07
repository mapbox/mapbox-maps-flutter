// Code that names an annotated API but does not use it. No line reports.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.
// ignore_for_file: experimental_member_use, unused_local_variable
// ignore_for_file: unnecessary_statements, unused_element

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart'
    show MapWidgetDebugOptions, InteractionType; // no report

import 'api.dart' show MobileClass, ApiEnum, ApiConstants, Api; // no report

/// A type name is not a use.
MobileClass? typeAnnotations(MobileClass? value) => value; // no report

void typeTests(Object value) {
  value is MobileClass; // no report
  value as MobileClass; // no report
  <MobileClass>[]; // no report
  final List<MobileClass> list = []; // no report
  MobileClass; // no report
}

class Extends extends MobileClass {} // no report

class Implements implements MobileClass {
  @override
  void method() {}
}

/// A doc comment reference is not a use: [MobileClass], [Api.method] and
/// [ApiEnum.mobile]. // no report
void docReferences() {}

/// A comparison with a constant is not a use. The value came from somewhere
/// else, and a platform check cannot enclose a `case` pattern.
int enumComparisons(ApiEnum value) {
  if (value == ApiEnum.mobile) return 0; // no report
  if (ApiEnum.mobile != value) return 1; // no report
  if (value case ApiEnum.mobile) return 2; // no report
  if (value case ApiEnum.mobile || ApiEnum.all) return 3; // no report
  if (value case (ApiEnum.mobile)) return 4; // no report
  switch (value) {
    case ApiEnum.mobile: // no report
      return 5;
    case .all: // no report
      return 6;
  }
}

int enumSwitchExpressions(ApiEnum value) => switch (value) {
  ApiEnum.mobile => 0, // no report
  .all => 1, // no report
};

int relationalPatterns(ApiEnum value) => switch (value) {
  == ApiEnum.mobile => 0, // no report
  != ApiEnum.all => 1, // no report
  _ => 2,
};

int staticConstantComparisons(Object value) {
  if (value == ApiConstants.mobile) return 0; // no report
  switch (value) {
    case ApiConstants.mobile: // no report
      return 1;
  }
  return 2;
}

/// Comparisons with annotated SDK constants.
bool sdkComparisons(MapWidgetDebugOptions option, InteractionType type) {
  switch (option) {
    case MapWidgetDebugOptions.terrainWireframe: // no report
      return true;
    default:
      return type == InteractionType.longTap; // no report
  }
}

/// The value of a comparison with a non-constant API still reports.
bool comparedGetter(Api api) => api.getter == 0; // web
