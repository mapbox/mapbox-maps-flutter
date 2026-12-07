import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:mapbox_maps_flutter_lints/src/unsupported_platform_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/stub_packages.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnsupportedOnWebTest);
    defineReflectiveTests(UnsupportedOnAndroidTest);
  });
}

const _mobile = '@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})';

const _api =
    '''
const isWeb = kIsWeb;
class A {
  A();
  $_mobile
  A.named();
  $_mobile
  A.redirect() : this();
  $_mobile
  factory A.make() => A();
  $_mobile
  static int staticMember = 0;
  $_mobile
  void m() {}
  $_mobile
  int get g => 0;
  $_mobile
  set s(int value) {}
  $_mobile
  int x = 0;
  $_mobile
  int operator +(int other) => 0;
  $_mobile
  int operator -() => 0;
  $_mobile
  int operator [](int index) => 0;
  $_mobile
  void operator []=(int index, int value) {}
}

$_mobile
class Mobile {
  Mobile();
  static int staticMember = 0;
}

class W {
  const W({this.field});
  $_mobile
  final int? field;
}

class K {
  const K._();

  $_mobile
  static const K mobile = K._();
}

enum E {
  $_mobile
  v,
  w,
}

class Base {
  void inherited() {}
}

$_mobile
class Sub extends Base {}

''';

/// Rule tests that apply to each platform rule. The API supports Android
/// and iOS, so only the web rule reports.
@reflectiveTest
class UnsupportedOnWebTest extends AnalysisRuleTest with StubPackages {
  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.web);
    addStubPackages();
    super.setUp();
  }

  /// Checks that [code] gives one diagnostic at each of [at].
  ///
  /// Each entry is `(context, name)`: the diagnostic is at [name] inside the
  /// first [context] of the code that follows the API.
  Future<void> _assertAt(String code, List<(String, String)> at) async {
    final source = '${StubPackages.imports}$_api$code';
    final body = source.indexOf(code);
    await assertDiagnostics(source, [
      for (final (context, name) in at)
        lint(
          source.indexOf(context, body) + context.indexOf(name),
          name.length,
        ),
    ]);
  }

  Future<void> test_methodCall() =>
      _assertAt('void f(A a) { a.m(); }', [('a.m()', 'm')]);

  Future<void> test_tearOff() =>
      _assertAt('void f(A a) { final t = a.m; }', [('a.m', 'm')]);

  Future<void> test_getter() =>
      _assertAt('void f(A a) { a.g; }', [('a.g', 'g')]);

  Future<void> test_setterWrite() =>
      _assertAt('void f(A a) { a.s = 1; }', [('a.s', 's')]);

  Future<void> test_fieldRead() =>
      _assertAt('void f(A a) { a.x; }', [('a.x', 'x')]);

  Future<void> test_fieldWrite() =>
      _assertAt('void f(A a) { a.x = 1; }', [('a.x', 'x')]);

  Future<void> test_compoundAssignment() =>
      _assertAt('void f(A a) { a.x += 1; }', [('a.x', 'x')]);

  Future<void> test_postfixIncrement() =>
      _assertAt('void f(A a) { a.x++; }', [('a.x', 'x')]);

  Future<void> test_binaryOperator() =>
      _assertAt('void f(A a) { a + 1; }', [('a + 1', '+')]);

  Future<void> test_prefixOperator() =>
      _assertAt('void f(A a) { -a; }', [('-a', '-')]);

  Future<void> test_indexRead() =>
      _assertAt('void f(A a) { a[0]; }', [('a[0]', '[0]')]);

  Future<void> test_implicitCall() => _assertAt(
    'class C { $_mobile void call() {} }\nvoid f(C c) { c(); }',
    [('c()', '()')],
  );

  Future<void> test_explicitCall_reportsOnce() => _assertAt(
    'class C { $_mobile void call() {} }\nvoid f(C c) { c.call(); }',
    [('c.call()', 'call')],
  );

  Future<void> test_indexWrite() =>
      _assertAt('void f(A a) { a[0] = 1; }', [('a[0]', '[0]')]);

  Future<void> test_namedConstructor() =>
      _assertAt('void f() { A.named(); }', [('A.named', 'A.named')]);

  Future<void> test_factoryConstructor() =>
      _assertAt('void f() { A.make(); }', [('A.make', 'A.make')]);

  Future<void> test_constructorTearOff() =>
      _assertAt('void f() { final t = A.named; }', [('A.named', 'A.named')]);

  Future<void> test_annotatedClassConstructor() =>
      _assertAt('void f() { Mobile(); }', [('Mobile()', 'Mobile')]);

  Future<void> test_dotShorthandConstructor() =>
      _assertAt('void f() { A a = .named(); }', [('.named', 'named')]);

  Future<void> test_superConstructor() => _assertAt(
    'class C extends A { C() : super.named(); }',
    [('super.named()', 'named')],
  );

  Future<void> test_unnamedSuperConstructor() => _assertAt(
    '''
class C {
  @SupportedOn({MapboxPlatform.android})
  C();
}

class D extends C {
  D() : super();
}
''',
    [('super()', 'super')],
  );

  Future<void> test_unnamedThisConstructor() => _assertAt(
    '''
class C {
  @SupportedOn({MapboxPlatform.android})
  C();
  C.other() : this();
}
''',
    [('this()', 'this')],
  );

  Future<void> test_thisConstructor() => _assertAt(
    '''
class C {
  C();
  @SupportedOn({MapboxPlatform.android})
  C.only();
  C.other() : this.only();
}
''',
    [('this.only()', 'only')],
  );

  Future<void> test_staticMemberOfAnnotatedClass() => _assertAt(
    'void f() { Mobile.staticMember; }',
    [('Mobile.staticMember', 'staticMember')],
  );

  Future<void> test_annotatedStaticMember() => _assertAt(
    'void f() { A.staticMember; }',
    [('A.staticMember', 'staticMember')],
  );

  Future<void> test_enumValue() =>
      _assertAt('void f() { E.v; }', [('E.v', 'v')]);

  Future<void> test_enumValuePassedOn_reports() => _assertAt(
    'void g(E e) {}\nvoid f() { g(E.v); final l = [E.w, E.v]; }',
    [('g(E.v)', 'v'), ('E.w, E.v', 'v')],
  );

  Future<void> test_enumValueInSwitchCase_noReport() => _assertAt(
    'int f(E e) { switch (e) { case E.v: return 1; default: return 0; } }',
    [],
  );

  Future<void> test_enumValueInSwitchExpression_noReport() =>
      _assertAt('int f(E e) => switch (e) { E.v => 1, _ => 0 };', []);

  Future<void> test_enumValueInIfCase_noReport() => _assertAt(
    'bool f(E e) { if (e case E.v || E.w) return true; return false; }',
    [],
  );

  Future<void> test_enumValueInRelationalPattern_noReport() =>
      _assertAt('int f(E e) => switch (e) { == E.v => 1, _ => 0 };', []);

  Future<void> test_enumValueDotShorthandCase_noReport() =>
      _assertAt('int f(E e) => switch (e) { .v => 1, _ => 0 };', []);

  Future<void> test_enumValueCompared_noReport() =>
      _assertAt('bool f(E e) => e == E.v || E.v != e;', []);

  Future<void> test_staticConstantInSwitchCase_noReport() => _assertAt(
    'int f(Object o) { switch (o) { case K.mobile: return 1; default: return 0; } }',
    [],
  );

  Future<void> test_staticConstantCompared_noReport() =>
      _assertAt('bool f(Object o) => o == K.mobile;', []);

  Future<void> test_staticConstantPassedOn_reports() =>
      _assertAt('void f() { print(K.mobile); }', [('K.mobile', 'mobile')]);

  Future<void> test_unannotatedValueComparedToAnnotatedMember_reports() =>
      _assertAt('bool f(A a) => a.g == 1;', [('a.g', 'g')]);

  Future<void> test_namedArgumentOfAnnotatedField() =>
      _assertAt('void f() { W(field: 1); }', [('field: 1', 'field')]);

  Future<void> test_namedArgumentNull_noReport() =>
      _assertAt('void f() { W(field: null); }', []);

  Future<void> test_namedArgumentNullOnUnsupportedPlatform_noReport() =>
      _assertAt('void f(int v) { W(field: isWeb ? null : v); }', []);

  Future<void> test_namedArgumentValueOnUnsupportedPlatform_reports() =>
      _assertAt('void f(int v) { W(field: isWeb ? v : null); }', [
        ('field', 'field'),
      ]);

  Future<void> test_namedArgumentNegatedCheck_noReport() =>
      _assertAt('void f(int v) { W(field: !isWeb ? v : null); }', []);

  Future<void> test_namedArgumentParenthesized_noReport() =>
      _assertAt('void f(int v) { W(field: (isWeb ? (null) : (v))); }', []);

  Future<void> test_namedArgumentNestedNullOnUnsupportedPlatform_noReport() =>
      _assertAt(
        'void f(bool c, int v) { W(field: isWeb ? null : (c ? v : null)); }',
        [],
      );

  Future<void> test_namedArgumentNestedValueOnUnsupportedPlatform_reports() =>
      _assertAt(
        'void f(bool c, int v) { W(field: c ? null : (isWeb ? v : null)); }',
        [('field', 'field')],
      );

  Future<void> test_namedArgumentValueInBothBranches_reportsOnce() => _assertAt(
    'void f(int v) { W(field: isWeb ? 1 : v); }',
    [('field', 'field')],
  );

  Future<void> test_namedArgumentUnknownCondition_reports() => _assertAt(
    'void f(bool c, int v) { W(field: c ? v : null); }',
    [('field', 'field')],
  );

  Future<void> test_namedArgumentTargetPlatformOnly_reports() => _assertAt(
    'void f(int v) { W(field: defaultTargetPlatform == '
    'TargetPlatform.android ? v : null); }',
    [('field', 'field')],
  );

  Future<void> test_namedArgumentWebAndTargetPlatform_noReport() => _assertAt(
    'void f(int v) { W(field: !isWeb && defaultTargetPlatform == '
    'TargetPlatform.android ? v : null); }',
    [],
  );

  Future<void> test_namedArgumentLocalCheck_noReport() => _assertAt(
    'void f(int v) { final web = isWeb; W(field: web ? null : v); }',
    [],
  );

  Future<void> test_namedArgumentInsideGuard_noReport() =>
      _assertAt('void f(int v) { if (!isWeb) W(field: v); }', []);

  Future<void> test_namedArgumentNullCast_reports() =>
      _assertAt('void f() { W(field: null as int?); }', [('field', 'field')]);

  Future<void> test_inheritedMemberOfUnannotatedSupertype() =>
      _assertAt('void f(Sub s) { s.inherited(); }', []);

  Future<void> test_functionReturningAnnotatedType() =>
      _assertAt('external Mobile make();\nvoid f() { make(); }', []);

  Future<void> test_unannotatedMember() =>
      _assertAt('void f(A a) { A(); E.w; W(); }', []);

  Future<void> test_typeAnnotation() =>
      _assertAt('Mobile? f(Mobile? m) => m;', []);

  Future<void> test_isAndAs() =>
      _assertAt('void f(Object o) { o is Mobile; o as Mobile; }', []);

  Future<void> test_extends() => _assertAt('class C extends Mobile {}', []);

  Future<void> test_typeArgument() => _assertAt('void f() { <Mobile>[]; }', []);

  Future<void> test_docReference() =>
      _assertAt('/// See [A.m] and [Mobile].\nvoid f() {}', []);

  Future<void> test_ignoreComment() => _assertAt('''
void f(A a) {
  // ignore: unsupported_on_web
  a.m();
}
''', []);
}

@reflectiveTest
class UnsupportedOnAndroidTest extends AnalysisRuleTest with StubPackages {
  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.android);
    addStubPackages();
    super.setUp();
  }

  Future<void> test_apiSupportedOnAndroid_noDiagnostic() async {
    await assertNoDiagnostics('''
${StubPackages.imports}
const isWeb = kIsWeb;

@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
void m() {}

void f() { m(); }
''');
  }

  Future<void> test_webOnlyApi_reports() async {
    await assertDiagnostics(
      '''
${StubPackages.imports}
const isWeb = kIsWeb;

@SupportedOn({MapboxPlatform.web})
void m() {}

void f() { m(); }
''',
      [lint(StubPackages.imports.length + 83, 1)],
    );
  }
}
