import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The projects with a committed `expected_diagnostics.json`.
final _projects = [
  if (Directory('fixtures').existsSync())
    ...Directory('fixtures')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path)
        .where(
          (path) =>
              File(p.join(path, 'expected_diagnostics.json')).existsSync(),
        )
        .toList()
      ..sort(),
];

const _platformNames = {'Android': 'android', 'iOS': 'ios', 'web': 'web'};

/// Reads the platforms that the trailing comment of [line] names.
///
/// Returns `null` when the line has no trailing comment. A comment that starts
/// with `no report` names no platform. A text in parentheses is a note.
Set<String>? _expectedPlatforms(String line) {
  final index = line.indexOf(' // ');
  if (index < 0 || line.substring(0, index).trim().isEmpty) return null;
  final comment = line
      .substring(index + 4)
      .replaceAll(RegExp(r'\(.*\)'), '')
      .trim();
  if (comment.startsWith('no report')) return {};
  final words = comment.split(',').map((w) => w.trim());
  if (!words.any(_platformNames.containsKey)) return null;
  return {for (final word in words) ?_platformNames[word]};
}

bool _sameSet(Set<String>? a, Set<String>? b) =>
    (a ?? {}).length == (b ?? {}).length && (a ?? {}).containsAll(b ?? {});

void main() {
  for (final project in _projects) {
    test('the comments in $project match its baseline', () {
      final baseline =
          (jsonDecode(
                    File(
                      p.join(project, 'expected_diagnostics.json'),
                    ).readAsStringSync(),
                  )
                  as List)
              .cast<Map<String, dynamic>>();
      final actual = <String, Set<String>>{};
      for (final entry in baseline) {
        final code = entry['code'] as String;
        actual
            .putIfAbsent('${entry['path']}:${entry['line']}', () => {})
            .add(code.substring('unsupported_on_'.length));
      }

      final expected = <String, Set<String>>{};
      final sources = Directory(project)
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .where((f) => !f.path.contains('${p.separator}.dart_tool'));
      for (final file in sources) {
        final path = p.posix.joinAll(
          p.split(p.relative(file.path, from: project)),
        );
        final lines = file.readAsLinesSync();
        for (var i = 0; i < lines.length; i++) {
          final platforms = _expectedPlatforms(lines[i]);
          if (platforms != null && platforms.isNotEmpty) {
            expected['$path:${i + 1}'] = platforms;
          } else if (platforms == null &&
              actual.containsKey('$path:${i + 1}')) {
            expected['$path:${i + 1}'] = {'<no comment>'};
          }
        }
      }

      final mismatches = [
        for (final key in {...actual.keys, ...expected.keys})
          if (!_sameSet(actual[key], expected[key]))
            '$key: comment ${expected[key]?.toList() ?? 'none'}, '
                'baseline ${actual[key]?.toList() ?? 'none'}',
      ]..sort();
      expect(
        mismatches,
        isEmpty,
        reason:
            'Each line with a diagnostic must end with a comment that names '
            'its platforms, and each such comment must match the baseline.',
      );
    });
  }
}
