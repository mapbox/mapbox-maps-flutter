// Each platform check that the plugin understands, with the opposite branch.
//
// `mobileFunction` reports on web, `webFunction` on Android and iOS, and
// `androidFunction` on iOS and web.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.
// ignore_for_file: experimental_member_use, unused_local_variable
// ignore_for_file: dead_code, unnecessary_statements, unused_element

import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'api.dart';

void unguarded() {
  mobileFunction(); // web
  webFunction(); // Android, iOS
  androidFunction(); // iOS, web
}

void kIsWebChecks() {
  if (!kIsWeb) {
    mobileFunction(); // no report
    webFunction(); // Android, iOS
  }
  if (kIsWeb) {
    webFunction(); // no report
    mobileFunction(); // web
  } else {
    mobileFunction(); // no report
    webFunction(); // Android, iOS
  }
}

void kIsWasmChecks() {
  if (kIsWasm) {
    webFunction(); // no report
  } else {
    mobileFunction(); // web
  }
}

void targetPlatformChecks() {
  if (defaultTargetPlatform == TargetPlatform.android) {
    androidFunction(); // web
    webFunction(); // Android
  }
  if (defaultTargetPlatform != TargetPlatform.android) {
    androidFunction(); // iOS, web
  } else {
    androidFunction(); // web
  }
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    androidFunction(); // no report
  }
  if (TargetPlatform.iOS == defaultTargetPlatform) {
    mobileFunction(); // web
  }
}

void targetPlatformSwitchStatements() {
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      androidFunction(); // web
    case TargetPlatform.iOS || TargetPlatform.macOS:
      androidFunction(); // iOS, web
    default:
      androidFunction(); // web
  }
  if (kIsWeb) return;
  switch (defaultTargetPlatform) {
    case TargetPlatform.android:
      androidFunction(); // no report
    case _:
      androidFunction(); // iOS
  }
}

void targetPlatformSwitchExpressions() {
  if (kIsWeb) return;
  final value = switch (defaultTargetPlatform) {
    TargetPlatform.android => androidFunction, // no report
    TargetPlatform.iOS => mobileFunction, // no report
    _ => androidFunction, // no report
  };
}

void targetPlatformIfCase() {
  if (kIsWeb) return;
  if (defaultTargetPlatform case TargetPlatform.android) {
    androidFunction(); // no report
  } else {
    androidFunction(); // iOS
  }
}

void dartIoChecks() {
  if (Platform.isAndroid) {
    androidFunction(); // no report
    webFunction(); // Android
  }
  if (Platform.isIOS) {
    androidFunction(); // iOS
  }
  if (!Platform.isAndroid) {
    androidFunction(); // iOS, web
  }
}

void logicalOperators() {
  if (!(kIsWeb)) {
    mobileFunction(); // no report
  }
  if (kIsWeb || Platform.isIOS) {
    webFunction(); // iOS
  }
  if (!kIsWeb && Platform.isAndroid) {
    androidFunction(); // no report
  }
  final value = !kIsWeb && mobileGetter > 0; // no report
  final other = kIsWeb || mobileGetter > 0; // no report
  final opposite = kIsWeb && mobileGetter > 0; // web
}

List<Object> collectionIf() => [
  if (!kIsWeb) mobileGetter, // no report
  if (kIsWeb) mobileGetter, // web
  if (kIsWeb) webFunction else mobileFunction, // no report
  if (!kIsWeb) ...[mobileGetter, mobileGetter], // no report
  for (final i in [1])
    if (!kIsWeb) mobileGetter, // no report
];

void conditionalExpressions() {
  final value = kIsWeb ? 0 : mobileGetter; // no report
  final opposite = kIsWeb ? mobileGetter : 0; // web
}

void loops() {
  while (!kIsWeb) {
    mobileFunction(); // no report
    break;
  }
  for (var i = 0; !kIsWeb && i < 1; i++) {
    mobileFunction(); // no report
  }
}

void earlyExits(List<int> items) {
  for (final item in items) {
    if (kIsWeb) continue;
    mobileFunction(); // no report
  }
  for (final item in items) {
    if (kIsWeb) break;
    mobileFunction(); // no report
  }
  if (kIsWeb) {
    throw UnsupportedError('Mobile only.');
  }
  mobileFunction(); // no report
}

void earlyExitWithElse() {
  if (!kIsWeb) {
    mobileFunction(); // no report
  } else {
    return;
  }
  mobileFunction(); // no report
}

void earlyExitNotAlways(bool flag) {
  if (kIsWeb) {
    if (flag) return;
  }
  mobileFunction(); // web
}

void asserts() {
  assert(!kIsWeb);
  mobileFunction(); // no report
}

void closures() {
  if (kIsWeb) return;
  void local() => mobileFunction(); // no report
  Future<void>.delayed(Duration.zero, () => mobileFunction()); // no report
}

void localVariables() {
  final isMobile = !kIsWeb;
  if (isMobile) {
    mobileFunction(); // no report
  }
  const isWebConstant = kIsWeb;
  if (!isWebConstant) {
    mobileFunction(); // no report
  }
  late final isAndroid = !kIsWeb && Platform.isAndroid;
  if (isAndroid) {
    androidFunction(); // no report
  }
  final chained = isMobile;
  if (chained) {
    mobileFunction(); // no report
  }
}

final topLevelIsMobile = !kIsWeb;
bool get mobileGetterCheck => !kIsWeb;
bool mobileFunctionCheck() => !kIsWeb;
bool mobileBlockCheck() {
  return !kIsWeb;
}

class Checks {
  static final isMobile = !kIsWeb;
  static bool get isMobileGetter => !kIsWeb;
}

void sameLibraryHelpers() {
  if (topLevelIsMobile) {
    mobileFunction(); // no report
  }
  if (mobileGetterCheck) {
    mobileFunction(); // no report
  }
  if (mobileFunctionCheck()) {
    mobileFunction(); // no report
  }
  if (mobileBlockCheck()) {
    mobileFunction(); // no report
  }
  if (Checks.isMobile) {
    mobileFunction(); // no report
  }
  if (Checks.isMobileGetter) {
    mobileFunction(); // no report
  }
}

/// A field that each constructor sets in its initializer list is a guard.
class PlatformState {
  PlatformState() : isMobile = !kIsWeb;
  PlatformState.other() : isMobile = !kIsWeb;

  final bool isMobile;

  void use() {
    if (isMobile) {
      mobileFunction(); // no report
    }
  }
}

/// An enclosing annotation is a guard for its body.
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
void annotatedFunction() {
  mobileFunction(); // no report
  webFunction(); // Android, iOS
}

@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
class AnnotatedClass {
  void member() {
    mobileFunction(); // no report
  }

  late final value = mobileGetter; // no report
}

class AnnotatedMember {
  @SupportedOn({MapboxPlatform.android})
  void member() {
    androidFunction(); // no report
  }
}

/// An annotated SDK call inside a check.
Future<void> sdkCalls(PointAnnotationManager manager) async {
  if (!kIsWeb) {
    await manager.deleteAll(); // no report
  }
  await manager.deleteAll(); // web
}

/// A named argument sets its field only on the platforms that reach a
/// non-null value. A `null` argument leaves the field unset.
void conditionalArguments(bool flag, int value) {
  Options(option: null); // no report
  Options(option: kIsWeb ? null : value); // no report
  Options(option: !kIsWeb ? value : null); // no report
  Options(option: kIsWeb ? value : null); // web
  Options(option: !kIsWeb ? null : value); // web
  Options(option: (!kIsWeb ? (value) : (null))); // no report
  Options(option: kIsWeb ? 1 : value); // web
  Options(option: flag ? value : null); // web (unknown condition)
  Options(option: kIsWeb ? null : (flag ? value : null)); // no report
  Options(option: flag ? null : (kIsWeb ? value : null)); // web
  Options(option: kIsWeb || flag ? null : value); // no report
  Options(option: null as int?); // web (only a null literal counts)
  if (!kIsWeb) Options(option: value); // no report
  if (kIsWeb) Options(option: kIsWeb ? null : value); // no report
  Options(other: flag ? value : null); // no report (unannotated field)
}

/// The same forms with an Android-only field of the SDK.
void conditionalSdkArguments(bool flag) {
  final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  final target = defaultTargetPlatform == TargetPlatform.android;
  MapWidget(textureView: android ? true : null); // no report
  MapWidget(textureView: android ? null : true); // iOS, web
  MapWidget(textureView: target ? true : null); // web
  MapWidget(textureView: kIsWeb ? null : true); // iOS
  MapWidget(textureView: flag ? true : null); // iOS, web
  MapWidget(textureView: null); // no report
}
