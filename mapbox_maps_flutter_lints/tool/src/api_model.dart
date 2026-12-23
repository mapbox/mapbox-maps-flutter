import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/session.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/file_system/file_system.dart';
import 'package:analyzer/file_system/physical_file_system.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:mapbox_maps_flutter_lints/src/supported_on.dart';

/// The kind of a public API.
enum ApiKind {
  /// A class, mixin, enum, extension, extension type or type alias.
  type,
  function,
  variable,
  constructor,
  method,
  getter,
  setter,
  field,
  enumValue,
}

/// The kind of the declaration of an [ApiKind.type] API.
enum TypeKind {
  classType,
  enumType,
  mixin,
  extension,
  extensionType,
  typeAlias,
}

/// What the body of a web implementation member does.
enum WebBodyKind {
  /// The whole body throws an `UnimplementedError`.
  unimplemented,

  /// The whole body throws an `UnsupportedError`.
  unsupported,

  /// The body does other work. A conditional throw is in this kind.
  other,

  /// Two or more web classes implement the member, and their body kinds
  /// differ.
  mixed,
}

/// The member of the web implementation that a facade member calls.
final class WebMember {
  WebMember({
    required this.className,
    required this.name,
    required this.bodyKind,
  });

  /// The name of the class that declares the member.
  final String className;

  /// The name of the member.
  final String name;

  final WebBodyKind bodyKind;

  @override
  String toString() => '$className.$name';
}

/// A public API of the SDK with its platform support.
final class ApiEntry {
  ApiEntry({
    required this.qualifiedName,
    required this.kind,
    required this.libraryUri,
    required this.supported,
    required this.planned,
    required this.reason,
    required this.ownSupported,
    required this.ownPlanned,
    required this.doc,
    required this.delegations,
    required this.webMember,
    this.isInternal = false,
    this.typeKind,
    this.isStatic = false,
    this.isConst = false,
    this.isDeprecated = false,
    this.isExperimental = false,
  });

  /// The name of the API, with the name of its enclosing type.
  ///
  /// An unnamed constructor has the name `new`. A setter name ends with `=`.
  final String qualifiedName;

  final ApiKind kind;

  /// The URI of the library that declares the API.
  final Uri libraryUri;

  /// The platforms that support the API.
  ///
  /// The set is the intersection of the annotation on the API and the
  /// annotation on its enclosing type.
  final Set<SdkPlatform> supported;

  /// The platforms that do not support the API now, but will in a later
  /// release.
  final Set<SdkPlatform> planned;

  /// The reason that the annotation gives, or `null`.
  final String? reason;

  /// The platforms that the annotation on the API itself lists, or `null`
  /// when the API has no annotation.
  ///
  /// An annotation on the enclosing type does not count.
  final Set<SdkPlatform>? ownSupported;

  /// The planned platforms of the annotation on the API itself, or `null`
  /// when the API has no annotation.
  final Set<SdkPlatform>? ownPlanned;

  /// Whether the API itself has a `@SupportedOn` annotation.
  bool get isAnnotated => ownSupported != null;

  /// The text of the doc comment without the comment markers, or `null`.
  final String? doc;

  /// The names of the platform interface members that the API calls on its
  /// `_impl` field or `impl` getter, as `Type.member`.
  final List<String> delegations;

  /// The web member that the API reaches through its `_impl` delegation.
  ///
  /// The value is `null` when the API does not have exactly one delegation, or
  /// when no web class implements the delegation target.
  final WebMember? webMember;

  /// Whether the API, its accessor variable or its enclosing type has the
  /// `@internal`, `@visibleForTesting` or `@protected` annotation. An app
  /// does not call such an API.
  final bool isInternal;

  /// The kind of the declaration, or `null` when the API is not a type.
  final TypeKind? typeKind;

  /// Whether the API is a static member of its type. The value is `false`
  /// for an enum value and for a constructor.
  final bool isStatic;

  /// Whether the API is a constant field or a constant top-level variable.
  /// The value is `false` for an enum value.
  final bool isConst;

  /// Whether the API or its enclosing type has the `@Deprecated` annotation.
  final bool isDeprecated;

  /// Whether the API or its enclosing type has the `@experimental`
  /// annotation.
  final bool isExperimental;

  @override
  String toString() => qualifiedName;
}

/// The public APIs of `package:mapbox_maps_flutter`.
final class ApiModel {
  ApiModel(this.entries);

  static const _facadePackage = 'mapbox_maps_flutter';
  static const _webPackage = 'mapbox_maps_flutter_web';

  /// The APIs, sorted by [ApiEntry.qualifiedName].
  final List<ApiEntry> entries;

  /// Returns the entry with the given [qualifiedName].
  ApiEntry entry(String qualifiedName) => entries.firstWhere(
    (entry) => entry.qualifiedName == qualifiedName,
    orElse: () => throw ArgumentError.value(qualifiedName, 'qualifiedName'),
  );

  /// Reads the model from the SDK packages in [packagesDir].
  ///
  /// [packagesDir] is the absolute path of the pub workspace that contains
  /// the SDK packages. Its dependencies must be resolved.
  static Future<ApiModel> load(
    String packagesDir, {
    ResourceProvider? resourceProvider,
    String? sdkPath,
  }) async {
    final provider = resourceProvider ?? PhysicalResourceProvider.INSTANCE;
    final path = provider.pathContext;
    final facadeLib = path.join(packagesDir, _facadePackage, 'lib');
    final webLib = path.join(packagesDir, _webPackage, 'lib');
    final collection = AnalysisContextCollection(
      includedPaths: [facadeLib, webLib],
      resourceProvider: provider,
      sdkPath: sdkPath,
    );
    try {
      final facadePath = path.join(facadeLib, '$_facadePackage.dart');
      final session = collection.contextFor(facadePath).currentSession;
      final facade = await session.getResolvedLibrary(facadePath);
      if (facade is! ResolvedLibraryResult) {
        throw StateError('Cannot resolve $facadePath: $facade');
      }
      final builder = _Builder(session);
      await builder.addWebClasses(provider.getFolder(webLib));
      await builder.addExports(facade.element);
      return ApiModel(
        builder.entries
          ..sort((a, b) => a.qualifiedName.compareTo(b.qualifiedName)),
      );
    } finally {
      await collection.dispose();
    }
  }
}

final class _Builder {
  _Builder(this._session);

  static const _sdkUriPrefix = 'package:mapbox_maps_flutter';
  static const _facadeUriPrefix = 'package:mapbox_maps_flutter/';

  /// The names of the members that hold the platform implementation.
  static const _delegateNames = {'_impl', 'impl'};

  final AnalysisSession _session;
  final entries = <ApiEntry>[];
  final _webClasses = <ClassElement>[];
  final _libraries = <LibraryElement, ResolvedLibraryResult?>{};
  final _bodyKinds = <ExecutableElement, WebBodyKind>{};

  /// Collects the concrete classes of the web package.
  Future<void> addWebClasses(Folder folder) async {
    if (!folder.exists) return;
    for (final child in folder.getChildren()) {
      if (child is Folder) {
        await addWebClasses(child);
      } else if (child is File && child.path.endsWith('.dart')) {
        // The result of a part file is not a library. Its library has it.
        final result = await _session.getResolvedLibrary(child.path);
        if (result is! ResolvedLibraryResult) continue;
        _libraries[result.element] = result;
        _webClasses.addAll(
          result.element.classes.where((element) => !element.isAbstract),
        );
      }
    }
  }

  /// Adds an entry for each public SDK API that [facade] exports.
  Future<void> addExports(LibraryElement facade) async {
    final seen = <Element>{};
    for (final exported in facade.exportNamespace.definedNames2.values) {
      // A top-level variable is in the namespace as its accessors.
      final element =
          exported is PropertyAccessorElement && exported.isOriginVariable
          ? exported.variable
          : exported;
      if (!seen.add(element)) continue;
      final uri = element.library?.uri.toString() ?? '';
      if (!uri.startsWith(_sdkUriPrefix)) continue;
      await _addTopLevel(element);
    }
  }

  Future<void> _addTopLevel(Element element) async {
    final name = element.name;
    if (name == null) return;
    switch (element) {
      case InstanceElement():
        await _add(element, name, ApiKind.type);
        await _addMembers(element, name);
      case TypeAliasElement():
        await _add(element, name, ApiKind.type);
      case TopLevelFunctionElement():
        await _add(element, name, ApiKind.function);
      case TopLevelVariableElement():
        await _add(element, name, ApiKind.variable);
      case GetterElement():
        await _add(element, name, ApiKind.getter);
      case SetterElement():
        await _add(element, '$name=', ApiKind.setter);
    }
  }

  Future<void> _addMembers(InstanceElement type, String typeName) async {
    Future<void> add(Element member, ApiKind kind, {String suffix = ''}) async {
      final name = member.name;
      if (name == null || !member.isPublic) return;
      await _add(member, '$typeName.$name$suffix', kind);
    }

    if (type is InterfaceElement) {
      // An app cannot call a generative constructor of a sealed class.
      final isSealed = type is ClassElement && type.isSealed;
      for (final constructor in type.constructors) {
        if (constructor.isOriginDeclaration &&
            (constructor.isFactory || !isSealed)) {
          await add(constructor, ApiKind.constructor);
        }
      }
    }
    for (final field in type.fields) {
      if (!field.isOriginDeclaration) continue;
      await add(field, field.isEnumConstant ? .enumValue : .field);
    }
    for (final getter in type.getters) {
      if (getter.isOriginDeclaration) await add(getter, ApiKind.getter);
    }
    for (final setter in type.setters) {
      if (setter.isOriginDeclaration) {
        await add(setter, ApiKind.setter, suffix: '=');
      }
    }
    for (final method in type.methods) {
      await add(method, ApiKind.method);
    }
  }

  Future<void> _add(Element element, String qualifiedName, ApiKind kind) async {
    final gap = SupportedOnReader.platformGapOf(element);
    final own = SupportedOnReader.ownAnnotationOf(element);
    final delegations = element is ExecutableElement
        ? await _delegationsOf(element)
        : const <ExecutableElement>[];
    entries.add(
      ApiEntry(
        qualifiedName: qualifiedName,
        kind: kind,
        libraryUri: element.library!.uri,
        supported: SdkPlatform.all.difference(gap?.unsupported ?? const {}),
        planned: gap?.planned ?? const {},
        reason: gap?.reason,
        ownSupported: own?.supported,
        ownPlanned: own?.planned,
        doc: _docOf(element),
        delegations: [
          for (final target in delegations)
            '${target.enclosingElement?.name}.${target.name}',
        ],
        isInternal: _isInternal(element),
        typeKind: kind == ApiKind.type ? _typeKindOf(element) : null,
        isStatic: _isStatic(element),
        isConst: _isConst(element),
        isDeprecated: _hasMetadata(element, (m) => m.hasDeprecated),
        isExperimental: _hasMetadata(element, (m) => m.hasExperimental),
        webMember: delegations.length == 1
            ? await _webMemberFor(delegations.single)
            : null,
      ),
    );
  }

  static bool _isInternal(Element element) => _hasMetadata(
    element,
    (metadata) =>
        metadata.hasInternal ||
        metadata.hasVisibleForTesting ||
        metadata.hasProtected,
  );

  /// Whether [test] is true for the metadata of [element], of its accessor
  /// variable or of its enclosing type.
  static bool _hasMetadata(Element element, bool Function(Metadata) test) {
    bool has(Element? annotated) =>
        annotated != null && test(annotated.metadata);
    final enclosing = element.enclosingElement;
    return has(element) ||
        (element is PropertyAccessorElement && has(element.variable)) ||
        (enclosing is InstanceElement && has(enclosing));
  }

  static TypeKind _typeKindOf(Element element) => switch (element) {
    EnumElement() => .enumType,
    MixinElement() => .mixin,
    ExtensionTypeElement() => .extensionType,
    ExtensionElement() => .extension,
    TypeAliasElement() => .typeAlias,
    _ => .classType,
  };

  static bool _isStatic(Element element) => switch (element) {
    FieldElement() => element.isStatic && !element.isEnumConstant,
    MethodElement() => element.isStatic,
    PropertyAccessorElement() =>
      element.isStatic && element.enclosingElement is InstanceElement,
    _ => false,
  };

  static bool _isConst(Element element) => switch (element) {
    FieldElement() => element.isConst && !element.isEnumConstant,
    TopLevelVariableElement() => element.isConst,
    _ => false,
  };

  static String? _docOf(Element element) {
    final comment = element.documentationComment;
    if (comment == null) return null;
    return comment
        .split('\n')
        .map((line) => line.trimLeft().replaceFirst(RegExp(r'^/// ?'), ''))
        .join('\n')
        .trim();
  }

  /// Returns the distinct members that the body of [member] reads or calls on
  /// its delegate field.
  Future<List<ExecutableElement>> _delegationsOf(
    ExecutableElement member,
  ) async {
    // Only the facade package delegates to the platform interface.
    if (!member.library.uri.toString().startsWith(_facadeUriPrefix)) {
      return const [];
    }
    final body = await _bodyOf(member);
    if (body == null) return const [];
    final visitor = _DelegationVisitor(_delegateNames);
    body.accept(visitor);
    return visitor.targets.toList();
  }

  Future<WebMember?> _webMemberFor(ExecutableElement target) async {
    final interface = target.enclosingElement;
    final name = target.name;
    if (interface is! InterfaceElement || name == null) return null;
    final implementations = <ExecutableElement>{};
    for (final webClass in _webClasses) {
      if (!webClass.allSupertypes.any((type) => type.element == interface)) {
        continue;
      }
      final library = webClass.library;
      final implementation = switch (target) {
        GetterElement() => webClass.lookUpGetter(name: name, library: library),
        SetterElement() => webClass.lookUpSetter(name: name, library: library),
        _ => webClass.lookUpMethod(name: name, library: library),
      };
      if (implementation != null && !implementation.isAbstract) {
        implementations.add(implementation.baseElement);
      }
    }
    if (implementations.isEmpty) return null;
    final kinds = <WebBodyKind>{
      for (final implementation in implementations)
        await _bodyKindOf(implementation),
    };
    final first = implementations.first;
    return WebMember(
      className: first.enclosingElement?.name ?? '',
      name: name,
      bodyKind: kinds.length == 1 ? kinds.single : WebBodyKind.mixed,
    );
  }

  Future<WebBodyKind> _bodyKindOf(ExecutableElement member) async {
    final cached = _bodyKinds[member];
    if (cached != null) return cached;
    // This value stops the recursion of a helper that calls itself.
    _bodyKinds[member] = WebBodyKind.other;
    final body = await _bodyOf(member);
    return _bodyKinds[member] = await _kindOfBody(body);
  }

  Future<WebBodyKind> _kindOfBody(FunctionBody? body) async {
    final Expression? expression;
    switch (body) {
      case ExpressionFunctionBody():
        expression = body.expression;
      case BlockFunctionBody(block: Block(statements: [final statement])):
        expression = switch (statement) {
          ExpressionStatement() => statement.expression,
          ReturnStatement() => statement.expression,
          _ => null,
        };
      default:
        expression = null;
    }
    return expression == null ? .other : _kindOfExpression(expression);
  }

  /// Returns the error that [expression] always gives.
  ///
  /// The expression is a `throw`, a `Future.error`, or a call to a function
  /// whose whole body is one of these.
  Future<WebBodyKind> _kindOfExpression(Expression expression) async {
    switch (expression.unParenthesized) {
      case AwaitExpression(expression: final awaited):
        return _kindOfExpression(awaited);
      case ThrowExpression(expression: final thrown):
        return _kindOfError(thrown.staticType);
      case InstanceCreationExpression(
            :final constructorName,
            :final argumentList,
          )
          when constructorName.element?.name == 'error' &&
              (constructorName.type.type?.isDartAsyncFuture ?? false):
        final error = argumentList.arguments.firstOrNull;
        return error == null
            ? .other
            : _kindOfError(error.argumentExpression.staticType);
      case MethodInvocation(:final methodName):
        final callee = methodName.element;
        if (callee is! ExecutableElement) return .other;
        if (!_libraries.containsKey(callee.library)) return .other;
        return _bodyKindOf(callee.baseElement);
      default:
        return .other;
    }
  }

  static WebBodyKind _kindOfError(DartType? type) {
    if (type is! InterfaceType) return .other;
    bool isCoreError(InterfaceType candidate, String name) =>
        candidate.element.name == name && candidate.element.library.isDartCore;
    bool isA(String name) =>
        isCoreError(type, name) ||
        type.allSupertypes.any((supertype) => isCoreError(supertype, name));
    // UnimplementedError implements UnsupportedError.
    if (isA('UnimplementedError')) return .unimplemented;
    if (isA('UnsupportedError')) return .unsupported;
    return .other;
  }

  /// Returns the resolved body of [member], or `null` when it has no body.
  Future<FunctionBody?> _bodyOf(ExecutableElement member) async {
    final library = member.library;
    if (!_libraries.containsKey(library)) {
      final result = await _session.getResolvedLibraryByElement(library);
      _libraries[library] = result is ResolvedLibraryResult ? result : null;
    }
    final node = _libraries[library]
        ?.getFragmentDeclaration(member.firstFragment)
        ?.node;
    return switch (node) {
      MethodDeclaration() => node.body,
      FunctionDeclaration() => node.functionExpression.body,
      ConstructorDeclaration() => node.body,
      _ => null,
    };
  }
}

/// Collects the members that a function body reads or calls on a delegate.
final class _DelegationVisitor extends RecursiveAstVisitor<void> {
  _DelegationVisitor(this._delegateNames);

  final Set<String> _delegateNames;
  final targets = <ExecutableElement>{};

  bool _isDelegate(Expression? target) =>
      target is SimpleIdentifier && _delegateNames.contains(target.name);

  void _collect(Element? element) {
    if (element is ExecutableElement) targets.add(element.baseElement);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    if (_isDelegate(node.target)) _collect(node.methodName.element);
    super.visitMethodInvocation(node);
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    if (_isDelegate(node.prefix)) _collect(node.identifier.element);
    super.visitPrefixedIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    if (_isDelegate(node.target)) _collect(node.propertyName.element);
    super.visitPropertyAccess(node);
  }

  @override
  void visitAssignmentExpression(AssignmentExpression node) {
    final target = switch (node.leftHandSide) {
      PrefixedIdentifier(:final prefix) => prefix,
      PropertyAccess(:final target) => target,
      _ => null,
    };
    if (_isDelegate(target)) _collect(node.writeElement);
    super.visitAssignmentExpression(node);
  }
}
