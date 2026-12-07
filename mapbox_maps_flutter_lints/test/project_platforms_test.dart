import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:analyzer_testing/resource_provider_mixin.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:mapbox_maps_flutter_lints/src/project_platforms.dart';
import 'package:mapbox_maps_flutter_lints/src/unsupported_platform_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/stub_packages.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ProjectPlatformsTest);
    defineReflectiveTests(RuleUsesResolverTest);
  });
}

const _android = SdkPlatform.android;
const _ios = SdkPlatform.ios;
const _web = SdkPlatform.web;

@reflectiveTest
class ProjectPlatformsTest with ResourceProviderMixin {
  late ProjectPlatforms resolver;

  void setUp() {
    resolver = ProjectPlatforms();
  }

  File _libFile(String packagePath) =>
      newFile('$packagePath/lib/main.dart', '');

  void test_topLevelPlatforms_winOverFolders() {
    newPubspecYamlFile('/app', '''
name: app
platforms:
  android:
  ios:
''');
    newFolder('/app/web');
    expect(resolver.forFile(_libFile('/app')), {_android, _ios});
  }

  void test_flutterPluginPlatforms_used() {
    newPubspecYamlFile('/plugin', '''
name: plugin
flutter:
  plugin:
    platforms:
      web:
        pluginClass: PluginWeb
''');
    expect(resolver.forFile(_libFile('/plugin')), {_web});
  }

  void test_flutterPluginPlatforms_winOverFolders() {
    newPubspecYamlFile('/plugin', '''
name: plugin
flutter:
  plugin:
    platforms:
      android:
        package: com.example
''');
    newFolder('/plugin/web');
    expect(resolver.forFile(_libFile('/plugin')), {_android});
  }

  void test_platformFolders_used() {
    newPubspecYamlFile('/app', 'name: app\n');
    newFolder('/app/ios');
    newFolder('/app/web');
    expect(resolver.forFile(_libFile('/app')), {_ios, _web});
  }

  void test_workspaceConsumers_transitive() {
    newPubspecYamlFile('/ws', '''
name: ws
workspace:
  - apps/*
  - packages/feature
  - packages/core
''');
    newPubspecYamlFile('/ws/apps/mobile', '''
name: mobile
resolution: workspace
dependencies:
  feature:
''');
    newFolder('/ws/apps/mobile/android');
    newFolder('/ws/apps/mobile/ios');
    newPubspecYamlFile('/ws/packages/feature', '''
name: feature
resolution: workspace
dependencies:
  core:
''');
    newPubspecYamlFile('/ws/packages/core', '''
name: core
resolution: workspace
''');
    newPubspecYamlFile('/ws/apps/unrelated', '''
name: unrelated
resolution: workspace
''');
    newFolder('/ws/apps/unrelated/web');
    expect(resolver.forFile(_libFile('/ws/packages/core')), {_android, _ios});
  }

  /// Sets up a package in a workspace with every platform source:
  ///
  /// 1. top-level `platforms` with `web`,
  /// 2. `flutter: plugin: platforms` with `ios`,
  /// 3. an `android` folder,
  /// 4. a workspace consumer with an `ios` and a `web` folder.
  ///
  /// Returns the pubspec of the package and a file in it.
  (File, File) _allSources() {
    newPubspecYamlFile('/ws', 'name: ws\nworkspace:\n  - app\n  - core\n');
    newPubspecYamlFile(
      '/ws/app',
      'name: app\nresolution: workspace\ndependencies:\n  core:\n',
    );
    newFolder('/ws/app/ios');
    newFolder('/ws/app/web');
    final pubspec = newPubspecYamlFile(
      '/ws/core',
      _corePubspec(topLevel: true, plugin: true),
    );
    newFolder('/ws/core/android');
    return (pubspec, _libFile('/ws/core'));
  }

  String _corePubspec({required bool topLevel, required bool plugin}) => [
    'name: core',
    'resolution: workspace',
    if (topLevel) 'platforms:\n  web:',
    if (plugin)
      'flutter:\n  plugin:\n    platforms:\n      ios:\n        pluginClass: P',
    '',
  ].join('\n');

  void test_precedence_topLevelWinsOverAllSources() {
    final (_, file) = _allSources();
    expect(resolver.forFile(file), {_web});
  }

  void test_precedence_pluginPlatformsWinOverFoldersAndWorkspace() {
    final (pubspec, file) = _allSources();
    modifyFile2(pubspec, _corePubspec(topLevel: false, plugin: true));
    expect(resolver.forFile(file), {_ios});
  }

  void test_precedence_foldersWinOverWorkspace() {
    final (pubspec, file) = _allSources();
    modifyFile2(pubspec, _corePubspec(topLevel: false, plugin: false));
    expect(resolver.forFile(file), {_android});
  }

  void test_precedence_workspaceWhenNoOwnSource() {
    final (pubspec, file) = _allSources();
    modifyFile2(pubspec, _corePubspec(topLevel: false, plugin: false));
    deleteFolder('/ws/core/android');
    expect(resolver.forFile(file), {_ios, _web});
  }

  void test_precedence_allPlatformsWhenNoSource() {
    final (pubspec, file) = _allSources();
    modifyFile2(pubspec, _corePubspec(topLevel: false, plugin: false));
    deleteFolder('/ws/core/android');
    deleteFolder('/ws/app/ios');
    deleteFolder('/ws/app/web');
    expect(resolver.forFile(file), {_android, _ios, _web});
  }

  void test_eachPlatformFolder_alone() {
    for (final platform in SdkPlatform.values) {
      final root = '/${platform.name}_app';
      newPubspecYamlFile(root, 'name: app\n');
      newFolder('$root/${platform.name}');
      expect(resolver.forFile(_libFile(root)), {platform});
    }
  }

  void test_otherPlatformFolders_ignored() {
    newPubspecYamlFile('/app', 'name: app\n');
    newFolder('/app/linux');
    newFolder('/app/macos');
    newFolder('/app/windows');
    expect(resolver.forFile(_libFile('/app')), {_android, _ios, _web});
  }

  void test_topLevelPlatforms_otherPlatformsOnly_noSdkPlatform() {
    newPubspecYamlFile('/app', 'name: app\nplatforms:\n  linux:\n');
    newFolder('/app/web');
    expect(resolver.forFile(_libFile('/app')), isEmpty);
  }

  void test_topLevelPlatforms_emptyValue_ignored() {
    newPubspecYamlFile('/app', 'name: app\nplatforms:\n');
    newFolder('/app/ios');
    expect(resolver.forFile(_libFile('/app')), {_ios});
  }

  void test_nestedFile_usesNearestPubspec() {
    newPubspecYamlFile('/app', 'name: app\nplatforms:\n  web:\n');
    newPubspecYamlFile('/app/tool/inner', 'name: inner\nplatforms:\n  ios:\n');
    expect(resolver.forFile(newFile('/app/lib/src/a/b.dart', '')), {_web});
    expect(resolver.forFile(newFile('/app/tool/inner/bin/c.dart', '')), {_ios});
  }

  void test_workspaceMember_notDependingOnPackage_ignored() {
    newPubspecYamlFile('/ws', 'name: ws\nworkspace:\n  - a\n  - b\n');
    newPubspecYamlFile('/ws/a', 'name: a\nresolution: workspace\n');
    newFolder('/ws/a/web');
    newPubspecYamlFile('/ws/b', 'name: b\nresolution: workspace\n');
    expect(resolver.forFile(_libFile('/ws/b')), {_android, _ios, _web});
  }

  void test_workspaceDevDependency_counts() {
    newPubspecYamlFile('/ws', 'name: ws\nworkspace:\n  - a\n  - b\n');
    newPubspecYamlFile(
      '/ws/a',
      'name: a\nresolution: workspace\ndev_dependencies:\n  b:\n',
    );
    newFolder('/ws/a/ios');
    newPubspecYamlFile('/ws/b', 'name: b\nresolution: workspace\n');
    expect(resolver.forFile(_libFile('/ws/b')), {_ios});
  }

  void test_workspaceDependencyCycle_terminates() {
    newPubspecYamlFile('/ws', 'name: ws\nworkspace:\n  - a\n  - b\n  - c\n');
    newPubspecYamlFile(
      '/ws/a',
      'name: a\nresolution: workspace\ndependencies:\n  b:\n',
    );
    newPubspecYamlFile(
      '/ws/b',
      'name: b\nresolution: workspace\ndependencies:\n  a:\n',
    );
    newPubspecYamlFile(
      '/ws/c',
      'name: c\nresolution: workspace\ndependencies:\n  a:\n',
    );
    newFolder('/ws/c/web');
    expect(resolver.forFile(_libFile('/ws/b')), {_web});
  }

  void test_folderRemoved_refreshesResult() {
    newPubspecYamlFile('/app', 'name: app\n');
    newFolder('/app/android');
    newFolder('/app/web');
    final file = _libFile('/app');
    expect(resolver.forFile(file), {_android, _web});
    deleteFolder('/app/web');
    expect(resolver.forFile(file), {_android});
  }

  void test_cache_keepsAtMostMaxEntries() {
    resolver = ProjectPlatforms(maxEntries: 2);
    for (final name in ['a', 'b', 'c']) {
      newPubspecYamlFile('/$name', 'name: $name\n');
      resolver.forFile(_libFile('/$name'));
    }
    expect(resolver.cachedPackageCount, 2);
  }

  void test_cache_evictedPackage_resolvesAgain() {
    resolver = ProjectPlatforms(maxEntries: 1);
    newPubspecYamlFile('/a', 'name: a\nplatforms:\n  web:\n');
    newPubspecYamlFile('/b', 'name: b\nplatforms:\n  ios:\n');
    final a = _libFile('/a');
    expect(resolver.forFile(a), {_web});
    expect(resolver.forFile(_libFile('/b')), {_ios});
    expect(resolver.forFile(a), {_web});
    expect(resolver.cachedPackageCount, 1);
  }

  void test_noSource_allPlatforms() {
    newPubspecYamlFile('/lib_only', 'name: lib_only\n');
    expect(resolver.forFile(_libFile('/lib_only')), {_android, _ios, _web});
  }

  void test_noPubspec_allPlatforms() {
    expect(resolver.forFile(newFile('/loose/main.dart', '')), {
      _android,
      _ios,
      _web,
    });
  }

  void test_invalidPubspec_allPlatforms() {
    newPubspecYamlFile('/broken', 'name: [unclosed\n');
    expect(resolver.forFile(_libFile('/broken')), {_android, _ios, _web});
  }

  void test_pubspecChange_refreshesResult() {
    final pubspec = newPubspecYamlFile('/app', '''
name: app
platforms:
  web:
''');
    final file = _libFile('/app');
    expect(resolver.forFile(file), {_web});
    modifyFile2(pubspec, '''
name: app
platforms:
  android:
''');
    expect(resolver.forFile(file), {_android});
  }

  void test_folderAdded_refreshesResult() {
    newPubspecYamlFile('/app', 'name: app\n');
    newFolder('/app/android');
    final file = _libFile('/app');
    expect(resolver.forFile(file), {_android});
    newFolder('/app/web');
    expect(resolver.forFile(file), {_android, _web});
  }

  void test_consumerPubspecChange_refreshesResult() {
    newPubspecYamlFile('/ws', '''
name: ws
workspace:
  - app
  - core
''');
    final app = newPubspecYamlFile('/ws/app', '''
name: app
resolution: workspace
platforms:
  ios:
dependencies:
  core:
''');
    newPubspecYamlFile('/ws/core', 'name: core\nresolution: workspace\n');
    final file = _libFile('/ws/core');
    expect(resolver.forFile(file), {_ios});
    modifyFile2(app, '''
name: app
resolution: workspace
platforms:
  web:
dependencies:
  core:
''');
    expect(resolver.forFile(file), {_web});
  }

  void test_separateResolvers_shareNoState() {
    final pubspec = newPubspecYamlFile('/app', '''
name: app
platforms:
  web:
''');
    final file = _libFile('/app');
    expect(resolver.forFile(file), {_web});
    modifyFile2(pubspec, '''
name: app
platforms:
  ios:
''');
    expect(ProjectPlatforms().forFile(file), {_ios});
  }
}

@reflectiveTest
class RuleUsesResolverTest extends AnalysisRuleTest with StubPackages {
  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.web);
    addStubPackages();
    super.setUp();
  }

  static const _code = '''
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
void mobileOnly() {}

void f() {
  mobileOnly();
}
''';

  Future<void> test_packageWithoutWeb_noReport() async {
    newPubspecYamlFile(testPackageRootPath, '''
name: test
platforms:
  android:
  ios:
''');
    await assertNoDiagnostics(_code);
  }

  Future<void> test_packageWithWeb_reports() async {
    newPubspecYamlFile(testPackageRootPath, '''
name: test
platforms:
  web:
''');
    await assertDiagnostics(_code, [lint(_code.indexOf('mobileOnly();'), 10)]);
  }
}
