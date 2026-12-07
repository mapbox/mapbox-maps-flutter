import 'dart:io';

import 'package:mapbox_maps_flutter_lints/src/platform.dart';
import 'package:test/test.dart';

void main() {
  test('SdkPlatform names match the MapboxPlatform values of the SDK', () {
    final source = File(
      '../mapbox_maps_flutter_platform_interface/lib/src/public/'
      'platform_support.dart',
    ).readAsStringSync();
    final body = RegExp(
      r'enum MapboxPlatform \{([^}]*)\}',
    ).firstMatch(source)!.group(1)!;
    final sdkNames = RegExp(
      r'^\s*(\w+),?\s*$',
      multiLine: true,
    ).allMatches(body).map((match) => match.group(1)).toList();

    expect(SdkPlatform.values.map((p) => p.name), sdkNames);
  });
}
