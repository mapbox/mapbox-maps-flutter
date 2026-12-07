/// Compares the plugin diagnostics of a package with a committed baseline.
///
/// Usage: `dart run tool/check_diagnostics.dart <dir> [--update] [--expect-none]`
///
/// The tool runs `dart analyze --format=json` in `<dir>` and keeps only the
/// diagnostics of the rules that this plugin registers. It compares them with
/// `<dir>/expected_diagnostics.json` and exits with 1 on a difference.
/// `--update` writes the current diagnostics to the baseline.
/// `--expect-none` expects no plugin diagnostics and reads no baseline.
library;

import 'dart:convert';
import 'dart:io';

import 'package:mapbox_maps_flutter_lints/main.dart';
import 'package:path/path.dart' as p;

const _baselineName = 'expected_diagnostics.json';

/// The codes of the rules that the plugin registers.
final _pluginCodes = {
  for (final rule in MapboxMapsFlutterLintsPlugin.createRules()) rule.name,
};

/// Returns the plugin diagnostics in the [json] output of
/// `dart analyze --format=json`, with paths relative to [root], sorted.
List<Map<String, Object>> normalize(String json, String root) {
  final decoded = jsonDecode(json) as Map<String, dynamic>;
  final diagnostics = (decoded['diagnostics'] as List)
      .cast<Map<String, dynamic>>();
  final result = [
    for (final diagnostic in diagnostics)
      if (_pluginCodes.contains(diagnostic['code'])) _entry(diagnostic, root),
  ];
  result.sort(_compare);
  return result;
}

Map<String, Object> _entry(Map<String, dynamic> diagnostic, String root) {
  final location = diagnostic['location'] as Map<String, dynamic>;
  final start = (location['range'] as Map<String, dynamic>)['start'] as Map;
  return {
    'code': diagnostic['code'] as String,
    'path': p.posix.joinAll(
      p.split(p.relative(location['file'] as String, from: root)),
    ),
    'line': start['line'] as int,
    'column': start['column'] as int,
    'message': diagnostic['problemMessage'] as String,
  };
}

int _compare(Map<String, Object> a, Map<String, Object> b) {
  for (final key in ['path', 'line', 'column', 'code', 'message']) {
    final order = Comparable.compare(
      a[key] as Comparable,
      b[key] as Comparable,
    );
    if (order != 0) return order;
  }
  return 0;
}

Future<void> main(List<String> arguments) async {
  final positional = arguments.where((a) => !a.startsWith('--')).toList();
  final update = arguments.contains('--update');
  final expectNone = arguments.contains('--expect-none');
  if (positional.length != 1 || (update && expectNone)) {
    stderr.writeln(
      'Usage: dart run tool/check_diagnostics.dart <dir> '
      '[--update | --expect-none]',
    );
    exit(64);
  }
  final root = p.canonicalize(positional.single);

  final analysis = await Process.run(Platform.resolvedExecutable, [
    'analyze',
    '--format=json',
    '.',
  ], workingDirectory: root);
  final output = (analysis.stdout as String)
      .split('\n')
      .firstWhere((line) => line.startsWith('{'), orElse: () => '');
  if (output.isEmpty) {
    stderr
      ..writeln('dart analyze gave no JSON output.')
      ..write(analysis.stdout)
      ..write(analysis.stderr);
    exit(1);
  }
  final actual = normalize(output, root);

  final baselineFile = File(p.join(root, _baselineName));
  if (update) {
    baselineFile.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(actual)}\n',
    );
    stdout.writeln(
      'Wrote ${actual.length} diagnostics to ${baselineFile.path}.',
    );
    return;
  }

  final expected = expectNone
      ? const <Map<String, Object>>[]
      : (jsonDecode(baselineFile.readAsStringSync()) as List)
            .map((e) => (e as Map).cast<String, Object>())
            .toList();

  if (expected.isNotEmpty && actual.isEmpty) {
    stderr.writeln(
      'The plugin gave no diagnostics, but the baseline has '
      '${expected.length}. The plugin did possibly not start.',
    );
    exit(1);
  }

  final expectedKeys = {for (final e in expected) jsonEncode(e)};
  final actualKeys = {for (final e in actual) jsonEncode(e)};
  final added = actualKeys.difference(expectedKeys);
  final removed = expectedKeys.difference(actualKeys);
  if (added.isEmpty && removed.isEmpty) {
    stdout.writeln('${actual.length} plugin diagnostics match the baseline.');
    return;
  }
  for (final entry in added) {
    stdout.writeln('+ $entry');
  }
  for (final entry in removed) {
    stdout.writeln('- $entry');
  }
  stdout.writeln(
    'The plugin diagnostics differ from the baseline. To accept the change, '
    'run the tool with --update.',
  );
  exit(1);
}
