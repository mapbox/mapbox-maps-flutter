import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';

void main() {
  test('a gesture stops the viewport by default', () {
    expect(const ViewportOptions().transitionsToIdleUponUserInteraction, true);
  });

  test('options with equal values are equal', () {
    expect(
      const ViewportOptions(transitionsToIdleUponUserInteraction: false),
      const ViewportOptions(transitionsToIdleUponUserInteraction: false),
    );
    expect(
      const ViewportOptions(transitionsToIdleUponUserInteraction: false)
          .hashCode,
      const ViewportOptions(transitionsToIdleUponUserInteraction: false)
          .hashCode,
    );
    expect(
      const ViewportOptions(),
      isNot(const ViewportOptions(transitionsToIdleUponUserInteraction: false)),
    );
  });
}
