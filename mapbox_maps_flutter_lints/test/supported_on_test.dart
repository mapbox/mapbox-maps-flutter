import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:mapbox_maps_flutter_lints/src/supported_on.dart';
import 'package:mapbox_maps_flutter_lints/src/unsupported_platform_rule.dart';
import 'package:test/test.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/stub_packages.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(SupportedOnTest);
  });
}

@reflectiveTest
class SupportedOnTest extends AnalysisRuleTest with StubPackages {
  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.web);
    addStubPackages();
    super.setUp();
  }

  /// Resolves [code] and returns the element that [declaration] names.
  Future<Element> _resolve(String code, String declaration) async {
    newFile(testFilePath, '${StubPackages.imports}$code');
    result = await resolveFile(testFilePath);
    final finder = _DeclarationFinder(declaration);
    result.unit.accept(finder);
    return finder.found!;
  }

  Future<void> test_memberAnnotation_gapIsMissingPlatform() async {
    final element = await _resolve('''
class A {
  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  void m() {}
}
''', 'm');
    final gap = SupportedOnReader.platformGapOf(element)!;
    expect(gap.unsupported, {SdkPlatform.web});
    expect(gap.planned, isEmpty);
    expect(gap.reason, isNull);
  }

  Future<void> test_plannedAndReason_carriedInGap() async {
    final element = await _resolve('''
@SupportedOn(
  {MapboxPlatform.android, MapboxPlatform.ios},
  planned: {MapboxPlatform.web},
  reason: 'Use B instead.',
)
void f() {}
''', 'f');
    final gap = SupportedOnReader.platformGapOf(element)!;
    expect(gap.unsupported, {SdkPlatform.web});
    expect(gap.planned, {SdkPlatform.web});
    expect(gap.reason, 'Use B instead.');
  }

  Future<void> test_plannedOutsideGap_dropped() async {
    final element = await _resolve('''
@SupportedOn(
  {MapboxPlatform.android, MapboxPlatform.ios},
  planned: {MapboxPlatform.ios, MapboxPlatform.web},
)
void f() {}
''', 'f');
    expect(SupportedOnReader.platformGapOf(element)!.planned, {
      SdkPlatform.web,
    });
  }

  Future<void> test_classAndMember_intersection() async {
    final element = await _resolve('''
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
class A {
  @SupportedOn({MapboxPlatform.android, MapboxPlatform.web})
  void m() {}
}
''', 'm');
    expect(SupportedOnReader.platformGapOf(element)!.unsupported, {
      SdkPlatform.ios,
      SdkPlatform.web,
    });
  }

  Future<void> test_getterOfAnnotatedField_gapFromField() async {
    final field = await _resolve('''
class A {
  @SupportedOn({MapboxPlatform.android})
  final int x = 0;
}
''', 'x');
    final getter = (field as FieldElement).getter!;
    expect(SupportedOnReader.platformGapOf(getter)!.unsupported, {
      SdkPlatform.ios,
      SdkPlatform.web,
    });
  }

  Future<void> test_unannotated_noGap() async {
    final element = await _resolve('void f() {}', 'f');
    expect(SupportedOnReader.platformGapOf(element), isNull);
  }

  Future<void> test_annotationFromOtherPackage_ignored() async {
    newPackage('other').addFile('lib/other.dart', r'''
enum MapboxPlatform { android, ios, web }

final class SupportedOn {
  const SupportedOn(this.platforms);
  final Set<MapboxPlatform> platforms;
}
''');
    final element = await _resolve('''
import 'package:other/other.dart' as other;

@other.SupportedOn({other.MapboxPlatform.android})
void f() {}
''', 'f');
    expect(SupportedOnReader.platformGapOf(element), isNull);
  }
}

class _DeclarationFinder extends GeneralizingAstVisitor<void> {
  _DeclarationFinder(this.name);

  final String name;
  Element? found;

  @override
  void visitDeclaration(Declaration node) {
    final fragment = node.declaredFragment;
    if (fragment?.name == name) found ??= fragment!.element;
    super.visitDeclaration(node);
  }

  @override
  void visitVariableDeclaration(VariableDeclaration node) {
    final fragment = node.declaredFragment;
    if (fragment?.name == name) found ??= fragment!.element;
    super.visitVariableDeclaration(node);
  }
}
