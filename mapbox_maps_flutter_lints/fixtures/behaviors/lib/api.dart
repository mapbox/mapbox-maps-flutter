// An API with one annotated declaration of each kind. The other files use it.
//
// `@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})` marks a mobile
// API: the plugin reports its uses on web. `@SupportedOn({MapboxPlatform.web})`
// marks a web API: the plugin reports its uses on Android and iOS.
// ignore_for_file: experimental_member_use

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
void mobileFunction() {}

@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
int get mobileGetter => 0;

@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
set mobileSetter(int value) {}

@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
int mobileVariable = 0;

@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
const mobileConstant = 0;

@SupportedOn({MapboxPlatform.web})
void webFunction() {}

@SupportedOn({MapboxPlatform.android})
void androidFunction() {}

/// A class with annotated members of each kind.
class Api {
  Api();

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  Api.named();

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  factory Api.create() => Api();

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  static void staticMethod() {}

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  static int staticField = 0;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  void method() {}

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  int get getter => 0;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  set setter(int value) {}

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  int field = 0;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  int? nullableField;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  Api operator +(Api other) => this;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  Api operator -() => this;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  Api operator ~() => this;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  bool operator <(Api other) => false;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  int operator [](int index) => 0;

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  void operator []=(int index, int value) {}

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  void call() {}

  /// A member without an annotation.
  void unannotated() {}
}

/// An annotated class. Each of its members is a mobile API.
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
class MobileClass {
  MobileClass();

  MobileClass.named();

  static void staticMethod() {}

  void method() {}
}

/// An annotated class with a const constructor.
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
class MobileConstClass {
  const MobileConstClass();
}

class Base {
  void inherited() {}
}

/// An annotated subclass. The members that it inherits keep the annotations
/// of the class that declares them.
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
class MobileSubclass extends Base {
  MobileSubclass();
}

/// A class with an annotated field that a constructor sets.
class Options {
  const Options({this.option, this.other});

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  final int? option;

  final int? other;
}

/// A class with annotated constructors for `super` calls.
class Parent {
  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  Parent();

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  Parent.named();

  Parent.unannotated();
}

enum ApiEnum {
  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  mobile,
  all,
}

/// A class with static constants, like an enum.
class ApiConstants {
  const ApiConstants._();

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  static const mobile = ApiConstants._();

  static const all = ApiConstants._();
}

mixin ApiMixin {
  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  void mixinMethod() {}
}

class UsesMixin with ApiMixin {}

extension ApiExtension on int {
  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  void extensionMethod() {}

  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  int get extensionGetter => 0;
}

extension type ApiId(int value) {
  @SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
  void typeMethod() {}
}

/// A type alias of an annotated class.
typedef MobileAlias = MobileClass;

@SupportedOn(
  {MapboxPlatform.android, MapboxPlatform.ios},
  planned: {MapboxPlatform.web},
)
void plannedOnWeb() {}

@SupportedOn({
  MapboxPlatform.android,
  MapboxPlatform.ios,
}, reason: 'Web has no file system.')
void withReason() {}

/// A class and a member with different annotations. A platform is supported
/// only when both list it.
@SupportedOn({MapboxPlatform.android, MapboxPlatform.ios})
class Merged {
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.web},
    planned: {MapboxPlatform.ios},
    reason: 'The member reason comes first.',
  )
  static void member() {}
}
