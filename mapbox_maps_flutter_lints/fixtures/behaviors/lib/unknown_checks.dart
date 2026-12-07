// Platform checks that the plugin does not understand. The use still reports.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.
// ignore_for_file: experimental_member_use, unused_local_variable

import 'package:flutter/foundation.dart';

import 'api.dart';
import 'other_library_checks.dart';

/// A check from a different library.
void otherLibrary() {
  if (isMobileInOtherLibrary) {
    mobileFunction(); // web
  }
}

/// A variable that is not `final`.
void notFinal() {
  var isMobile = !kIsWeb;
  if (isMobile) {
    mobileFunction(); // web
  }
}

/// An instance getter or method. A subclass can override it.
class Checks {
  bool get isMobile => !kIsWeb;
  bool isMobileMethod() => !kIsWeb;

  void use() {
    if (isMobile) {
      mobileFunction(); // web
    }
    if (isMobileMethod()) {
      mobileFunction(); // web
    }
  }
}

/// A function with a parameter, or with more than one statement.
bool isMobileWith(int unused) => !kIsWeb;
bool isMobileBlock() {
  final value = !kIsWeb;
  return value;
}

void helpers() {
  if (isMobileWith(0)) {
    mobileFunction(); // web
  }
  if (isMobileBlock()) {
    mobileFunction(); // web
  }
}

/// A `when` clause can fail, so the cases after it keep all platforms.
void whenClause(bool flag) {
  if (kIsWeb) return;
  switch (defaultTargetPlatform) {
    case TargetPlatform.android when flag:
      androidFunction(); // no report
    default:
      androidFunction(); // iOS
  }
  if (defaultTargetPlatform case TargetPlatform.android when flag) {
    androidFunction(); // no report
  } else {
    androidFunction(); // iOS
  }
}

/// The body of a `do` loop runs once before the condition.
void doLoop() {
  do {
    mobileFunction(); // web
  } while (!kIsWeb);
}

/// A condition that is not a platform check.
void otherCondition(bool flag) {
  if (flag) {
    mobileFunction(); // web
  }
}
