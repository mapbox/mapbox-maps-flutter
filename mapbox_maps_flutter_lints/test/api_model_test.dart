import 'dart:convert';
import 'dart:io';

import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:analyzer_testing/package_config_file_builder.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:mapbox_maps_flutter_lints/src/unsupported_platform_rule.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import '../tool/src/api_model.dart';
import 'support/stub_packages.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(ApiModelTest);
  });

  // The mock SDK of the reflective tests does not declare UnimplementedError.
  test(
    'whole body throws UnimplementedError, body kind is unimplemented',
    () async {
      final root = Directory.systemTemp.createTempSync('api_model_test');
      addTearDown(() => root.deleteSync(recursive: true));
      void write(String path, String content) => File(p.join(root.path, path))
        ..createSync(recursive: true)
        ..writeAsStringSync(content);

      write(
        '.dart_tool/package_config.json',
        jsonEncode({
          'configVersion': 2,
          'packages': [
            for (final name in [
              'mapbox_maps_flutter',
              'mapbox_maps_flutter_web',
            ])
              {
                'name': name,
                'rootUri': '../$name',
                'packageUri': 'lib/',
                'languageVersion': '3.12',
              },
          ],
        }),
      );
      write('mapbox_maps_flutter/lib/mapbox_maps_flutter.dart', '''
abstract interface class MapInterface {
  Future<void> later();
}

class MapFacade {
  MapFacade(this._impl);

  final MapInterface _impl;

  Future<void> later() => _impl.later();
}
''');
      write('mapbox_maps_flutter_web/lib/src/map_web.dart', '''
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

UnimplementedError _ni(String method) => UnimplementedError(method);

class MapWeb implements MapInterface {
  @override
  Future<void> later() => throw _ni('later');
}
''');

      final model = await ApiModel.load(p.canonicalize(root.path));

      final later = model.entry('MapFacade.later');
      expect(later.webMember!.bodyKind, WebBodyKind.unimplemented);
      expect(later.delegations, ['MapInterface.later']);
    },
  );

  test(
    'list prints an annotated SDK API with its planned platform',
    () async {
      final result = await Process.run(Platform.resolvedExecutable, [
        'run',
        'tool/platform_support.dart',
        'list',
      ]);

      expect(result.exitCode, 0, reason: '${result.stderr}');
      expect(
        LineSplitter.split(result.stdout as String),
        contains(
          'MapboxMap.reduceMemoryUse | supported: Android, iOS | planned: web',
        ),
      );
    },
    // The SDK packages resolve only after `flutter pub get` in the workspace.
    skip: File(p.join('..', '.dart_tool', 'package_config.json')).existsSync()
        ? false
        : 'The pub workspace of the SDK packages is not resolved.',
    timeout: const Timeout(Duration(minutes: 3)),
  );
}

@reflectiveTest
class ApiModelTest extends AnalysisRuleTest with StubPackages {
  static const _packagesDir = '/checkout/packages';

  static const _interface = '''
abstract interface class MapInterface {
  Future<void> ready();
  Future<void> later();
  Future<void> never();
  Future<void> sometimes(bool flag);
  Future<void> rejected();
  Future<int> get count;
}
''';

  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.web);
    addStubPackages();
    super.setUp();
  }

  /// Writes a stub SDK checkout and returns its model.
  ///
  /// [facade] is the source of the facade library. [web] is the source of the
  /// web implementation library.
  Future<ApiModel> _load({required String facade, String web = ''}) {
    newFile(
      '$_packagesDir/mapbox_maps_flutter/lib/mapbox_maps_flutter.dart',
      "export 'src/facade.dart';\n",
    );
    newFile(
      '$_packagesDir/mapbox_maps_flutter/lib/src/facade.dart',
      "${StubPackages.imports}import 'interface.dart';\n$facade",
    );
    newFile(
      '$_packagesDir/mapbox_maps_flutter/lib/src/interface.dart',
      _interface,
    );
    newFile(
      '$_packagesDir/mapbox_maps_flutter_web/lib/src/map_web.dart',
      "import 'package:mapbox_maps_flutter/src/interface.dart';\n$web",
    );
    final config = PackageConfigFileBuilder();
    for (final name in ['mapbox_maps_flutter', 'mapbox_maps_flutter_web']) {
      config.add(name: name, rootFolder: getFolder('$_packagesDir/$name'));
    }
    for (final name in [
      'flutter',
      'mapbox_maps_flutter_platform_interface',
      if (getFolder('/package/meta').exists) 'meta',
    ]) {
      config.add(name: name, rootFolder: getFolder('/package/$name'));
    }
    newPackageConfigJsonFileFromBuilder(_packagesDir, config);
    return ApiModel.load(
      convertPath(_packagesDir),
      resourceProvider: resourceProvider,
      sdkPath: sdkRoot.path,
    );
  }

  Future<void> test_classAndMemberAnnotation_memberHasIntersection() async {
    final model = await _load(
      facade: '''
/// A recorder.
///
/// Supported platforms: Android, iOS.
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
class Recorder {
  /// Starts the recorder.
  @SupportedOn(
    {MapboxPlatform.ios, MapboxPlatform.web},
    planned: {MapboxPlatform.android},
    reason: 'Android does not support this method yet.',
  )
  void start() {}

  void stop() {}
}
''',
    );

    final start = model.entry('Recorder.start');
    expect(start.kind, ApiKind.method);
    expect(start.supported, {SdkPlatform.ios});
    expect(start.planned, {SdkPlatform.android});
    expect(start.reason, 'Android does not support this method yet.');
    expect(start.doc, 'Starts the recorder.');
    expect(start.isAnnotated, isTrue);
    expect(start.ownSupported, {SdkPlatform.ios, SdkPlatform.web});
    expect(start.ownPlanned, {SdkPlatform.android});

    final stop = model.entry('Recorder.stop');
    expect(stop.supported, {SdkPlatform.android, SdkPlatform.ios});
    expect(stop.isAnnotated, isFalse);
    expect(stop.ownSupported, isNull);

    final recorder = model.entry('Recorder');
    expect(recorder.kind, ApiKind.type);
    expect(recorder.doc, 'A recorder.\n\nSupported platforms: Android, iOS.');
  }

  Future<void> test_unannotatedApi_supportsAllPlatforms() async {
    final model = await _load(
      facade: '''
void configure() {}

class _Hidden {}

class Options {
  Options();
  int size = 0;
  int get area => size * size;
  set area(int value) {}
  void _reset() {}
}
''',
    );

    expect(model.entry('configure').supported, SdkPlatform.values.toSet());
    expect(model.entry('configure').kind, ApiKind.function);
    expect(model.entry('Options.new').kind, ApiKind.constructor);
    expect(model.entry('Options.size').kind, ApiKind.field);
    expect(model.entry('Options.area').kind, ApiKind.getter);
    expect(model.entry('Options.area=').kind, ApiKind.setter);
    expect(
      model.entries.map((entry) => entry.qualifiedName),
      isNot(anyOf(contains('_Hidden'), contains('Options._reset'))),
    );
  }

  Future<void> test_facadeDelegation_entryNamesWebMember() async {
    final model = await _load(
      facade: '''
class MapFacade {
  MapFacade(this._impl);

  final MapInterface _impl;

  Future<void> start() => _impl.ready();

  Future<int> get count => _impl.count;

  Future<void> local() async {}
}

class MapManager {
  MapManager(this._impl);

  final MapInterface _impl;

  MapInterface get impl => _impl;

  Future<void> start() => impl.ready();
}
''',
      web: '''
class MapWeb implements MapInterface {
  @override
  Future<void> ready() async {}
  @override
  Future<int> get count async => 1;
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
''',
    );

    final start = model.entry('MapFacade.start').webMember!;
    expect(start.name, 'ready');
    expect(start.className, 'MapWeb');
    expect(start.bodyKind, WebBodyKind.other);
    expect(model.entry('MapFacade.count').webMember!.name, 'count');
    expect(model.entry('MapFacade.local').webMember, isNull);
    expect(model.entry('MapManager.start').webMember!.name, 'ready');
  }

  Future<void>
  test_wholeBodyThrowsUnsupportedError_bodyKindIsUnsupported() async {
    final model = await _load(
      facade: '''
class MapFacade {
  MapFacade(this._impl);

  final MapInterface _impl;

  Future<void> later() => _impl.later();
  Future<void> never() => _impl.never();
  Future<void> rejected() => _impl.rejected();
}
''',
      web: '''
UnsupportedError _unsupported(String method) => UnsupportedError(method);

class MapWeb implements MapInterface {
  @override
  Future<void> later() => throw _unsupported('later');
  @override
  Future<void> never() {
    throw UnsupportedError('never is not supported on web.');
  }
  @override
  Future<void> rejected() => _rejected('rejected');

  static Future<Never> _rejected(String method) =>
      Future.error(UnsupportedError(method));

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
''',
    );

    for (final name in ['later', 'never', 'rejected']) {
      expect(
        model.entry('MapFacade.$name').webMember!.bodyKind,
        WebBodyKind.unsupported,
        reason: name,
      );
    }
  }

  Future<void> test_webClassesWithDifferentBodies_bodyKindIsMixed() async {
    final model = await _load(
      facade: '''
class MapFacade {
  MapFacade(this._impl);

  final MapInterface _impl;

  Future<void> never() => _impl.never();
}
''',
      web: '''
class MapWeb implements MapInterface {
  @override
  Future<void> never() => throw UnsupportedError('never');

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class OtherMapWeb implements MapInterface {
  @override
  Future<void> never() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
''',
    );

    expect(
      model.entry('MapFacade.never').webMember!.bodyKind,
      WebBodyKind.mixed,
    );
  }

  Future<void> test_internalAnnotation_entryIsInternal() async {
    newPackage('meta').addFile('lib/meta.dart', '''
library meta;

const internal = _Internal();
const protected = _Protected();

class _Internal {
  const _Internal();
}

class _Protected {
  const _Protected();
}
''');
    final model = await _load(
      facade: '''
import 'package:meta/meta.dart';

class Options {
  @internal
  void reset() {}

  @protected
  void store() {}

  void apply() {}
}
''',
    );

    expect(model.entry('Options.reset').isInternal, isTrue);
    expect(model.entry('Options.store').isInternal, isTrue);
    expect(model.entry('Options.apply').isInternal, isFalse);
  }

  Future<void> test_constantFieldAndVariable_entryIsConst() async {
    final model = await _load(
      facade: '''
const version = '1';
var counter = 0;

enum Mode { fast }

class Options {
  static const limit = 1;
  final int size = 0;
}
''',
    );

    expect(model.entry('version').isConst, isTrue);
    expect(model.entry('Options.limit').isConst, isTrue);
    expect(model.entry('counter').isConst, isFalse);
    expect(model.entry('Options.size').isConst, isFalse);
    expect(model.entry('Mode.fast').isConst, isFalse);
  }

  Future<void> test_sealedClass_onlyFactoryConstructorIsAnEntry() async {
    final model = await _load(
      facade: '''
sealed class State {
  const State();
  factory State.idle() = Idle;
}

class Idle extends State {
  const Idle();
}
''',
    );

    final names = [for (final entry in model.entries) entry.qualifiedName];
    expect(names, contains('State.idle'));
    expect(names, contains('Idle.new'));
    expect(names, isNot(contains('State.new')));
  }

  Future<void> test_conditionalThrow_bodyKindIsOther() async {
    final model = await _load(
      facade: '''
class MapFacade {
  MapFacade(this._impl);

  final MapInterface _impl;

  Future<void> sometimes(bool flag) => _impl.sometimes(flag);
}
''',
      web: '''
class MapWeb implements MapInterface {
  @override
  Future<void> sometimes(bool flag) async {
    if (flag) {
      throw UnsupportedError('This value is not supported on web.');
    }
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
''',
    );

    expect(
      model.entry('MapFacade.sometimes').webMember!.bodyKind,
      WebBodyKind.other,
    );
  }
}
