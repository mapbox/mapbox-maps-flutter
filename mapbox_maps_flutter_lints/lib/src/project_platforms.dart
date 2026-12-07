import 'package:analyzer/file_system/file_system.dart';
import 'package:yaml/yaml.dart';

import 'platform.dart';

/// Finds the platforms that a package targets.
///
/// The first source that gives a result wins:
///
/// 1. The top-level `platforms` key of the package pubspec.
/// 2. The `flutter: plugin: platforms` key of the package pubspec.
/// 3. The platform folders (`android`, `ios`, `web`) in the package root.
/// 4. The platforms of the pub workspace members that depend on the package,
///    directly or through other members.
/// 5. All platforms.
///
/// The result for a package stays in a cache while the files and folders that
/// gave it are unchanged. Each lookup checks them again, so a change applies
/// without a restart. The cache keeps the [maxEntries] packages that were used
/// last.
class ProjectPlatforms {
  /// Creates a resolver with a cache of [maxEntries] packages.
  ProjectPlatforms({this.maxEntries = 64}) : assert(maxEntries > 0);

  /// The maximum number of packages in the cache.
  final int maxEntries;

  // A map keeps insertion order. A hit moves the entry to the end, so the
  // first entry is the one used least recently.
  final _cache = <String, _Entry>{};

  /// The number of packages in the cache.
  int get cachedPackageCount => _cache.length;

  /// Returns the target platforms of the package that contains [file].
  Set<SdkPlatform> forFile(File file) {
    final root = _packageRootOf(file.parent);
    if (root == null) return SdkPlatform.all;

    final cached = _cache.remove(root.path);
    if (cached != null && cached.isCurrent) {
      _cache[root.path] = cached;
      return cached.platforms;
    }

    final reader = _Reader();
    final platforms =
        reader.declaredPlatforms(root) ??
        reader.workspaceConsumerPlatforms(root) ??
        SdkPlatform.all;
    _cache[root.path] = _Entry(platforms, reader.observations);
    if (_cache.length > maxEntries) _cache.remove(_cache.keys.first);
    return platforms;
  }

  Folder? _packageRootOf(Folder start) {
    for (final folder in start.withAncestors) {
      if (folder.getFile('pubspec.yaml').exists) return folder;
    }
    return null;
  }
}

/// A file or folder state that a result depends on.
///
/// The value is the modification stamp of a file (`-1` when it is missing), or
/// `1` or `0` for a folder that exists or does not exist.
typedef _Observation = ({Resource resource, int value});

int _valueOf(Resource resource) => switch (resource) {
  File() => resource.exists ? resource.modificationStamp : -1,
  _ => resource.exists ? 1 : 0,
};

class _Entry {
  _Entry(this.platforms, this.observations);

  final Set<SdkPlatform> platforms;
  final List<_Observation> observations;

  bool get isCurrent {
    for (final observation in observations) {
      try {
        if (_valueOf(observation.resource) != observation.value) return false;
      } on FileSystemException {
        return false;
      }
    }
    return true;
  }
}

/// Reads the platform sources and records each file and folder it reads.
class _Reader {
  final observations = <_Observation>[];

  bool _exists(Resource resource) {
    observations.add((resource: resource, value: _valueOf(resource)));
    return resource.exists;
  }

  /// Returns the platforms from the pubspec or the platform folders of [root].
  Set<SdkPlatform>? declaredPlatforms(Folder root) {
    final pubspec = _readPubspec(root);
    final declared = pubspec?['platforms'];
    if (declared is YamlMap) return _platformsIn(declared);
    if (pubspec?['flutter'] case {'plugin': {'platforms': final YamlMap map}}) {
      return _platformsIn(map);
    }
    final found = {
      for (final platform in SdkPlatform.values)
        if (_exists(root.getFolder(platform.name))) platform,
    };
    return found.isEmpty ? null : found;
  }

  Set<SdkPlatform> _platformsIn(YamlMap map) => {
    for (final key in map.keys) ?SdkPlatform.tryParse('$key'),
  };

  /// Returns the platforms of the workspace members that depend on [root].
  Set<SdkPlatform>? workspaceConsumerPlatforms(Folder root) {
    final members = _workspaceMembersFor(root);
    if (members == null) return null;

    final pubspecs = {
      for (final member in members) member: _readPubspec(member),
    };
    final folderByName = <String, Folder>{
      for (final MapEntry(key: folder, value: pubspec) in pubspecs.entries)
        if (pubspec?['name'] case final String name) name: folder,
    };
    final dependencies = <String, Set<String>>{
      for (final MapEntry(key: name, value: folder) in folderByName.entries)
        name: {
          for (final section in const ['dependencies', 'dev_dependencies'])
            if (pubspecs[folder]?[section] case final YamlMap entries)
              for (final key in entries.keys)
                if (folderByName.containsKey(key)) '$key',
        },
    };

    final target = _readPubspec(root)?['name'];
    final platforms = <SdkPlatform>{};
    for (final MapEntry(key: name, value: folder) in folderByName.entries) {
      if (name != target && _dependsOn(name, target, dependencies, {})) {
        platforms.addAll(declaredPlatforms(folder) ?? const {});
      }
    }
    return platforms.isEmpty ? null : platforms;
  }

  bool _dependsOn(
    String from,
    Object? target,
    Map<String, Set<String>> dependencies,
    Set<String> visited,
  ) {
    if (!visited.add(from)) return false;
    final direct = dependencies[from] ?? const {};
    return direct.contains(target) ||
        direct.any((name) => _dependsOn(name, target, dependencies, visited));
  }

  /// Returns the members of the pub workspace that contains [package].
  List<Folder>? _workspaceMembersFor(Folder package) {
    for (final folder in package.parent.withAncestors) {
      final entries = _readPubspec(folder)?['workspace'];
      if (entries is! YamlList) continue;
      final members = [
        for (final entry in entries) ..._expand(folder, '$entry'),
      ];
      if (members.any((member) => member.path == package.path)) return members;
    }
    return null;
  }

  /// Expands a workspace entry. A `*` path segment matches each child folder.
  Iterable<Folder> _expand(Folder root, String entry) {
    var folders = [root];
    for (final segment in entry.split('/')) {
      if (segment.isEmpty || segment == '.') continue;
      folders = [
        for (final folder in folders)
          if (segment == '*')
            ..._exists(folder)
                ? folder.getChildren().whereType<Folder>()
                : const <Folder>[]
          else
            folder.getFolder(segment),
      ];
    }
    return folders.where((folder) => _exists(folder.getFile('pubspec.yaml')));
  }

  YamlMap? _readPubspec(Folder folder) {
    final file = folder.getFile('pubspec.yaml');
    if (!_exists(file)) return null;
    try {
      final yaml = loadYaml(file.readAsStringSync());
      return yaml is YamlMap ? yaml : null;
    } on Exception {
      return null;
    }
  }
}
