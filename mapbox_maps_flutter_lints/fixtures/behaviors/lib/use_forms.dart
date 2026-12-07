// Each form of a use reports.
//
// A line with a diagnostic ends with a comment that names the platforms that
// the plugin reports. `no report` marks a line that must not report. A test
// compares these comments with expected_diagnostics.json.
// ignore_for_file: experimental_member_use, unused_local_variable
// ignore_for_file: unnecessary_statements, unused_element

import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'api.dart';

/// Uses of annotated SDK APIs.
Future<void> sdkApis(MapboxMap map) async {
  await map.pitchBy(10, null); // iOS
  final manager = await map.annotations.createPointAnnotationManager(); // web
  await manager.deleteAll(); // web
  await map.setDebugOptions([
    MapWidgetDebugOptions.terrainWireframe, // iOS
  ]);
  map.gestures.keyboard.gestureEvents.listen((_) {}); // Android, iOS
  const type = InteractionType.longTap; // web
}

/// Top-level declarations.
void topLevel() {
  mobileFunction(); // web
  final tearOff = mobileFunction; // web
  mobileGetter; // web
  mobileSetter = 1; // web
  mobileVariable; // web
  mobileVariable = 1; // web
  mobileVariable += 1; // web
  mobileVariable++; // web
  --mobileVariable; // web
  mobileConstant; // web
  webFunction(); // Android, iOS
  androidFunction(); // iOS, web
}

/// Instance members.
void instanceMembers(Api api, Api? maybe) {
  api.method(); // web
  final tearOff = api.method; // web
  api.getter; // web
  api.setter = 1; // web
  api.field; // web
  api.field = 1; // web
  api.field += 1; // web
  api.field++; // web
  ++api.field; // web
  api.nullableField ??= 1; // web
  maybe?.method(); // web
  maybe!.method(); // web
  api..method(); // web
  'value: ${api.getter}'; // web
  api.unannotated(); // no report
}

/// Operators and the implicit `call` method.
void operators(Api api) {
  api + api; // web
  -api; // web
  ~api; // web
  api < api; // web
  api[0]; // web
  api[0] = 1; // web
  api(); // web
  api.call(); // web
}

/// Constructors and static members.
void constructors() {
  Api.named(); // web
  Api.create(); // web
  final tearOff = Api.named; // web
  Api a = .named(); // web
  Api(); // no report
  Api.staticMethod(); // web
  Api.staticField; // web
  Api.staticField = 1; // web
}

/// Members of an annotated class.
void annotatedClass(MobileClass mobile) {
  MobileClass(); // web
  MobileClass.named(); // web
  MobileClass.new; // web
  const MobileConstClass(); // web
  MobileClass.staticMethod(); // web
  mobile.method(); // web
  MobileAlias(); // web
}

/// A member that an annotated class inherits keeps its own annotations.
void inheritedMembers(MobileSubclass subclass) {
  MobileSubclass(); // web
  subclass.inherited(); // no report
}

/// A named argument reports when it sets an annotated field.
void namedArguments() {
  Options(option: 1); // web
  Options(other: 1); // no report
  const Options(option: 1, other: 2); // web
}

/// Enum values and static constants report when the code passes them on.
void constants() {
  ApiEnum.mobile; // web
  final values = [ApiEnum.all, ApiEnum.mobile]; // web
  print(ApiEnum.mobile); // web
  ApiEnum value = .mobile; // web
  ApiConstants.mobile; // web
  ApiEnum.all; // no report
  ApiConstants.all; // no report
}

/// Members of mixins, extensions and extension types.
void otherDeclarations(UsesMixin mixin, ApiId id) {
  mixin.mixinMethod(); // web
  1.extensionMethod(); // web
  1.extensionGetter; // web
  ApiExtension(1).extensionMethod(); // web
  id.typeMethod(); // web
}

/// `super` and `this` calls to annotated constructors.
class Child extends Parent {
  Child() : super(); // web
  Child.named() : super.named(); // web
  Child.unannotated() : super.unannotated(); // no report
  Child.redirect() : this(); // no report
}

class ImplicitSuper extends Parent {
  ImplicitSuper(); // no report (an implicit `super()` is not detected)
}

/// An annotated function moves the report to its callers.
@SupportedOn({MapboxPlatform.android, MapboxPlatform.web})
Future<void> pitchBy(MapboxMap map) async {
  await map.pitchBy(10, null); // no report
}

Future<void> callsAnnotatedFunction(MapboxMap map) async {
  await pitchBy(map); // iOS
}
