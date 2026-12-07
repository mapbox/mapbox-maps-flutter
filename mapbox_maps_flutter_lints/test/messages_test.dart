import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:mapbox_maps_flutter_lints/src/unsupported_platform_rule.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

import 'support/stub_packages.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(WebMessageTest);
    defineReflectiveTests(AndroidMessageTest);
    defineReflectiveTests(IosMessageTest);
  });
}

/// Analyzes a use of `m`, declared with [annotation], and checks that the
/// one diagnostic has [message].
Future<void> _assertMessage(
  AnalysisRuleTest test,
  String annotation,
  String message,
) async {
  final code =
      '''
${StubPackages.imports}
const isWeb = kIsWeb;

$annotation
void m() {}

void f() { m(); }
''';
  await test.assertDiagnostics(code, [
    test.lint(code.lastIndexOf('m()'), 1, messageContainsAll: [message]),
  ]);
}

@reflectiveTest
class WebMessageTest extends AnalysisRuleTest with StubPackages {
  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.web);
    addStubPackages();
    super.setUp();
  }

  Future<void> test_unsupported() => _assertMessage(
    this,
    '@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})',
    "'m' is not supported on web.",
  );

  Future<void> test_unsupportedWithReason() => _assertMessage(
    this,
    "@SupportedOn({MapboxPlatform.android}, reason: 'Use n instead.')",
    "'m' is not supported on web. Use n instead.",
  );

  Future<void> test_planned() => _assertMessage(
    this,
    '@SupportedOn({MapboxPlatform.android}, planned: {MapboxPlatform.web})',
    "'m' is not yet supported on web.",
  );

  Future<void> test_plannedWithReason_endsWithReason() => _assertMessage(
    this,
    '@SupportedOn({MapboxPlatform.android}, '
        "planned: {MapboxPlatform.web}, reason: 'Use n instead.')",
    "'m' is not yet supported on web. Use n instead.",
  );

  Future<void> test_plannedForOtherPlatform_notYet() => _assertMessage(
    this,
    '@SupportedOn({MapboxPlatform.android}, planned: {MapboxPlatform.ios})',
    "'m' is not supported on web.",
  );
}

@reflectiveTest
class AndroidMessageTest extends AnalysisRuleTest with StubPackages {
  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.android);
    addStubPackages();
    super.setUp();
  }

  Future<void> test_unsupported() => _assertMessage(
    this,
    '@SupportedOn({MapboxPlatform.web})',
    "'m' is not supported on Android.",
  );
}

@reflectiveTest
class IosMessageTest extends AnalysisRuleTest with StubPackages {
  @override
  void setUp() {
    rule = UnsupportedPlatformRule(SdkPlatform.ios);
    addStubPackages();
    super.setUp();
  }

  Future<void> test_planned() => _assertMessage(
    this,
    '@SupportedOn({MapboxPlatform.web}, planned: {MapboxPlatform.ios})',
    "'m' is not yet supported on iOS.",
  );
}
