import 'dart:convert';

import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:test/test.dart';

import '../tool/src/api_model.dart';
import '../tool/src/matrix.dart';

const _mobile = {SdkPlatform.android, SdkPlatform.ios};

ApiEntry _entry(
  String name, {
  ApiKind? kind,
  Set<SdkPlatform>? supported,
  Set<SdkPlatform> planned = const {},
  String? reason,
  bool isInternal = false,
  bool delegates = false,
  TypeKind? typeKind,
  bool isStatic = false,
  bool isConst = false,
  bool isDeprecated = false,
  bool isExperimental = false,
}) => ApiEntry(
  qualifiedName: name,
  kind: kind ?? (name.contains('.') ? ApiKind.method : ApiKind.type),
  libraryUri: Uri.parse('package:mapbox_maps_flutter/src/facade.dart'),
  supported: supported ?? SdkPlatform.all,
  planned: planned,
  reason: reason,
  ownSupported: supported,
  ownPlanned: supported == null ? null : planned,
  doc: null,
  delegations: [if (delegates) 'MapInterface.call'],
  webMember: null,
  isInternal: isInternal,
  typeKind: typeKind,
  isStatic: isStatic,
  isConst: isConst,
  isDeprecated: isDeprecated,
  isExperimental: isExperimental,
);

/// A map with a fully supported member, an unsupported member and a planned
/// member, a recorder type that web does not support, and a camera type that
/// all platforms support.
ApiModel _model() => ApiModel([
  _entry('Camera'),
  _entry('Camera.zoom'),
  _entry('Map'),
  _entry('Map.move'),
  _entry(
    'Map.tilt',
    supported: _mobile,
    reason: 'Web has no tilt | pitch setting.',
  ),
  _entry('Map.trim', supported: _mobile, planned: {SdkPlatform.web}),
  _entry('Recorder', supported: _mobile, reason: 'Web has no recorder.'),
  _entry('Recorder.start', supported: _mobile),
  _entry('Recorder.pause', supported: {SdkPlatform.android}),
  _entry('configure', kind: ApiKind.function),
]);

Map<String, Object?> _json(ApiModel model) =>
    jsonDecode(renderMatrix(model)) as Map<String, Object?>;

List<Map<String, Object?>> _types(ApiModel model) =>
    (_json(model)['types']! as List).cast();

List<Map<String, Object?>> _members(ApiModel model, String type) =>
    (_types(model).singleWhere((t) => t['name'] == type)['members']! as List)
        .cast();

void main() {
  group('JSON', () {
    test('a planned platform has the planned state', () {
      final trim = _members(
        _model(),
        'Map',
      ).singleWhere((member) => member['name'] == 'trim');

      expect(trim, {
        'name': 'trim',
        'kind': 'method',
        'android': 'supported',
        'ios': 'supported',
        'web': 'planned',
        'annotated': true,
        'apiPath': 'mapbox_maps_flutter/Map/trim.html',
      });
    });

    test('an unsupported platform has the unsupported state and a reason', () {
      final tilt = _members(
        _model(),
        'Map',
      ).singleWhere((member) => member['name'] == 'tilt');

      expect(tilt['web'], 'unsupported');
      expect(tilt['reason'], 'Web has no tilt | pitch setting.');
    });

    test('a type has its states, its reason and its members', () {
      final recorder = _types(
        _model(),
      ).singleWhere((type) => type['name'] == 'Recorder');

      expect(recorder, {
        'name': 'Recorder',
        'kind': 'class',
        'android': 'supported',
        'ios': 'supported',
        'web': 'unsupported',
        'reason': 'Web has no recorder.',
        'annotated': true,
        'apiPath': 'mapbox_maps_flutter/Recorder-class.html',
        'members': [
          {
            'name': 'pause',
            'kind': 'method',
            'android': 'supported',
            'ios': 'unsupported',
            'web': 'unsupported',
            'annotated': true,
            'apiPath': 'mapbox_maps_flutter/Recorder/pause.html',
          },
          {
            'name': 'start',
            'kind': 'method',
            'android': 'supported',
            'ios': 'supported',
            'web': 'unsupported',
            'annotated': true,
            'apiPath': 'mapbox_maps_flutter/Recorder/start.html',
          },
        ],
      });
    });

    test('the types are complete and sorted by name', () {
      final json = _json(_model());

      expect(json['platforms'], ['android', 'ios', 'web']);
      expect(_types(_model()).map((type) => type['name']), [
        'Camera',
        'Map',
        'Recorder',
      ]);
      expect(_members(_model(), 'Map').map((member) => member['name']), [
        'move',
        'tilt',
        'trim',
      ]);
    });

    test('a type has the kind of its declaration', () {
      final model = ApiModel([
        _entry('Anchor', typeKind: TypeKind.enumType),
        _entry('Anchor.map', kind: ApiKind.enumValue),
        _entry('Callback', typeKind: TypeKind.typeAlias),
        _entry('Map', typeKind: TypeKind.classType),
      ]);

      expect(
        {for (final type in _types(model)) type['name']: type['kind']},
        {'Anchor': 'enum', 'Callback': 'typedef', 'Map': 'class'},
      );
      expect(_members(model, 'Anchor').single['kind'], 'enumValue');
    });

    test('a flag is in the object only when it is true', () {
      final model = ApiModel([
        _entry('Map'),
        _entry('Map.move'),
        _entry(
          'Map.styles',
          kind: ApiKind.field,
          isStatic: true,
          isDeprecated: true,
          isExperimental: true,
        ),
      ]);
      final members = _members(model, 'Map');

      expect(members.first.keys, isNot(contains('static')));
      expect(members.first.keys, isNot(contains('annotated')));
      expect(members.last, {
        'name': 'styles',
        'kind': 'field',
        'android': 'supported',
        'ios': 'supported',
        'web': 'supported',
        'static': true,
        'experimental': true,
        'deprecated': true,
        'apiPath': 'mapbox_maps_flutter/Map/styles.html',
      });
    });

    test('a setter has the name of its property', () {
      final model = ApiModel([
        _entry('Map'),
        _entry('Map.listener', kind: ApiKind.getter),
        _entry('Map.listener=', kind: ApiKind.setter),
        _entry('debug=', kind: ApiKind.setter),
      ]);

      expect(_members(model, 'Map').map((m) => (m['name'], m['kind'])), [
        ('listener', 'getter'),
        ('listener', 'setter'),
      ]);
      expect((_json(model)['topLevel']! as List).single['name'], 'debug');
    });

    test('the file has the schema version', () {
      expect(_json(_model())['schemaVersion'], 1);
    });

    test('an API that is not in a type is in the top-level list', () {
      expect(_json(_model())['topLevel'], [
        {
          'name': 'configure',
          'kind': 'function',
          'android': 'supported',
          'ios': 'supported',
          'web': 'supported',
          'apiPath': 'mapbox_maps_flutter/configure.html',
        },
      ]);
    });

    test('an API has the path of its page in the API reference', () {
      final model = ApiModel([
        _entry('Camera'),
        _entry('Camera.new', kind: ApiKind.constructor),
        _entry('Camera.fromJson', kind: ApiKind.constructor),
        _entry('Camera.zoom=', kind: ApiKind.setter),
        _entry('Camera.max', kind: ApiKind.field, isConst: true),
        _entry('Mode', typeKind: TypeKind.enumType),
        _entry('Mode.fast', kind: ApiKind.enumValue),
        _entry('Gestures', typeKind: TypeKind.mixin),
        _entry('Id', typeKind: TypeKind.extensionType),
        _entry('Callback', typeKind: TypeKind.typeAlias),
        _entry('version', kind: ApiKind.variable, isConst: true),
      ]);
      String path(Map<String, Object?> object) => object['apiPath']! as String;

      expect(
        {for (final type in _types(model)) type['name']: path(type)},
        {
          'Callback': 'mapbox_maps_flutter/Callback.html',
          'Camera': 'mapbox_maps_flutter/Camera-class.html',
          'Gestures': 'mapbox_maps_flutter/Gestures-mixin.html',
          'Id': 'mapbox_maps_flutter/Id-extension-type.html',
          'Mode': 'mapbox_maps_flutter/Mode.html',
        },
      );
      expect(
        {
          for (final member in _members(model, 'Camera'))
            member['name']: path(member),
        },
        {
          'fromJson': 'mapbox_maps_flutter/Camera/Camera.fromJson.html',
          'max': 'mapbox_maps_flutter/Camera/max-constant.html',
          'new': 'mapbox_maps_flutter/Camera/Camera.html',
          'zoom': 'mapbox_maps_flutter/Camera/zoom.html',
        },
      );
      expect(
        path(_members(model, 'Mode').single),
        'mapbox_maps_flutter/Mode.html#fast',
      );
      final version = (_json(model)['topLevel']! as List).single as Map;
      expect(version['apiPath'], 'mapbox_maps_flutter/version-constant.html');
      expect(version['const'], isTrue);
    });

    test('an API has the behavior of each platform that does not throw', () {
      final members =
          (jsonDecode(
                    renderMatrix(
                      _model(),
                      exemptions: {
                        'Recorder.pause': 'The web call has no effect.',
                      },
                      notCallable: {
                        'Recorder.pause': 'The iOS call has no effect.',
                        'Map.move':
                            'Not used, because all platforms support the API.',
                      },
                    ),
                  )['types']
                  as List)
              .cast<Map<String, Object?>>();
      Map<String, Object?> member(String type, String name) =>
          ((members.singleWhere((t) => t['name'] == type)['members']! as List)
                  .cast<Map<String, Object?>>())
              .singleWhere((m) => m['name'] == name);

      expect(member('Recorder', 'pause')['behavior'], {
        'ios': 'The iOS call has no effect.',
        'web': 'The web call has no effect.',
      });
      expect(member('Recorder', 'start'), isNot(contains('behavior')));
      expect(member('Map', 'move'), isNot(contains('behavior')));
    });

    test('the text has a 2-space indent and one final newline', () {
      final text = renderMatrix(_model());

      expect(
        text,
        startsWith('{\n  "comment": "Generated file. Do not edit.",\n'),
      );
      expect(text, endsWith('}\n'));
      expect(text, isNot(endsWith('\n\n')));
    });
  });

  test('the matrix has only the APIs that an app can call', () {
    final model = ApiModel([
      _entry('Map'),
      _entry('Map.move'),
      _entry('Map.debug', isInternal: true),
      _entry('Options'),
      _entry('Options.encode'),
      _entry('Options.decode'),
      _entry('Options.=='),
      _entry('Options.hashCode', kind: ApiKind.getter),
      _entry('Options.toString'),
    ]);

    expect(_types(model).map((type) => type['name']), ['Map', 'Options']);
    expect(_members(model, 'Map').map((member) => member['name']), ['move']);
    expect(_members(model, 'Options'), isEmpty);
  });

  test('the support map has the platforms of each API that the Patrol test '
      'calls', () {
    final model = ApiModel([
      _entry('Map'),
      _entry('Map.move', delegates: true),
      _entry('Map.tilt', supported: {SdkPlatform.android}, delegates: true),
      _entry(
        'Map.trim',
        supported: {SdkPlatform.ios, SdkPlatform.web},
        delegates: true,
      ),
      _entry('Map.zoom', supported: const {}, delegates: true),
      _entry('Layer.color', supported: {SdkPlatform.web}),
    ]);

    expect(renderPatrolSupportMap(model), '''
// This file is generated. Do not edit.
// To update it, run `make update-platform-matrix`.

/// The platforms that support each API that the platform support test calls.
const platformSupport = <String, Set<String>>{
  'Map.tilt': {'android'},
  'Map.trim': {'ios', 'web'},
  'Map.zoom': {},
};
''');
  });

  test('the support map has no API that the Patrol test cannot call', () {
    final model = ApiModel([
      _entry('Map.tilt', supported: {SdkPlatform.android}, delegates: true),
      _entry('Map.zoom', supported: {SdkPlatform.ios}, delegates: true),
    ]);

    final source = renderPatrolSupportMap(
      model,
      notCallable: const {'Map.zoom': 'The call has no effect.'},
    );

    expect(source, contains("'Map.tilt': {'android'},"));
    expect(source, isNot(contains('Map.zoom')));
  });

  test('the same model renders to the same bytes', () {
    expect(renderMatrix(_model()), renderMatrix(_model()));
  });

  test('a stale file is reported with the command that updates it', () {
    final files = renderGeneratedFiles(_model());
    final committed = {...files, matrixPath: '{}\n'};

    expect(staleGeneratedFiles(files, committed), [matrixPath]);
    expect(staleGeneratedFiles(files, {...files}), isEmpty);
    expect(
      staleGeneratedFiles(files, const {}),
      [matrixPath, patrolSupportMapPath]..sort(),
    );
  });
}
