import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';

import 'src/platform.dart';
import 'src/project_platforms.dart';
import 'src/unsupported_platform_rule.dart';

/// The entry point that the Dart analysis server loads.
final plugin = MapboxMapsFlutterLintsPlugin();

/// Registers one warning rule for each platform of the Mapbox Maps SDK.
class MapboxMapsFlutterLintsPlugin extends Plugin {
  @override
  String get name => 'mapbox_maps_flutter_lints';

  /// Creates each rule of the plugin.
  ///
  /// The rules share one [ProjectPlatforms] resolver. The baseline check tool
  /// reads the rule names from this list.
  static List<AbstractAnalysisRule> createRules() {
    final projectPlatforms = ProjectPlatforms();
    return [
      for (final platform in SdkPlatform.values)
        UnsupportedPlatformRule(platform, projectPlatforms: projectPlatforms),
    ];
  }

  @override
  void register(PluginRegistry registry) {
    createRules().forEach(registry.registerWarningRule);
  }
}
