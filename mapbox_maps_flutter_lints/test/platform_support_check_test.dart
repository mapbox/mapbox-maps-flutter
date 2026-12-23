import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:test/test.dart';

import '../tool/src/api_model.dart';
import '../tool/src/platform_support_check.dart';

const _android = SdkPlatform.android;
const _ios = SdkPlatform.ios;
const _web = SdkPlatform.web;

/// Returns a facade method entry.
///
/// [annotation] is the set of platforms of its own annotation. [web] is the
/// body kind of the web member that it calls. [delegates] says whether it
/// calls the platform implementation.
ApiEntry _entry(
  String name, {
  Set<SdkPlatform>? annotation,
  Set<SdkPlatform> planned = const {},
  Set<SdkPlatform>? classAnnotation,
  String? doc,
  WebBodyKind? web,
  bool delegates = true,
}) {
  final memberName = name.split('.').last;
  return ApiEntry(
    qualifiedName: name,
    kind: ApiKind.method,
    libraryUri: Uri.parse('package:mapbox_maps_flutter/src/facade.dart'),
    supported: SdkPlatform.all
        .intersection(annotation ?? SdkPlatform.all)
        .intersection(classAnnotation ?? SdkPlatform.all),
    planned: planned,
    reason: null,
    ownSupported: annotation,
    ownPlanned: annotation == null ? null : planned,
    doc: doc,
    delegations: [if (delegates) 'MapInterface.$memberName'],
    webMember: web == null
        ? null
        : WebMember(className: 'MapWeb', name: memberName, bodyKind: web),
  );
}

List<String> _check(
  List<ApiEntry> entries, {
  Map<String, String> exemptions = const {},
  Iterable<String>? patrolTable,
  Map<String, String> notCallable = const {},
}) => [
  for (final finding in checkPlatformSupport(
    ApiModel(entries),
    exemptions,
    patrolTableNames: patrolTable,
    notCallable: notCallable,
  ))
    '$finding',
];

/// An entry for a member that only Android supports, with a doc line and a
/// web member that agree with the annotation.
ApiEntry _androidOnly(String name) => _entry(
  name,
  annotation: {_android},
  doc: 'Supported platforms: Android.',
  web: .unsupported,
);

void main() {
  group('web contract', () {
    test('a web stub that throws UnsupportedError must not list web', () {
      final findings = _check([_entry('Map.tilt', web: .unsupported)]);

      expect(findings, [
        'Map.tilt: [web-contract] MapWeb.tilt throws UnsupportedError, '
            'but the annotation lists web as supported.',
      ]);
    });

    test('a web stub that throws UnsupportedError must not plan web', () {
      final findings = _check([
        _entry(
          'Map.tilt',
          annotation: {_android, _ios},
          planned: {_web},
          doc: 'Supported platforms: Android, iOS.\nWeb support is planned.',
          web: .unsupported,
        ),
      ]);

      expect(findings, [
        'Map.tilt: [web-contract] MapWeb.tilt throws UnsupportedError, '
            'but the annotation has web as planned.',
      ]);
    });

    test('a web stub that throws UnimplementedError must plan web', () {
      final findings = _check([
        _entry(
          'Map.tilt',
          annotation: {_android, _ios},
          doc: 'Supported platforms: Android, iOS.',
          web: .unimplemented,
        ),
      ]);

      expect(findings, [
        'Map.tilt: [web-contract] MapWeb.tilt throws UnimplementedError, '
            'but the annotation does not have web as planned.',
      ]);
    });

    test('a web stub that throws UnimplementedError must not list web', () {
      final findings = _check([_entry('Map.tilt', web: .unimplemented)]);

      expect(findings, [
        'Map.tilt: [web-contract] MapWeb.tilt throws UnimplementedError, '
            'but the annotation lists web as supported.',
      ]);
    });

    test('a web member that does not throw must list web', () {
      final findings = _check([
        _entry(
          'Map.tilt',
          annotation: {_android, _ios},
          doc: 'Supported platforms: Android, iOS.',
          web: .other,
        ),
      ]);

      expect(findings, [
        'Map.tilt: [web-contract] MapWeb.tilt is not a stub, '
            'but the annotation does not list web as supported.',
      ]);
    });

    test('an interface without a web class is an UnsupportedError stub', () {
      final findings = _check([
        _entry('Store.load'),
        _entry('Recorder.start', classAnnotation: {_android, _ios}),
      ]);

      expect(findings, [
        'Store.load: [web-contract] No web class implements '
            'MapInterface.load, but the annotation lists web as supported.',
      ]);
    });

    test('web classes that differ need a decision', () {
      final findings = _check([_entry('Map.tilt', web: .mixed)]);

      expect(findings, [
        'Map.tilt: [web-contract] The web classes that implement '
            'MapInterface.tilt differ. Add an exemption with the reason.',
      ]);
    });

    test('annotations that agree with the web members give no finding', () {
      final findings = _check([
        _entry('Map.move', web: .other),
        _entry(
          'Map.tilt',
          annotation: {_android, _ios},
          doc: 'Supported platforms: Android, iOS.',
          web: .unsupported,
        ),
        _entry(
          'Map.trim',
          annotation: {_android, _ios},
          planned: {_web},
          doc: 'Supported platforms: Android, iOS.\nWeb support is planned.',
          web: .unimplemented,
        ),
        _entry(
          'Layer.color',
          annotation: {_android, _ios},
          doc: 'Supported platforms: Android, iOS.',
          delegates: false,
        ),
      ]);

      expect(findings, isEmpty);
    });
  });

  group('doc line', () {
    test('a doc line that names a platform the annotation lacks', () {
      final findings = _check([
        _entry(
          'Layer.color',
          annotation: {_android, _ios},
          doc: 'The color.\n\nSupported platforms: Android, iOS, Web.',
          delegates: false,
        ),
      ]);

      expect(findings, [
        'Layer.color: [doc-line] The doc comment has '
            '"Supported platforms: Android, iOS, Web.", but the annotation '
            'needs "Supported platforms: Android, iOS.".',
      ]);
    });

    test('an annotated API without the doc line', () {
      final findings = _check([
        _entry(
          'Layer.color',
          annotation: {_android, _web},
          doc: 'The color.',
          delegates: false,
        ),
      ]);

      expect(findings, [
        'Layer.color: [doc-line] The doc comment has no supported platforms '
            'line, but the annotation needs '
            '"Supported platforms: Android, Web.".',
      ]);
    });

    test('the doc line uses the annotation of the API, not of its class', () {
      final findings = _check([
        _entry(
          'Layer.color',
          annotation: {_ios, _web},
          classAnnotation: {_android, _ios},
          doc: 'Supported platforms: iOS, Web.',
          delegates: false,
        ),
      ]);

      expect(findings, isEmpty);
    });

    test('a planned platform without its doc line', () {
      final findings = _check([
        _entry(
          'Layer.color',
          annotation: {_android},
          planned: {_ios},
          doc: 'Supported platforms: Android.',
          delegates: false,
        ),
      ]);

      expect(findings, [
        'Layer.color: [doc-line] The annotation has iOS as planned, but the '
            'doc comment does not have "iOS support is planned.".',
      ]);
    });

    test('a planned doc line without the planned platform', () {
      final findings = _check([
        _entry(
          'Layer.color',
          annotation: {_android, _ios},
          doc: 'Supported platforms: Android, iOS.\nWeb support is planned.',
          delegates: false,
        ),
      ]);

      expect(findings, [
        'Layer.color: [doc-line] The doc comment has '
            '"Web support is planned.", but the annotation does not have Web '
            'as planned.',
      ]);
    });

    test('an API without an annotation that has the doc lines', () {
      final findings = _check([
        _entry(
          'Layer.color',
          doc: 'Supported platforms: Android.\niOS support is planned.',
          delegates: false,
        ),
      ]);

      expect(findings, [
        'Layer.color: [doc-line] The doc comment has '
            '"Supported platforms: Android.", but the API has no annotation.',
        'Layer.color: [doc-line] The doc comment has '
            '"iOS support is planned.", but the API has no annotation.',
      ]);
    });
  });

  group('exemptions', () {
    test('an exemption removes the findings of its API', () {
      final findings = _check(
        [_entry('Map.tilt', web: .unsupported)],
        exemptions: {'Map.tilt': 'The web member only writes a log message.'},
      );

      expect(findings, isEmpty);
    });

    test('an exemption does not remove a doc line finding', () {
      final findings = _check(
        [
          _entry(
            'Map.tilt',
            annotation: {_android, _ios},
            doc: 'Supported platforms: Android.',
            web: .other,
          ),
        ],
        exemptions: {'Map.tilt': 'The web member only writes a log message.'},
      );

      expect(findings, hasLength(1));
      expect(findings.single, contains('[doc-line]'));
    });

    test('an exemption that matches no finding', () {
      final findings = _check(
        [_entry('Map.move', web: .other)],
        exemptions: {'Map.tilt': 'The web member only writes a log message.'},
      );

      expect(findings, [
        'Map.tilt: [unused-exemption] The exemption matches no finding. '
            'Remove it.',
      ]);
    });
  });

  group('patrol table', () {
    test('a callable member without iOS and without a table entry', () {
      final findings = _check([_androidOnly('Map.tilt')], patrolTable: []);

      expect(findings, [
        'Map.tilt: [patrol-table] iOS does not support the API, but the '
            'call table of platform_support_test.dart has no entry for it.',
      ]);
    });

    test('a table entry that names no public API', () {
      final findings = _check(
        [_androidOnly('Map.tilt')],
        patrolTable: ['Map.tilt', 'Map.gone'],
      );

      expect(findings, [
        'Map.gone: [patrol-table] The call table of '
            'platform_support_test.dart has an entry for this name, but no '
            'public API has the name.',
      ]);
    });

    test('a table entry for an API that the test does not have to call', () {
      final findings = _check(
        [_entry('Map.move', web: .other)],
        patrolTable: ['Map.move'],
      );

      expect(findings, [
        'Map.move: [patrol-table] The call table of '
            'platform_support_test.dart has an entry for the API, but the '
            'test does not have to call it. Remove the entry.',
      ]);
    });

    test('a member that a test cannot call needs no table entry', () {
      final findings = _check(
        [_androidOnly('Map.tilt')],
        patrolTable: [],
        notCallable: {'Map.tilt': 'The call stops the app.'},
      );

      expect(findings, isEmpty);
    });

    test('a not callable entry that matches no missing table entry', () {
      final findings = _check(
        [_androidOnly('Map.tilt'), _entry('Map.move', web: .other)],
        patrolTable: ['Map.tilt'],
        notCallable: {
          'Map.tilt': 'The call stops the app.',
          'Map.move': 'The call stops the app.',
        },
      );

      expect(findings, [
        'Map.move: [patrol-table] The not callable entry matches no API '
            'that needs a table entry. Remove it.',
        'Map.tilt: [patrol-table] The not callable entry matches no API '
            'that needs a table entry. Remove it.',
      ]);
    });

    test('an exemption does not remove a table finding', () {
      final findings = _check(
        [
          _entry(
            'Map.tilt',
            annotation: {_android},
            doc: 'Supported platforms: Android.',
            web: .other,
          ),
        ],
        exemptions: {'Map.tilt': 'The web member only writes a log message.'},
        patrolTable: [],
      );

      expect(findings, [startsWith('Map.tilt: [patrol-table] ')]);
    });

    test('a member that stores a value needs no table entry', () {
      final findings = _check([
        _entry(
          'Layer.color',
          annotation: {_android},
          doc: 'Supported platforms: Android.',
          delegates: false,
        ),
      ], patrolTable: []);

      expect(findings, isEmpty);
    });

    test('without a call table, the rule does not run', () {
      expect(_check([_androidOnly('Map.tilt')]), isEmpty);
    });
  });

  group('call table source', () {
    test('the names are the keys of the call table', () {
      final names = readPatrolTableNames('''
final other = <String, int>{'Not.this': 1};

final platformSupportCalls = <String, Call>{
  'Map.tilt': Call((map) => map.tilt(1)),
  'Options.getPath': Call((_) => Options.getPath(), sample: true),
};
''');

      expect(names, ['Map.tilt', 'Options.getPath']);
    });

    test('a source without the call table is an error', () {
      expect(
        () => readPatrolTableNames('final calls = <String, int>{};'),
        throwsFormatException,
      );
    });

    test('a key that is not a string literal is an error', () {
      expect(
        () => readPatrolTableNames('final platformSupportCalls = {name: 1};'),
        throwsFormatException,
      );
    });
  });

  test('findings are sorted by API name', () {
    final findings = _check([
      _entry('Map.tilt', web: .unsupported),
      _entry('Map.move', web: .unsupported),
    ]);

    expect(findings.map((finding) => finding.split(':').first), [
      'Map.move',
      'Map.tilt',
    ]);
  });
}
