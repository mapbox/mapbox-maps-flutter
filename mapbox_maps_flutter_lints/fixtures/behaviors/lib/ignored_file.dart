// An ignore_for_file comment stops the reports in the whole file.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.
// ignore_for_file: mapbox_maps_flutter_lints/unsupported_on_web

import 'api.dart';

void ignoredFile() {
  mobileFunction(); // no report
  webFunction(); // Android, iOS
}
