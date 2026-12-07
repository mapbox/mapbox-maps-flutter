import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:mapbox_maps_flutter_lints/src/unsupported_platform_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/stub_packages.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(WebGuardsTest);
    defineReflectiveTests(IosGuardsTest);
    defineReflectiveTests(AndroidGuardsTest);
  });
}

/// Runs guarded code that calls `none()`, an API that no platform supports.
abstract class _GuardsTest extends AnalysisRuleTest with StubPackages {
  SdkPlatform get platform;

  static const _imports =
      '''
${StubPackages.imports}import 'dart:io';
''';

  static const _declarations = '''

@SupportedOn({})
Object? none() => null;

void use(Object? value) {}

bool usesImports(Platform? platform) => kIsWeb;
''';

  @override
  void setUp() {
    rule = UnsupportedPlatformRule(platform);
    addStubPackages();
    super.setUp();
  }

  /// Checks that each `none()` call in [code] reports when [reports] is true,
  /// and that no call reports when it is false.
  Future<void> _check(
    String code, {
    required bool reports,
    String imports = '',
  }) async {
    final header = '$_imports$imports$_declarations';
    final source = '$header$code';
    await assertDiagnostics(source, [
      if (reports)
        for (final match in 'none'.allMatches(source, header.length))
          lint(match.start, 'none'.length),
    ]);
  }
}

@reflectiveTest
class WebGuardsTest extends _GuardsTest {
  @override
  SdkPlatform get platform => SdkPlatform.web;

  Future<void> test_unguarded_reports() =>
      _check('void f() { none(); }', reports: true);

  Future<void> test_kIsWeb_ifThen() => _check('''
void f() {
  if (!kIsWeb) none();
}
''', reports: false);

  Future<void> test_kIsWeb_ifThen_opposite() => _check('''
void f() {
  if (kIsWeb) none();
}
''', reports: true);

  Future<void> test_kIsWeb_elseBranch() => _check('''
void f() {
  if (kIsWeb) {
  } else {
    none();
  }
}
''', reports: false);

  Future<void> test_kIsWeb_elseBranch_opposite() => _check('''
void f() {
  if (!kIsWeb) {
  } else {
    none();
  }
}
''', reports: true);

  Future<void> test_kIsWasm_whenFalseKeepsWeb() => _check('''
void f() {
  if (!kIsWasm) none();
}
''', reports: true);

  Future<void> test_kIsWasm_whenTrueKeepsWeb() => _check('''
void f() {
  if (kIsWasm) none();
}
''', reports: true);

  Future<void> test_and() => _check('''
void f(bool b) {
  if (b && !kIsWeb) none();
  use(!kIsWeb && b ? none : null);
}
''', reports: false);

  Future<void> test_and_rightOperand() => _check('''
bool g() => !kIsWeb && (none() == null);
''', reports: false);

  Future<void> test_and_rightOperand_opposite() => _check('''
bool g() => kIsWeb && (none() == null);
''', reports: true);

  Future<void> test_or() => _check('''
void f(bool b) {
  if (kIsWeb || b) {
  } else {
    none();
  }
}
''', reports: false);

  Future<void> test_or_rightOperand() => _check('''
bool g() => kIsWeb || (none() == null);
''', reports: false);

  Future<void> test_or_opposite() => _check('''
void f(bool b) {
  if (kIsWeb || b) none();
}
''', reports: true);

  Future<void> test_collectionIf() => _check('''
List<Object?> f() => [if (!kIsWeb) none];
''', reports: false);

  Future<void> test_collectionIf_opposite() => _check('''
List<Object?> f() => [if (kIsWeb) none];
''', reports: true);

  Future<void> test_ternary() => _check('''
Object? f() => kIsWeb ? null : none;
''', reports: false);

  Future<void> test_ternary_opposite() => _check('''
Object? f() => kIsWeb ? none : null;
''', reports: true);

  Future<void> test_earlyReturn() => _check('''
void f() {
  if (kIsWeb) return;
  none();
}
''', reports: false);

  Future<void> test_earlyReturn_opposite() => _check('''
void f() {
  if (!kIsWeb) return;
  none();
}
''', reports: true);

  Future<void> test_earlyThrow_block() => _check('''
void f() {
  if (kIsWeb) {
    throw UnsupportedError('web');
  }
  none();
}
''', reports: false);

  Future<void> test_earlyExit_withElse() => _check('''
void f() {
  if (kIsWeb) {
    return;
  } else {
    use(0);
  }
  none();
}
''', reports: false);

  Future<void> test_earlyExit_inElse() => _check('''
void f() {
  if (!kIsWeb) {
    use(0);
  } else {
    return;
  }
  none();
}
''', reports: false);

  Future<void> test_earlyExit_withElse_opposite() => _check('''
void f() {
  if (!kIsWeb) {
    return;
  } else {
    use(0);
  }
  none();
}
''', reports: true);

  Future<void> test_earlyExit_notAlways_opposite() => _check('''
void f(bool b) {
  if (kIsWeb) {
    if (b) return;
  }
  none();
}
''', reports: true);

  Future<void> test_earlyExit_inSwitchCase() => _check('''
void f(int i) {
  switch (i) {
    case 0:
      if (kIsWeb) break;
      none();
  }
}
''', reports: false);

  Future<void> test_earlyExit_inSwitchCase_opposite() => _check('''
void f(int i) {
  switch (i) {
    case 0:
      if (!kIsWeb) break;
      none();
  }
}
''', reports: true);

  Future<void> test_assert() => _check('''
void f() {
  assert(!kIsWeb);
  none();
}
''', reports: false);

  Future<void> test_assert_opposite() => _check('''
void f() {
  assert(kIsWeb);
  none();
}
''', reports: true);

  Future<void> test_closure() => _check('''
void f() {
  if (!kIsWeb) {
    use(() => none());
  }
}
''', reports: false);

  Future<void> test_finalVariable() => _check('''
final bool isMobile = !kIsWeb;
void f() {
  if (isMobile) none();
}
''', reports: false);

  Future<void> test_constVariable_chain() => _check('''
const bool onWeb = kIsWeb;
const bool isMobile = !onWeb;
void f() {
  if (isMobile) none();
}
''', reports: false);

  Future<void> test_localFinalVariable() => _check('''
void f() {
  final isMobile = !kIsWeb;
  if (isMobile) none();
}
''', reports: false);

  Future<void> test_finalVariable_opposite() => _check('''
final bool isMobile = kIsWeb;
void f() {
  if (isMobile) none();
}
''', reports: true);

  Future<void> test_nonFinalVariable_reports() => _check('''
bool isMobile = !kIsWeb;
void f() {
  if (isMobile) none();
}
''', reports: true);

  Future<void> test_lateFinal() => _check('''
late final bool isMobile = !kIsWeb;
void f() {
  if (isMobile) none();
}
''', reports: false);

  Future<void> test_lateFinal_noInitializer_reports() => _check('''
late final bool isMobile;
void f() {
  if (isMobile) none();
}
''', reports: true);

  Future<void> test_getter_arrow() => _check('''
bool get isMobile => !kIsWeb;
void f() {
  if (isMobile) none();
}
''', reports: false);

  Future<void> test_getter_block() => _check('''
bool get isMobile {
  return !kIsWeb;
}
void f() {
  if (isMobile) none();
}
''', reports: false);

  Future<void> test_getter_opposite() => _check('''
bool get isMobile => kIsWeb;
void f() {
  if (isMobile) none();
}
''', reports: true);

  Future<void> test_function() => _check('''
bool isMobile() => !kIsWeb;
void f() {
  if (isMobile()) none();
}
''', reports: false);

  Future<void> test_staticGetter() => _check('''
class Env {
  static bool get isMobile => !kIsWeb;
}
void f() {
  if (Env.isMobile) none();
}
''', reports: false);

  Future<void> test_function_withParameter_reports() => _check('''
bool isMobile([bool x = true]) => !kIsWeb;
void f() {
  if (isMobile()) none();
}
''', reports: true);

  Future<void> test_function_twoStatements_reports() => _check('''
bool isMobile() {
  use(0);
  return !kIsWeb;
}
void f() {
  if (isMobile()) none();
}
''', reports: true);

  Future<void> test_fieldInitializerList() => _check('''
class A {
  A() : isMobile = !kIsWeb;
  A.other() : isMobile = !kIsWeb && true;
  final bool isMobile;
  void f() {
    if (isMobile) none();
  }
}
''', reports: false);

  Future<void> test_fieldInitializerList_otherConstructorDiffers() => _check('''
class A {
  A() : isMobile = !kIsWeb;
  A.other() : isMobile = kIsWeb;
  final bool isMobile;
  void f() {
    if (isMobile) none();
  }
}
''', reports: true);

  Future<void> test_fieldInitializerList_fieldFormal_reports() => _check('''
class A {
  A() : isMobile = !kIsWeb;
  A.other(this.isMobile);
  final bool isMobile;
  void f() {
    if (isMobile) none();
  }
}
''', reports: true);

  Future<void> test_helperInOtherLibrary_reports() async {
    newFile('$testPackageLibPath/env.dart', '''
import 'package:flutter/foundation.dart';
bool get isMobile => !kIsWeb;
final bool isMobileFinal = !kIsWeb;
''');
    await _check(
      '''
void f() {
  if (env.isMobile) none();
  if (env.isMobileFinal) none();
}
''',
      reports: true,
      imports: "import 'env.dart' as env;\n",
    );
  }

  Future<void> test_enclosingSupportedOn() => _check('''
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
void f() {
  none();
}
''', reports: false);

  Future<void> test_enclosingSupportedOn_opposite() => _check('''
@SupportedOn({MapboxPlatform.web})
void f() {
  none();
}
''', reports: true);

  Future<void> test_unknownCondition_reports() => _check('''
void f(bool b) {
  if (b) none();
}
''', reports: true);

  Future<void> test_targetPlatformEquals_keepsWeb() => _check('''
void f() {
  if (defaultTargetPlatform == TargetPlatform.android) none();
}
''', reports: true);

  Future<void> test_ifCase_keepsWeb() => _check('''
void f() {
  if (defaultTargetPlatform case TargetPlatform.android) none();
}
''', reports: true);

  Future<void> test_ifCase_booleanPattern_reports() => _check('''
void f() {
  if (kIsWeb case false) none();
}
''', reports: true);

  Future<void> test_while() => _check('''
void f() {
  while (!kIsWeb) {
    none();
  }
}
''', reports: false);

  Future<void> test_while_opposite() => _check('''
void f() {
  while (kIsWeb) {
    none();
  }
}
''', reports: true);

  Future<void> test_for() => _check('''
void f() {
  for (var i = 0; !kIsWeb && i < 1; i++) {
    none();
  }
}
''', reports: false);

  Future<void> test_for_opposite() => _check('''
void f() {
  for (var i = 0; kIsWeb && i < 1; i++) {
    none();
  }
}
''', reports: true);

  Future<void> test_doBody_runsOnce_reports() => _check('''
void f() {
  do {
    none();
  } while (!kIsWeb);
}
''', reports: true);

  Future<void> test_doCondition() => _check('''
void f() {
  do {} while (!kIsWeb && none() == null);
}
''', reports: false);
}

@reflectiveTest
class IosGuardsTest extends _GuardsTest {
  @override
  SdkPlatform get platform => SdkPlatform.ios;

  Future<void> test_targetPlatformEquals() => _check('''
void f() {
  if (defaultTargetPlatform == TargetPlatform.android) none();
}
''', reports: false);

  Future<void> test_targetPlatformEquals_opposite() => _check('''
void f() {
  if (defaultTargetPlatform != TargetPlatform.android) none();
}
''', reports: true);

  Future<void> test_targetPlatformNotEquals() => _check('''
void f() {
  if (defaultTargetPlatform != TargetPlatform.iOS) none();
}
''', reports: false);

  Future<void> test_ifCase() => _check('''
void f() {
  if (defaultTargetPlatform case TargetPlatform.android) none();
}
''', reports: false);

  Future<void> test_ifCase_else() => _check('''
void f() {
  if (defaultTargetPlatform case TargetPlatform.iOS) {
  } else {
    none();
  }
}
''', reports: false);

  Future<void> test_ifCase_opposite() => _check('''
void f() {
  if (defaultTargetPlatform case TargetPlatform.iOS) none();
}
''', reports: true);

  Future<void> test_ifCase_withWhen_elseReports() => _check('''
void f(bool b) {
  if (defaultTargetPlatform case TargetPlatform.iOS when b) {
  } else {
    none();
  }
}
''', reports: true);

  Future<void> test_switchStatement_case() => _check('''
void f() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      none();
    default:
  }
}
''', reports: false);

  Future<void> test_switchStatement_case_opposite() => _check('''
void f() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
    case TargetPlatform.android:
      none();
    default:
  }
}
''', reports: true);

  Future<void> test_switchStatement_default() => _check('''
void f() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS:
      break;
    default:
      none();
  }
}
''', reports: false);

  Future<void> test_switchStatement_default_opposite() => _check('''
void f() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      break;
    default:
      none();
  }
}
''', reports: true);

  Future<void> test_switchStatement_wildcard() => _check('''
void f() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS || TargetPlatform.macOS:
      break;
    case _:
      none();
  }
}
''', reports: false);

  Future<void> test_switchStatement_default_guardedCase_reports() => _check('''
void f(bool b) {
  switch (defaultTargetPlatform) {
    case TargetPlatform.iOS when b:
      break;
    default:
      none();
  }
}
''', reports: true);

  Future<void> test_switchExpression_case() => _check('''
Object? f() => switch (defaultTargetPlatform) {
  TargetPlatform.android => none,
  _ => null,
};
''', reports: false);

  Future<void> test_switchExpression_wildcard() => _check('''
Object? f() => switch (defaultTargetPlatform) {
  TargetPlatform.iOS => null,
  _ => none,
};
''', reports: false);

  Future<void> test_switchExpression_wildcard_opposite() => _check('''
Object? f() => switch (defaultTargetPlatform) {
  TargetPlatform.android => null,
  _ => none,
};
''', reports: true);

  Future<void> test_platformIsAndroid() => _check('''
void f() {
  // ignore: deprecated_member_use
  if (Platform.isAndroid) none();
}
''', reports: false);

  Future<void> test_platformIsAndroid_opposite() => _check('''
void f() {
  // ignore: deprecated_member_use
  if (!Platform.isAndroid) none();
}
''', reports: true);
}

@reflectiveTest
class AndroidGuardsTest extends _GuardsTest {
  @override
  SdkPlatform get platform => SdkPlatform.android;

  Future<void> test_platformIsAndroid_negated() => _check('''
void f() {
  // ignore: deprecated_member_use
  if (!Platform.isAndroid) none();
}
''', reports: false);

  Future<void> test_platformIsAndroid_opposite() => _check('''
void f() {
  // ignore: deprecated_member_use
  if (Platform.isAndroid) none();
}
''', reports: true);

  Future<void> test_switchExpression_wildcard() => _check('''
Object? f() => switch (defaultTargetPlatform) {
  TargetPlatform.android => null,
  _ => none,
};
''', reports: false);

  Future<void> test_targetPlatformEquals_opposite() => _check('''
void f() {
  if (defaultTargetPlatform == TargetPlatform.android) none();
}
''', reports: true);
}
