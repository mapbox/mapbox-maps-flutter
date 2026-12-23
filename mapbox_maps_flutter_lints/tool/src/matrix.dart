import 'dart:convert';

import 'package:mapbox_maps_flutter_lints/src/platform.dart';

import 'api_model.dart';

/// The path of the JSON matrix in the directory of the SDK packages.
const matrixPath = 'mapbox_maps_flutter/doc/platform_support.json';

/// The path of the support map of the Patrol platform support test in the
/// directory of the SDK packages.
const patrolSupportMapPath =
    'mapbox_maps_flutter/example/patrol_test/platform_support.g.dart';

/// The directory of the facade library in the API reference that `dart doc`
/// makes.
const _apiReferenceLibrary = 'mapbox_maps_flutter';

/// The version of the structure of the JSON matrix.
const matrixSchemaVersion = 1;

const _updateCommand = 'make update-platform-matrix';

/// The member names that are not part of the API that an app calls: the
/// codec members of generated data classes and the overrides of `Object`
/// members.
const _plumbingNames = {'encode', 'decode', '==', 'hashCode', 'toString'};

/// Returns the content of the generated files for [model], by path in the
/// directory of the SDK packages.
///
/// [exemptions] has the APIs whose web contract finding the platform support
/// check does not report. [notCallable] has the APIs that the Patrol platform
/// support test does not call. Each value is the text that tells what the API
/// does on a platform that does not support it.
Map<String, String> renderGeneratedFiles(
  ApiModel model, {
  Map<String, String> exemptions = const {},
  Map<String, String> notCallable = const {},
}) => {
  matrixPath: renderMatrix(
    model,
    exemptions: exemptions,
    notCallable: notCallable,
  ),
  patrolSupportMapPath: renderPatrolSupportMap(model, notCallable: notCallable),
};

/// Returns the Dart source of the support map of the Patrol platform support
/// test: the names of the platforms that support each API of
/// [patrolRequiredEntries] that is not in [notCallable].
String renderPatrolSupportMap(
  ApiModel model, {
  Map<String, String> notCallable = const {},
}) {
  final out = StringBuffer()
    ..writeln('// This file is generated. Do not edit.')
    ..writeln('// To update it, run `$_updateCommand`.')
    ..writeln()
    ..writeln(
      '/// The platforms that support each API that the platform support '
      'test calls.',
    )
    ..writeln('const platformSupport = <String, Set<String>>{');
  for (final entry in patrolRequiredEntries(model)) {
    if (notCallable.containsKey(entry.qualifiedName)) continue;
    final platforms = [
      for (final platform in SdkPlatform.values)
        if (entry.supported.contains(platform)) "'${platform.name}'",
    ].join(', ');
    out.writeln("  '${entry.qualifiedName}': {$platforms},");
  }
  out.writeln('};');
  return out.toString();
}

/// Returns the paths of the files in [rendered] whose content is not equal to
/// the content in [committed], sorted.
List<String> staleGeneratedFiles(
  Map<String, String> rendered,
  Map<String, String> committed,
) => [
  for (final MapEntry(key: name, value: content) in rendered.entries)
    if (committed[name] != content) name,
]..sort();

/// Returns the APIs of [model] that an app can call, sorted by name.
List<ApiEntry> matrixEntries(ApiModel model) => [
  for (final entry in model.entries)
    if (!entry.isInternal &&
        !_plumbingNames.contains(_memberNameOf(entry.qualifiedName)))
      entry,
]..sort((a, b) => a.qualifiedName.compareTo(b.qualifiedName));

const _callableKinds = {
  ApiKind.function,
  ApiKind.constructor,
  ApiKind.method,
  ApiKind.getter,
  ApiKind.setter,
};

/// Returns the APIs that the Patrol platform support test must call, sorted
/// by name.
///
/// Such an API is in the matrix, is callable, calls the platform
/// implementation, and Android or iOS does not support it. A member that only
/// stores a value, such as a property of a layer or a field of a data class,
/// does not call the platform implementation.
List<ApiEntry> patrolRequiredEntries(ApiModel model) => [
  for (final entry in matrixEntries(model))
    if (_callableKinds.contains(entry.kind) &&
        entry.delegations.isNotEmpty &&
        !entry.supported.containsAll(mobilePlatforms))
      entry,
];

/// The platforms that the Patrol platform support test runs on.
const mobilePlatforms = [SdkPlatform.android, SdkPlatform.ios];

/// Returns the JSON matrix: the state of each platform for each API.
///
/// `types` has one object for each type, with its members in `members`.
/// `topLevel` has the functions and variables that are not in a type. The
/// name of a member does not have the name of its type. An unnamed
/// constructor has the name `new`. A getter and a setter of one property
/// have the same name and are two objects with different kinds.
///
/// The flags `static`, `const`, `deprecated`, `experimental` and `annotated` are only
/// in an object when they are `true`. A member of a deprecated or
/// experimental type has the flag of its type. `annotated` shows that the
/// API itself has the annotation, and does not only get its platforms from
/// its type. An enum value and a constructor do not have the `static` flag.
///
/// `apiPath` is the path of the page of the API in the API reference that
/// `dart doc` makes, relative to the root of the reference. The path of an
/// enum value is the page of its enum with a fragment.
///
/// `behavior` tells what a call does on a platform that does not support the
/// API, when the call does not throw `UnsupportedError`. It has one text for
/// each such platform. The web text comes from [exemptions]. The Android and
/// iOS texts come from [notCallable].
///
/// Increase [matrixSchemaVersion] when a change can break a reader of the
/// file.
String renderMatrix(
  ApiModel model, {
  Map<String, String> exemptions = const {},
  Map<String, String> notCallable = const {},
}) {
  Map<String, Object> statesOf(ApiEntry entry) {
    final behavior = {
      for (final platform in SdkPlatform.values)
        if (!entry.supported.contains(platform))
          platform.name: ?(platform == SdkPlatform.web
              ? exemptions
              : notCallable)[entry.qualifiedName],
    };
    return {..._statesOf(entry), if (behavior.isNotEmpty) 'behavior': behavior};
  }

  final entries = matrixEntries(model);
  final typeNames = {
    for (final entry in entries)
      if (entry.kind == ApiKind.type) entry.qualifiedName,
  };
  final members = <String, List<ApiEntry>>{};
  final topLevel = <ApiEntry>[];
  for (final entry in entries) {
    if (entry.kind == ApiKind.type) continue;
    final typeName = _typeNameOf(entry.qualifiedName);
    if (typeNames.contains(typeName)) {
      members.putIfAbsent(typeName!, () => []).add(entry);
    } else {
      topLevel.add(entry);
    }
  }
  final json = {
    'comment': 'Generated file. Do not edit.',
    'schemaVersion': matrixSchemaVersion,
    'platforms': [for (final platform in SdkPlatform.values) platform.name],
    'types': [
      for (final entry in entries)
        if (entry.kind == ApiKind.type)
          {
            'name': entry.qualifiedName,
            'kind': _typeKindNames[entry.typeKind]!,
            ...statesOf(entry),
            'apiPath': _typePathOf(entry),
            'members': [
              for (final member
                  in members[entry.qualifiedName] ?? const <ApiEntry>[])
                {
                  'name': _jsonNameOf(_memberNameOf(member.qualifiedName)),
                  'kind': member.kind.name,
                  ...statesOf(member),
                  'apiPath': _memberPathOf(entry, member),
                },
            ],
          },
    ],
    'topLevel': [
      for (final entry in topLevel)
        {
          'name': _jsonNameOf(entry.qualifiedName),
          'kind': entry.kind.name,
          ...statesOf(entry),
          'apiPath': _pagePathOf(_jsonNameOf(entry.qualifiedName), entry),
        },
    ],
  };
  return '${const JsonEncoder.withIndent('  ').convert(json)}\n';
}

/// Returns the state of each platform for [entry], and the reason that a
/// platform does not support it.
Map<String, Object> _statesOf(ApiEntry entry) => {
  for (final platform in SdkPlatform.values)
    platform.name: _stateOf(entry, platform).name,
  'reason': ?entry.reason,
  if (entry.isAnnotated) 'annotated': true,
  if (entry.isStatic) 'static': true,
  if (entry.isConst) 'const': true,
  if (entry.isExperimental) 'experimental': true,
  if (entry.isDeprecated) 'deprecated': true,
};

/// Returns [name] without the `=` that the model adds to a setter name.
String _jsonNameOf(String name) =>
    name.endsWith('=') ? name.substring(0, name.length - 1) : name;

const _typePageSuffixes = {
  TypeKind.classType: '-class',
  TypeKind.mixin: '-mixin',
  TypeKind.extensionType: '-extension-type',
};

String _typePathOf(ApiEntry type) =>
    '$_apiReferenceLibrary/${type.qualifiedName}'
    '${_typePageSuffixes[type.typeKind ?? TypeKind.classType] ?? ''}.html';

String _memberPathOf(ApiEntry type, ApiEntry member) {
  final typeName = type.qualifiedName;
  final name = _jsonNameOf(_memberNameOf(member.qualifiedName));
  return switch (member.kind) {
    ApiKind.enumValue => '${_typePathOf(type)}#$name',
    ApiKind.constructor => _pagePathOf(
      name == 'new' ? '$typeName/$typeName' : '$typeName/$typeName.$name',
      member,
    ),
    _ => _pagePathOf('$typeName/$name', member),
  };
}

/// Returns the path of the page with the given [name] for [entry]. The page
/// of a constant has a suffix.
String _pagePathOf(String name, ApiEntry entry) =>
    '$_apiReferenceLibrary/$name${entry.isConst ? '-constant' : ''}.html';

const _typeKindNames = {
  TypeKind.classType: 'class',
  TypeKind.enumType: 'enum',
  TypeKind.mixin: 'mixin',
  TypeKind.extension: 'extension',
  TypeKind.extensionType: 'extensionType',
  TypeKind.typeAlias: 'typedef',
  null: 'class',
};

enum _State { supported, planned, unsupported }

_State _stateOf(ApiEntry entry, SdkPlatform platform) {
  if (entry.supported.contains(platform)) return .supported;
  if (entry.planned.contains(platform)) return .planned;
  return .unsupported;
}

/// Returns the type name in a `Type.member` name, or `null` for a name
/// without a type.
String? _typeNameOf(String qualifiedName) {
  final dot = qualifiedName.indexOf('.');
  return dot == -1 ? null : qualifiedName.substring(0, dot);
}

String _memberNameOf(String qualifiedName) {
  final dot = qualifiedName.indexOf('.');
  return dot == -1 ? '' : qualifiedName.substring(dot + 1);
}
