import 'dart:convert';

import 'package:mapbox_maps_flutter_lints/main.dart';
import 'package:test/test.dart';

import '../tool/check_diagnostics.dart';

Map<String, Object> _diagnostic(
  String code,
  String file,
  int line,
  int column,
  String message,
) => {
  'code': code,
  'severity': 'WARNING',
  'type': 'STATIC_WARNING',
  'location': {
    'file': file,
    'range': {
      'start': {'offset': 0, 'line': line, 'column': column},
      'end': {'offset': 1, 'line': line, 'column': column + 1},
    },
  },
  'problemMessage': message,
  'correctionMessage': 'Try a platform check around the use.',
};

void main() {
  test('keeps the diagnostics of each rule that the plugin registers', () {
    final names = [
      for (final rule in MapboxMapsFlutterLintsPlugin.createRules()) rule.name,
    ];
    final json = jsonEncode({
      'version': 1,
      'diagnostics': [
        for (final name in names) _diagnostic(name, '/app/a.dart', 1, 1, 'm'),
        _diagnostic('unsupported_on_linux', '/app/a.dart', 1, 1, 'm'),
      ],
    });

    expect(names, isNotEmpty);
    expect(
      normalize(json, '/app').map((entry) => entry['code']),
      unorderedEquals(names),
    );
  });

  test('keeps only sorted plugin diagnostics with relative paths', () {
    final json = jsonEncode({
      'version': 1,
      'diagnostics': [
        _diagnostic('unsupported_on_web', '/app/lib/b.dart', 3, 5, 'b web'),
        _diagnostic('experimental_member_use', '/app/lib/a.dart', 1, 1, 'x'),
        _diagnostic('unsupported_on_ios', '/app/lib/a.dart', 9, 2, 'a ios'),
        _diagnostic('unsupported_on_android', '/app/lib/a.dart', 9, 1, 'a'),
        _diagnostic('unused_import', '/app/lib/b.dart', 1, 1, 'unused'),
      ],
    });

    expect(normalize(json, '/app'), [
      {
        'code': 'unsupported_on_android',
        'path': 'lib/a.dart',
        'line': 9,
        'column': 1,
        'message': 'a',
      },
      {
        'code': 'unsupported_on_ios',
        'path': 'lib/a.dart',
        'line': 9,
        'column': 2,
        'message': 'a ios',
      },
      {
        'code': 'unsupported_on_web',
        'path': 'lib/b.dart',
        'line': 3,
        'column': 5,
        'message': 'b web',
      },
    ]);
  });

  test('returns an empty list when no diagnostics exist', () {
    expect(normalize('{"version":1,"diagnostics":[]}', '/app'), isEmpty);
  });
}
