// Ignore comments.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.

import 'api.dart';

void ignores() {
  // ignore: mapbox_maps_flutter_lints/unsupported_on_web
  mobileFunction(); // no report
  // ignore: mapbox_maps_flutter_lints/unsupported_on_android
  webFunction(); // iOS
  // ignore: mapbox_maps_flutter_lints/unsupported_on_ios, mapbox_maps_flutter_lints/unsupported_on_web
  androidFunction(); // no report
  // ignore: mapbox_maps_flutter_lints/unsupported_on_android
  mobileFunction(); // web
}
