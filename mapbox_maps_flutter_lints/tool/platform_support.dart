/// Reads the platform support of the public SDK APIs.
///
/// Usage: `dart run tool/platform_support.dart <command> [<packages-dir>]`
///
/// `list` prints each API that has a `@SupportedOn` annotation, with the
/// platforms that support it and the platforms that have planned support.
///
/// `check` prints each API whose annotation disagrees with its web
/// implementation or its doc comment, and each API that the call table of the
/// Patrol platform support test must have and does not have. It exits with 1
/// when it finds one. `platform_support_exemptions.dart` has the APIs that it
/// does not report.
///
/// `generate-matrix` writes the platform support matrix of all public APIs to
/// `mapbox_maps_flutter/doc/platform_support.json`.
/// It also writes `platform_support.g.dart`, the support map that the Patrol
/// platform support test reads.
///
/// `check-matrix` compares the matrix files with the current APIs, and exits
/// with 1 when a file is not up to date.
///
/// `<packages-dir>` is the pub workspace that contains the SDK packages. The
/// default is the parent directory of this package. Run `flutter pub get` in
/// that directory first.
library;

import 'dart:io';

import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:path/path.dart' as p;

import 'platform_support_exemptions.dart';
import 'src/api_model.dart';
import 'src/matrix.dart';
import 'src/platform_support_check.dart';

/// Returns one line for each annotated API of [model].
List<String> listAnnotated(ApiModel model) => [
  for (final entry in model.entries)
    if (entry.isAnnotated)
      [
        entry.qualifiedName,
        'supported: ${_names(entry.supported)}',
        if (entry.planned.isNotEmpty) 'planned: ${_names(entry.planned)}',
      ].join(' | '),
];

String _names(Set<SdkPlatform> platforms) => platforms.isEmpty
    ? 'none'
    : [
        for (final platform in SdkPlatform.values)
          if (platforms.contains(platform)) platform.displayName,
      ].join(', ');

/// The path of the Patrol platform support test in the directory of the SDK
/// packages. The `check` command reads the names of its call table.
const _patrolTestPath =
    'mapbox_maps_flutter/example/patrol_test/platform_support_test.dart';

/// Returns the file with the given [path] in [packagesDir].
File _packagesFile(String packagesDir, String path) =>
    File(p.joinAll([packagesDir, ...p.posix.split(path)]));

Future<void> main(List<String> arguments) async {
  const commands = {'list', 'check', 'generate-matrix', 'check-matrix'};
  if (arguments.isEmpty ||
      arguments.length > 2 ||
      !commands.contains(arguments.first)) {
    stderr.writeln(
      'Usage: dart run tool/platform_support.dart '
      '<${commands.join('|')}> [<packages-dir>]',
    );
    exit(64);
  }
  final packagesDir = p.canonicalize(
    arguments.length == 2 ? arguments[1] : p.join(Directory.current.path, '..'),
  );
  final model = await ApiModel.load(packagesDir);
  switch (arguments.first) {
    case 'list':
      final lines = listAnnotated(model);
      lines.forEach(stdout.writeln);
      stdout.writeln('${lines.length} annotated APIs.');
    case 'check':
      final findings = checkPlatformSupport(
        model,
        platformSupportExemptions,
        patrolTableNames: readPatrolTableNames(
          _packagesFile(packagesDir, _patrolTestPath).readAsStringSync(),
        ),
        notCallable: platformSupportNotCallable,
      );
      findings.forEach(stdout.writeln);
      stdout.writeln('${findings.length} platform support findings.');
      if (findings.isNotEmpty) exitCode = 1;
    case 'generate-matrix':
      for (final MapEntry(key: path, value: content) in renderGeneratedFiles(
        model,
        exemptions: platformSupportExemptions,
        notCallable: platformSupportNotCallable,
      ).entries) {
        final file = _packagesFile(packagesDir, path)
          ..createSync(recursive: true)
          ..writeAsStringSync(content);
        stdout.writeln('Wrote ${file.path}.');
      }
    case 'check-matrix':
      final rendered = renderGeneratedFiles(
        model,
        exemptions: platformSupportExemptions,
        notCallable: platformSupportNotCallable,
      );
      final committed = {
        for (final path in rendered.keys)
          if (_packagesFile(packagesDir, path) case final file
              when file.existsSync())
            path: file.readAsStringSync(),
      };
      final stale = staleGeneratedFiles(rendered, committed);
      if (stale.isEmpty) {
        stdout.writeln('The platform support matrix is up to date.');
        return;
      }
      for (final path in stale) {
        stdout.writeln(
          '${_packagesFile(packagesDir, path).path} is not up to date.',
        );
      }
      stdout.writeln(
        'To update the matrix, run `make update-platform-matrix`.',
      );
      exitCode = 1;
  }
}
