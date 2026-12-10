import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import 'empty_map_widget.dart' as app;
import 'patrol.dart';
import 'utils/drag/drag_map.dart';

const ACCESS_TOKEN = String.fromEnvironment('ACCESS_TOKEN');

/// Registers a test that drags the map with [dragMap].
///
/// A Patrol native swipe on the iOS simulator does not move the map, so these
/// tests are not registered on iOS. A skipped Patrol test can leave a
/// semantics handle open on iOS, which fails the next test.
void patrolDragTest(String description, PatrolTesterCallback callback) {
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) return;
  patrolTest(description, callback);
}

typedef StatusEvent = ({
  ViewportStatus from,
  ViewportStatus to,
  ViewportStatusChangeReason reason,
});

const _longFly = FlyViewportTransition(duration: Duration(seconds: 30));

final _start = CameraViewportState(
  center: Point(coordinates: Position(24.94, 60.17)),
  zoom: 10,
);
final _target = CameraViewportState(
  center: Point(coordinates: Position(-73.98, 40.75)),
  zoom: 12,
);

/// A map with a [ViewportController] that records each status event.
class StatusMap {
  StatusMap(this.tester);

  final WidgetTester tester;
  final controller = ViewportController();
  final options = ValueNotifier(const ViewportOptions());
  final _rebuilds = ValueNotifier(0);
  final List<StatusEvent> events = [];

  List<ViewportStatusChangeReason> get reasons =>
      events.map((e) => e.reason).toList();

  Future<MapboxMap> pump() async {
    final created = Completer<MapboxMap>();
    addTearDown(() async {
      await app.runEmpty(tester);
      await WidgetsBinding.instance.endOfFrame.timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
      controller.dispose();
      options.dispose();
      _rebuilds.dispose();
    });
    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: Listenable.merge([options, _rebuilds]),
          builder: (context, _) => MapWidget(
            key: const ValueKey('statusMap'),
            viewportOptions: options.value,
            styleUri: '',
            viewport: _start,
            viewportController: controller,
            onViewportStatusChanged: (from, to, reason) =>
                events.add((from: from, to: to, reason: reason)),
            onMapCreated: (map) async {
              await map.setStyleJSON(app.testStyleJson);
              created.complete(map);
            },
          ),
        ),
      ),
    );
    final mapboxMap = await app.waitForEvent(
      tester,
      created.future,
      description: () => 'The map was not created',
    );
    await waitForStatus(StateViewportStatus(_start));
    events.clear();
    return mapboxMap;
  }

  /// Rebuilds the [MapWidget] with the same properties, as a parent
  /// `setState` does.
  Future<void> rebuild() async {
    _rebuilds.value++;
    await tester.pump();
  }

  /// Pumps frames until [controller] reports [status].
  Future<void> waitForStatus(ViewportStatus status) => app.waitUntil(
    tester,
    () => controller.status.value == status,
    description:
        'Viewport status is ${controller.status.value}, '
        'expected $status. Events: $events',
  );

  /// Whether the transition already ended. A device with animations off
  /// ends each transition at once, so a test cannot act during it.
  bool skipIfTransitionEnded() {
    if (controller.status.value is TransitionViewportStatus) return false;
    markTestSkipped('The device ended the transition at once.');
    return true;
  }

  /// Pumps frames for [duration] to collect late events.
  Future<void> settle([
    Duration duration = const Duration(milliseconds: 500),
  ]) async {
    final end = DateTime.now().add(duration);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }
}

void main() {
  setUpAll(() => MapboxOptions.setAccessToken(ACCESS_TOKEN));

  patrolTest('a fly transition reports start, then success', ($) async {
    final map = StatusMap($.tester);
    await map.pump();
    const fly = FlyViewportTransition(duration: Duration(milliseconds: 500));

    map.controller.moveTo(_target, transition: fly);
    await map.waitForStatus(StateViewportStatus(_target));
    await map.settle();

    expect(map.events, [
      (
        from: StateViewportStatus(_start),
        to: TransitionViewportStatus(transition: fly, toState: _target),
        reason: ViewportStatusChangeReason.transitionStarted,
      ),
      (
        from: TransitionViewportStatus(transition: fly, toState: _target),
        to: StateViewportStatus(_target),
        reason: ViewportStatusChangeReason.transitionSucceeded,
      ),
    ]);
    expect(map.controller.state, _target);
  });

  patrolDragTest('a drag in a settled state goes idle', ($) async {
    final map = StatusMap($.tester);
    await map.pump();

    await dragMap($);
    await map.waitForStatus(const IdleViewportStatus());
    await map.settle();

    expect(map.events, [
      (
        from: StateViewportStatus(_start),
        to: const IdleViewportStatus(),
        reason: ViewportStatusChangeReason.userInteraction,
      ),
    ]);
  });

  patrolDragTest('a drag during a transition goes idle', ($) async {
    final map = StatusMap($.tester);
    await map.pump();

    map.controller.moveTo(_target, transition: _longFly);
    await map.waitForStatus(
      TransitionViewportStatus(transition: _longFly, toState: _target),
    );
    await map.settle(const Duration(milliseconds: 500));
    if (map.skipIfTransitionEnded()) return;
    await dragMap($);
    await map.waitForStatus(const IdleViewportStatus());
    await map.settle();

    expect(map.reasons, [
      ViewportStatusChangeReason.transitionStarted,
      ViewportStatusChangeReason.userInteraction,
    ]);
  });

  patrolTest('an idle request goes idle once', ($) async {
    final map = StatusMap($.tester);
    await map.pump();

    map.controller.moveTo(const IdleViewportState());
    await map.waitForStatus(const IdleViewportStatus());
    await map.settle();
    expect(map.reasons, [ViewportStatusChangeReason.idleRequested]);

    map.controller.moveTo(const IdleViewportState(), transition: null);
    await map.settle();
    expect(map.reasons, [ViewportStatusChangeReason.idleRequested]);
  });

  patrolTest('a camera animation during a transition fails it', ($) async {
    final map = StatusMap($.tester);
    final mapboxMap = await map.pump();

    map.controller.moveTo(_target, transition: _longFly);
    await map.waitForStatus(
      TransitionViewportStatus(transition: _longFly, toState: _target),
    );
    if (map.skipIfTransitionEnded()) return;
    await mapboxMap.flyTo(
      CameraOptions(zoom: 4),
      MapAnimationOptions(duration: 200),
    );
    await map.waitForStatus(const IdleViewportStatus());
    await map.settle();

    expect(map.events.last, (
      from: TransitionViewportStatus(transition: _longFly, toState: _target),
      to: const IdleViewportStatus(),
      reason: ViewportStatusChangeReason.transitionFailed,
    ));
    expect(map.reasons, [
      ViewportStatusChangeReason.transitionStarted,
      ViewportStatusChangeReason.transitionFailed,
    ]);
  });

  patrolTest('a camera animation in a settled state keeps the status', (
    $,
  ) async {
    final map = StatusMap($.tester);
    final mapboxMap = await map.pump();

    await mapboxMap.flyTo(
      CameraOptions(zoom: 4),
      MapAnimationOptions(duration: 200),
    );
    await map.settle(const Duration(seconds: 1));

    expect(map.events, isEmpty);
    expect(map.controller.status.value, StateViewportStatus(_start));
  });

  patrolDragTest('a drag reaches only the map under the gesture', ($) async {
    final tester = $.tester;
    final top = <StatusEvent>[];
    final bottom = <StatusEvent>[];
    var created = 0;
    addTearDown(() => app.runEmpty(tester));

    Widget statusMap(String key, List<StatusEvent> log) => Expanded(
      child: MapWidget(
        key: ValueKey(key),
        styleUri: '',
        viewport: _start,
        onViewportStatusChanged: (from, to, reason) =>
            log.add((from: from, to: to, reason: reason)),
        onMapCreated: (map) async {
          await map.setStyleJSON(app.testStyleJson);
          created++;
        },
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Column(
          children: [statusMap('top', top), statusMap('bottom', bottom)],
        ),
      ),
    );
    await app.waitUntil(
      tester,
      () => created == 2 && top.isNotEmpty && bottom.isNotEmpty,
      timeout: const Duration(seconds: 30),
      description: 'Both maps did not settle: top=$top, bottom=$bottom',
    );
    top.clear();
    bottom.clear();

    await dragMap($, at: const Offset(0.5, 0.25));
    await app.waitUntil(tester, () => top.isNotEmpty);
    await tester.pump(const Duration(milliseconds: 500));

    expect(top.map((e) => e.reason), [
      ViewportStatusChangeReason.userInteraction,
    ]);
    expect(bottom, isEmpty);
  });

  patrolDragTest('a map disposed after a drag reports nothing and throws '
      'nothing', ($) async {
    final map = StatusMap($.tester);
    await map.pump();

    await dragMap($);
    await app.runEmpty($.tester);
    await map.settle();

    expect($.tester.takeException(), isNull);
    expect(
      map.events.where(
        (e) => e.reason != ViewportStatusChangeReason.userInteraction,
      ),
      isEmpty,
    );
  });

  patrolDragTest(
    'a drag keeps a settled state when gestures do not stop the viewport',
    ($) async {
      final map = StatusMap($.tester);
      map.options.value = const ViewportOptions(
        transitionsToIdleUponUserInteraction: false,
      );
      await map.pump();

      await dragMap($);
      await map.settle(const Duration(seconds: 1));

      expect(map.events, isEmpty);
      expect(map.controller.status.value, StateViewportStatus(_start));
    },
  );

  patrolDragTest(
    'a drag stops the viewport after the option changes back to true',
    ($) async {
      final map = StatusMap($.tester);
      map.options.value = const ViewportOptions(
        transitionsToIdleUponUserInteraction: false,
      );
      await map.pump();

      map.options.value = const ViewportOptions();
      await $.tester.pump();
      await dragMap($);
      await map.waitForStatus(const IdleViewportStatus());
      await map.settle();

      expect(map.reasons, [ViewportStatusChangeReason.userInteraction]);
    },
  );

  patrolDragTest('a second moveTo to an equal state after a drag moves the '
      'camera', ($) async {
    final map = StatusMap($.tester);
    await map.pump();
    map.controller.moveTo(_target);
    await map.waitForStatus(StateViewportStatus(_target));
    await dragMap($);
    await map.waitForStatus(const IdleViewportStatus());
    map.events.clear();

    map.controller.moveTo(_target);
    await map.waitForStatus(StateViewportStatus(_target));

    expect(map.reasons, [
      ViewportStatusChangeReason.transitionStarted,
      ViewportStatusChangeReason.transitionSucceeded,
    ]);
  });

  patrolTest('a parent rebuild does not apply the viewport again', ($) async {
    final map = StatusMap($.tester);
    await map.pump();
    map.controller.moveTo(_target);
    await map.waitForStatus(StateViewportStatus(_target));
    map.controller.moveTo(const IdleViewportState());
    await map.waitForStatus(const IdleViewportStatus());
    map.events.clear();

    await map.rebuild();
    await map.settle();

    expect(map.events, isEmpty);
  });
}
