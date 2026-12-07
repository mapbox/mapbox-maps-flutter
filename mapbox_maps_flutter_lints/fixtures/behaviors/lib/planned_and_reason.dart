// Messages for a planned platform and for a reason.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.
// ignore_for_file: experimental_member_use

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'api.dart';

/// A planned platform gets a "not yet supported" message.
Future<void> planned(MapboxMap map) async {
  await map.pitchBy(10, null); // iOS, planned
  await map.reduceMemoryUse(); // web, planned
  plannedOnWeb(); // web, planned
}

/// The reason text follows the message.
MapRecorder recorder(MapboxMap map) {
  withReason(); // web
  return map.recorder; // web
}

/// The class and the member annotations merge.
void merged() {
  Merged.member(); // iOS, web
}
