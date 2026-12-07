// The mobile app uses this package through shared_mobile, so the targets are
// Android and iOS.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.
// ignore_for_file: experimental_member_use

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

Future<void> samples(MapboxMap map, PointAnnotationManager manager) async {
  // An API for Android and iOS.
  await manager.deleteAll(); // no report
  // An API for web.
  map.gestures.keyboard; // Android, iOS
  // An API for Android and web.
  await map.pitchBy(10, null); // iOS, planned
}
