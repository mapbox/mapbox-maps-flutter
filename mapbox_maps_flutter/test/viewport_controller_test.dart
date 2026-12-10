// The fake platform overrides buildView, whose androidHostingMode parameter
// uses the experimental AndroidPlatformViewHostingMode.
// ignore_for_file: experimental_member_use

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart'
    show MapboxMapsFlutterPlatform, PlatformMapCreatedCallback;

void main() {
  group('status', _statusTests);

  late ViewportController controller;

  setUp(() {
    controller = ViewportController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('initial state', () {
    test('state is null', () {
      expect(controller.state, isNull);
    });

    test('consumeTransition returns null', () {
      expect(controller.consumeTransition(), isNull);
    });

    test('consumeCompletion returns null', () {
      expect(controller.consumeCompletion(), isNull);
    });
  });

  group('moveTo', () {
    test('sets state', () {
      final viewport = CameraViewportState(zoom: 10);
      controller.moveTo(viewport);
      expect(controller.state, viewport);
    });

    test('notifies listeners', () {
      int callCount = 0;
      controller.addListener(() => callCount++);

      controller.moveTo(CameraViewportState(zoom: 10));
      expect(callCount, 1);

      controller.moveTo(CameraViewportState(zoom: 12));
      expect(callCount, 2);
    });

    test('sets transition', () {
      final transition = FlyViewportTransition(duration: Duration(seconds: 2));
      controller.moveTo(CameraViewportState(zoom: 10), transition: transition);
      expect(controller.consumeTransition(), transition);
    });

    test('uses DefaultViewportTransition by default', () {
      controller.moveTo(CameraViewportState(zoom: 10));
      expect(controller.consumeTransition(), isA<DefaultViewportTransition>());
    });

    test('allows null transition for instant jump', () {
      controller.moveTo(CameraViewportState(zoom: 10), transition: null);
      expect(controller.consumeTransition(), isNull);
    });
  });

  group('consumeTransition', () {
    test('returns transition once then null', () {
      final transition = FlyViewportTransition(duration: Duration(seconds: 1));
      controller.moveTo(CameraViewportState(zoom: 10), transition: transition);

      expect(controller.consumeTransition(), transition);
      expect(controller.consumeTransition(), isNull);
    });
  });

  group('consumeCompletion', () {
    test('returns wrapped completion that clears after firing', () {
      controller.moveTo(CameraViewportState(zoom: 10), completion: (_) {});

      final wrapped = controller.consumeCompletion()!;
      wrapped(true);

      // After the wrapped completion fires, it clears the pending state
      expect(controller.consumeCompletion(), isNull);
    });

    test('wrapped completion calls original', () {
      bool? result;
      controller.moveTo(
        CameraViewportState(zoom: 10),
        completion: (r) => result = r,
      );

      final wrapped = controller.consumeCompletion()!;
      wrapped(true);
      expect(result, true);
    });

    test('wrapped completion clears pending state', () {
      controller.moveTo(CameraViewportState(zoom: 10), completion: (_) {});

      final wrapped = controller.consumeCompletion()!;
      wrapped(true);

      // After completion fires, consumeCompletion should return null
      expect(controller.consumeCompletion(), isNull);
    });
  });

  group('cancellation', () {
    test('moveTo cancels previous completion with false', () {
      bool? firstResult;
      controller.moveTo(
        CameraViewportState(zoom: 10),
        completion: (r) => firstResult = r,
      );

      controller.moveTo(CameraViewportState(zoom: 12), completion: (_) {});

      expect(firstResult, false);
    });

    test('completed animation is not cancelled by next moveTo', () {
      final results = <bool>[];
      controller.moveTo(
        CameraViewportState(zoom: 10),
        completion: (r) => results.add(r),
      );

      // Simulate: MapWidget consumes and platform fires completion
      final wrapped = controller.consumeCompletion()!;
      wrapped(true);

      // Next moveTo should not re-cancel the already-completed one
      controller.moveTo(CameraViewportState(zoom: 12), completion: (_) {});

      // First completion was called exactly once with true
      expect(results, [true]);
    });

    test('unconsumed completion is cancelled by next moveTo', () {
      final results = <bool>[];
      controller.moveTo(
        CameraViewportState(zoom: 10),
        completion: (r) => results.add(r),
      );

      // Don't consume — simulates moveTo called before build
      controller.moveTo(CameraViewportState(zoom: 12), completion: (_) {});

      expect(results, [false]);
    });
  });

  group('state updates', () {
    test('each moveTo updates state', () {
      final first = CameraViewportState(zoom: 5);
      final second = OverviewViewportState(
        geometry: Point(coordinates: Position(0, 0)),
      );

      controller.moveTo(first);
      expect(controller.state, first);

      controller.moveTo(second);
      expect(controller.state, second);
    });

    test('state persists after transition is consumed', () {
      final viewport = CameraViewportState(zoom: 10);
      controller.moveTo(viewport);

      controller.consumeTransition();
      controller.consumeCompletion();

      expect(controller.state, viewport);
    });
  });

  group('requestId', () {
    test('is null before the first moveTo', () {
      expect(controller.requestId, isNull);
    });

    test('changes on each moveTo with an equal state', () {
      controller.moveTo(CameraViewportState(zoom: 10));
      final first = controller.requestId;
      controller.moveTo(CameraViewportState(zoom: 10));

      expect(controller.requestId, isNot(first));
    });

    test('differs between controllers that called moveTo equally often', () {
      final other = ViewportController();
      addTearDown(other.dispose);

      controller.moveTo(CameraViewportState(zoom: 10));
      other.moveTo(CameraViewportState(zoom: 10));

      expect(other.requestId, isNot(controller.requestId));
    });
  });
}

base class _StatusPlatform extends MapboxMapsFlutterPlatform {
  ViewportStatusChangedCallback? onViewportStatusChanged;

  /// An event that [buildView] sends while the widget tree builds, as a
  /// platform widget does when it applies a viewport in `didUpdateWidget`.
  (ViewportStatus, ViewportStatus, ViewportStatusChangeReason)? eventInBuild;

  @override
  Widget buildView({
    required String styleUri,
    PlatformMapCreatedCallback? onMapCreated,
    ViewportState? viewport,
    ViewportTransition? viewportTransition,
    void Function(bool)? viewportTransitionCompletion,
    int? viewportRequestId,
    ViewportStatusChangedCallback? onViewportStatusChanged,
    ViewportOptions viewportOptions = const ViewportOptions(),
    void Function(MapEvent)? onMapEvent,
    MapOptions? mapOptions,
    bool? textureView,
    required AndroidPlatformViewHostingMode androidHostingMode,
    Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers,
    bool? isOpaque = true,
  }) {
    this.onViewportStatusChanged = onViewportStatusChanged;
    final event = eventInBuild;
    if (event != null) {
      eventInBuild = null;
      onViewportStatusChanged?.call(event.$1, event.$2, event.$3);
    }
    return const SizedBox();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void _statusTests() {
  const follow = FollowPuckViewportState();
  late _StatusPlatform platform;

  setUp(() {
    platform = _StatusPlatform();
    MapboxMapsFlutterPlatform.instance = platform;
  });

  test('a new controller reports idle', () {
    final controller = ViewportController();
    addTearDown(controller.dispose);
    expect(controller.status.value, const IdleViewportStatus());
  });

  testWidgets('a status event updates the controller status', (tester) async {
    final controller = ViewportController();
    addTearDown(controller.dispose);
    var statusNotifications = 0;
    controller.status.addListener(() => statusNotifications++);

    await tester.pumpWidget(MapWidget(viewportController: controller));
    platform.onViewportStatusChanged!(
      const IdleViewportStatus(),
      const StateViewportStatus(follow),
      ViewportStatusChangeReason.transitionSucceeded,
    );
    await tester.pump();

    expect(controller.status.value, const StateViewportStatus(follow));
    expect(statusNotifications, 1);
  });

  testWidgets('a status event keeps the requested state and does not notify '
      'state listeners', (tester) async {
    final controller = ViewportController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(MapWidget(viewportController: controller));
    controller.moveTo(follow);
    await tester.pump();
    var stateNotifications = 0;
    controller.addListener(() => stateNotifications++);

    platform.onViewportStatusChanged!(
      const StateViewportStatus(follow),
      const IdleViewportStatus(),
      ViewportStatusChangeReason.userInteraction,
    );
    await tester.pump();

    expect(controller.state, follow);
    expect(stateNotifications, 0);
  });

  testWidgets('a map widget without a controller passes the event to the '
      'app callback', (tester) async {
    final received = <Object>[];
    await tester.pumpWidget(
      MapWidget(
        onViewportStatusChanged: (from, to, reason) =>
            received.addAll([from, to, reason]),
      ),
    );

    platform.onViewportStatusChanged!(
      const StateViewportStatus(follow),
      const IdleViewportStatus(),
      ViewportStatusChangeReason.userInteraction,
    );
    await tester.pump();

    expect(received, [
      const StateViewportStatus(follow),
      const IdleViewportStatus(),
      ViewportStatusChangeReason.userInteraction,
    ]);
  });

  testWidgets('an event sent during build reaches a callback that calls '
      'setState', (tester) async {
    final controller = ViewportController();
    addTearDown(controller.dispose);
    final received = <ViewportStatusChangeReason>[];
    platform.eventInBuild = (
      const IdleViewportStatus(),
      const TransitionViewportStatus(
        transition: DefaultViewportTransition(),
        toState: follow,
      ),
      ViewportStatusChangeReason.transitionStarted,
    );

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: StatefulBuilder(
          builder: (context, setState) => Column(
            children: [
              ValueListenableBuilder<ViewportStatus>(
                valueListenable: controller.status,
                builder: (context, status, _) => const SizedBox(),
              ),
              Expanded(
                child: MapWidget(
                  viewportController: controller,
                  onViewportStatusChanged: (from, to, reason) =>
                      setState(() => received.add(reason)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(received, [ViewportStatusChangeReason.transitionStarted]);
    expect(controller.status.value, isA<TransitionViewportStatus>());
  });

  testWidgets('an event after the controller is disposed is ignored', (
    tester,
  ) async {
    final controller = ViewportController();
    await tester.pumpWidget(MapWidget(viewportController: controller));
    controller.dispose();

    platform.onViewportStatusChanged!(
      const IdleViewportStatus(),
      const StateViewportStatus(follow),
      ViewportStatusChangeReason.transitionSucceeded,
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
  });
}
