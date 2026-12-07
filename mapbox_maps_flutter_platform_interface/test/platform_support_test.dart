// ignore_for_file: experimental_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';

void main() {
  group('SupportedOn', () {
    test('defaults planned to empty and reason to null', () {
      const annotation = SupportedOn({MapboxPlatform.web});

      expect(annotation.platforms, {MapboxPlatform.web});
      expect(annotation.planned, isEmpty);
      expect(annotation.reason, isNull);
    });

    test('holds all given values', () {
      const annotation = SupportedOn(
        {MapboxPlatform.android, MapboxPlatform.ios},
        planned: {MapboxPlatform.web},
        reason: 'Use flyTo instead.',
      );

      expect(annotation.platforms, {
        MapboxPlatform.android,
        MapboxPlatform.ios,
      });
      expect(annotation.planned, {MapboxPlatform.web});
      expect(annotation.reason, 'Use flyTo instead.');
    });
  });
}
