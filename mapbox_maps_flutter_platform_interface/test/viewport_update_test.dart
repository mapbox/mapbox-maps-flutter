import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

void main() {
  const follow = FollowPuckViewportState();
  const transition = DefaultViewportTransition();

  bool needsUpdate({int? requestId, int? oldRequestId}) =>
      viewportNeedsUpdate(
        viewport: follow,
        oldViewport: follow,
        transition: transition,
        oldTransition: transition,
        completion: null,
        oldCompletion: null,
        requestId: requestId,
        oldRequestId: oldRequestId,
      );

  test('a new request applies an equal viewport', () {
    expect(needsUpdate(requestId: 2, oldRequestId: 1), isTrue);
  });

  test('a rebuild with the same request does not apply an equal viewport', () {
    expect(needsUpdate(requestId: 1, oldRequestId: 1), isFalse);
  });

  test('a rebuild without requests does not apply an equal viewport', () {
    expect(needsUpdate(), isFalse);
  });

  test('a new request without a viewport applies nothing', () {
    expect(
      viewportNeedsUpdate(
        viewport: null,
        oldViewport: null,
        transition: null,
        oldTransition: null,
        completion: null,
        oldCompletion: null,
        requestId: 2,
        oldRequestId: 1,
      ),
      isFalse,
    );
  });
}
