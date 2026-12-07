import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';

/// Adds stub `flutter` and `mapbox_maps_flutter_platform_interface` packages
/// to an [AnalysisRuleTest].
///
/// The stubs declare only the names that the plugin reads, at the library URIs
/// that the plugin matches.
mixin StubPackages on AnalysisRuleTest {
  /// Imports the stub packages. Put it at the start of the test source.
  static const imports = '''
import 'package:flutter/foundation.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';
''';

  /// Adds the stub packages. Call it in `setUp` before `super.setUp()`, which
  /// writes the package config.
  void addStubPackages() {
    newPackage('flutter').addFile('lib/foundation.dart', r'''
const bool kIsWeb = false;
const bool kIsWasm = false;

enum TargetPlatform { android, fuchsia, iOS, linux, macOS, windows }

TargetPlatform get defaultTargetPlatform => TargetPlatform.android;
''');
    newPackage('mapbox_maps_flutter_platform_interface')
      ..addFile(
        'lib/mapbox_maps_flutter_platform_interface.dart',
        "export 'src/public/platform_support.dart';\n",
      )
      ..addFile('lib/src/public/platform_support.dart', r'''
enum MapboxPlatform { android, ios, web }

final class SupportedOn {
  const SupportedOn(this.platforms, {this.planned = const {}, this.reason});

  final Set<MapboxPlatform> platforms;
  final Set<MapboxPlatform> planned;
  final String? reason;
}
''');
  }
}
