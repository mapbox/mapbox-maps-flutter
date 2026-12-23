import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';

import 'api_model.dart';
import 'matrix.dart';

/// A disagreement between a `@SupportedOn` annotation and the web
/// implementation or the doc comment.
final class Finding implements Comparable<Finding> {
  Finding(this.name, this.rule, this.message);

  /// The rule for the web implementation member of a facade member.
  static const webContract = 'web-contract';

  /// The rule for the platform lines of a doc comment.
  static const docLine = 'doc-line';

  /// The rule for the call table of the Patrol platform support test.
  static const patrolTable = 'patrol-table';

  /// The rule for an exemption that removes no finding.
  static const unusedExemption = 'unused-exemption';

  /// The qualified name of the API.
  final String name;

  final String rule;

  final String message;

  @override
  int compareTo(Finding other) {
    for (final order in [
      name.compareTo(other.name),
      rule.compareTo(other.rule),
    ]) {
      if (order != 0) return order;
    }
    return message.compareTo(other.message);
  }

  @override
  String toString() => '$name: [$rule] $message';
}

/// Returns the sorted findings for the APIs of [model].
///
/// The web contract applies to an API that calls one member of the platform
/// implementation:
/// - The web member always throws `UnimplementedError`: the annotation does
///   not list web and has web as planned.
/// - The web member always throws `UnsupportedError`, or no web class
///   implements the interface: the annotation does not list web and does not
///   have web as planned.
/// - The web member does other work: the annotation lists web.
///
/// The doc line rule applies to each API. The doc comment of an annotated API
/// has `Supported platforms: Android, iOS.` with the platforms of its own
/// annotation, and `Web support is planned.` for each planned platform. Other
/// APIs have neither line.
///
/// [exemptions] maps the qualified name of an API to the reason that its web
/// contract finding is not an error. An exemption does not remove a finding
/// of another rule. An exemption that removes no finding is a finding.
///
/// [patrolTableNames] has the entry names of the call table of the Patrol
/// platform support test. When it is not `null`, the table must have exactly
/// one entry for each API of [patrolRequiredEntries]. [notCallable] maps the
/// name of such an API that a test cannot call to the reason. An exemption
/// does not remove a finding of this rule.
List<Finding> checkPlatformSupport(
  ApiModel model,
  Map<String, String> exemptions, {
  Iterable<String>? patrolTableNames,
  Map<String, String> notCallable = const {},
}) {
  final findings = [
    for (final entry in model.entries) ...[
      ..._checkWebContract(entry),
      ..._checkDocLines(entry),
    ],
  ];
  bool isExempt(Finding finding) =>
      finding.rule == Finding.webContract &&
      exemptions.containsKey(finding.name);
  final exempted = {
    for (final finding in findings)
      if (isExempt(finding)) finding.name,
  };
  return [
    if (patrolTableNames != null)
      ..._checkPatrolTable(model, patrolTableNames.toSet(), notCallable),
    for (final finding in findings)
      if (!isExempt(finding)) finding,
    for (final name in exemptions.keys)
      if (!exempted.contains(name))
        Finding(
          name,
          Finding.unusedExemption,
          'The exemption matches no finding. Remove it.',
        ),
  ]..sort();
}

Iterable<Finding> _checkPatrolTable(
  ApiModel model,
  Set<String> tableNames,
  Map<String, String> notCallable,
) sync* {
  Finding finding(String name, String message) =>
      Finding(name, Finding.patrolTable, message);

  final required = patrolRequiredEntries(model);
  final requiredNames = {for (final entry in required) entry.qualifiedName};
  final publicNames = {
    for (final entry in matrixEntries(model)) entry.qualifiedName,
  };
  for (final name in tableNames.difference(requiredNames)) {
    yield finding(
      name,
      publicNames.contains(name)
          ? 'The call table of $_patrolTestName has an entry for the API, but '
                'the test does not have to call it. Remove the entry.'
          : 'The call table of $_patrolTestName has an entry for this name, '
                'but no public API has the name.',
    );
  }
  for (final name in notCallable.keys) {
    if (requiredNames.contains(name) && !tableNames.contains(name)) continue;
    yield finding(
      name,
      'The not callable entry matches no API that needs a table entry. '
      'Remove it.',
    );
  }
  for (final entry in required) {
    final name = entry.qualifiedName;
    if (tableNames.contains(name) || notCallable.containsKey(name)) continue;
    final platforms = [
      for (final platform in mobilePlatforms)
        if (!entry.supported.contains(platform)) platform.displayName,
    ].join(' and ');
    yield finding(
      name,
      '$platforms ${platforms.contains(' and ') ? 'do' : 'does'} not support '
      'the API, but the call table of $_patrolTestName has no entry for it.',
    );
  }
}

const _patrolTestName = 'platform_support_test.dart';

Iterable<Finding> _checkWebContract(ApiEntry entry) sync* {
  if (entry.delegations.isEmpty) return;
  Finding finding(String message) =>
      Finding(entry.qualifiedName, Finding.webContract, message);

  if (entry.delegations.length > 1) {
    yield finding(
      'The API calls ${entry.delegations.join(' and ')}. '
      'Add an exemption with the reason.',
    );
    return;
  }
  final target = entry.delegations.single;
  final webMember = entry.webMember;
  final listsWeb = entry.supported.contains(SdkPlatform.web);
  final plansWeb = entry.planned.contains(SdkPlatform.web);

  final String subject;
  switch (webMember?.bodyKind) {
    case WebBodyKind.mixed:
      yield finding(
        'The web classes that implement $target differ. '
        'Add an exemption with the reason.',
      );
      return;
    case WebBodyKind.other:
      if (!listsWeb) {
        yield finding(
          '$webMember is not a stub, '
          'but the annotation does not list web as supported.',
        );
      }
      return;
    case WebBodyKind.unimplemented:
      subject = '$webMember throws UnimplementedError';
      if (!listsWeb && !plansWeb) {
        yield finding(
          '$subject, but the annotation does not have web as planned.',
        );
      }
    case WebBodyKind.unsupported:
      subject = '$webMember throws UnsupportedError';
      if (plansWeb) {
        yield finding('$subject, but the annotation has web as planned.');
      }
    case null:
      subject = 'No web class implements $target';
      if (plansWeb) {
        yield finding('$subject, but the annotation has web as planned.');
      }
  }
  if (listsWeb) {
    yield finding('$subject, but the annotation lists web as supported.');
  }
}

final _supportedLine = RegExp(r'^Supported platforms:.*$', multiLine: true);
final _plannedLine = RegExp(r'^(\w+) support is planned\.$', multiLine: true);

/// The platform names in doc comments, in the order of the supported
/// platforms line.
const _docNames = {
  SdkPlatform.android: 'Android',
  SdkPlatform.ios: 'iOS',
  SdkPlatform.web: 'Web',
};

Iterable<Finding> _checkDocLines(ApiEntry entry) sync* {
  final doc = entry.doc ?? '';
  final supportedLines = [
    for (final match in _supportedLine.allMatches(doc)) match[0]!.trimRight(),
  ];
  final plannedNames = [
    for (final match in _plannedLine.allMatches(doc)) match[1]!,
  ];
  Finding finding(String message) =>
      Finding(entry.qualifiedName, Finding.docLine, message);

  final ownSupported = entry.ownSupported;
  final ownPlanned = entry.ownPlanned ?? const <SdkPlatform>{};
  if (ownSupported == null) {
    for (final line in [
      ...supportedLines,
      for (final name in plannedNames) '$name support is planned.',
    ]) {
      yield finding(
        'The doc comment has "$line", but the API has no annotation.',
      );
    }
    return;
  }

  final names = [
    for (final MapEntry(:key, :value) in _docNames.entries)
      if (ownSupported.contains(key)) value,
  ];
  final expected = 'Supported platforms: ${names.join(', ')}.';
  if (supportedLines.isEmpty) {
    yield finding(
      'The doc comment has no supported platforms line, '
      'but the annotation needs "$expected".',
    );
  }
  for (final line in supportedLines) {
    if (line == expected) continue;
    yield finding(
      'The doc comment has "$line", but the annotation needs "$expected".',
    );
  }

  final expectedPlanned = {
    for (final platform in ownPlanned) _docNames[platform]!,
  };
  for (final name in expectedPlanned.difference(plannedNames.toSet())) {
    yield finding(
      'The annotation has $name as planned, '
      'but the doc comment does not have "$name support is planned.".',
    );
  }
  for (final name in plannedNames.toSet().difference(expectedPlanned)) {
    yield finding(
      'The doc comment has "$name support is planned.", '
      'but the annotation does not have $name as planned.',
    );
  }
}

/// The name of the top-level map in the Patrol platform support test that
/// holds the call table. Its keys are string literals with the qualified
/// names of the APIs.
const patrolTableVariable = 'platformSupportCalls';

/// Returns the keys of the call table in the [source] of the Patrol platform
/// support test.
///
/// Throws a [FormatException] when [source] has no top-level variable with
/// the name [patrolTableVariable] and a map literal with string literal keys.
List<String> readPatrolTableNames(String source) {
  final unit = parseString(content: source, throwIfDiagnostics: false).unit;
  for (final declaration in unit.declarations) {
    if (declaration is! TopLevelVariableDeclaration) continue;
    for (final variable in declaration.variables.variables) {
      if (variable.name.lexeme != patrolTableVariable) continue;
      final table = variable.initializer;
      if (table is! SetOrMapLiteral) break;
      return [
        for (final element in table.elements)
          switch (element) {
            MapLiteralEntry(key: SimpleStringLiteral(:final value)) => value,
            _ => throw FormatException(
              'A key of $patrolTableVariable is not a string literal: $element',
            ),
          },
      ];
    }
  }
  throw const FormatException(
    'The source has no top-level map with the name $patrolTableVariable.',
  );
}
