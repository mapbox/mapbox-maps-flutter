import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

typedef _Event = (
  ViewportStatus from,
  ViewportStatus to,
  ViewportStatusChangeReason reason,
);

void main() {
  late List<_Event> events;
  late ViewportStatusTracker tracker;

  const follow = FollowPuckViewportState(zoom: 15);
  const camera = CameraViewportState(zoom: 3);
  const fly = FlyViewportTransition(duration: Duration(seconds: 1));

  setUp(() {
    events = [];
    tracker = ViewportStatusTracker(
      onStatusChanged: (from, to, reason) => events.add((from, to, reason)),
    );
  });

  test('starts idle without an initial event', () {
    expect(tracker.status, const IdleViewportStatus());
    expect(events, isEmpty);
  });

  test('a state applied with a transition starts the transition', () {
    tracker.apply(follow, fly);

    expect(events, [
      (
        const IdleViewportStatus(),
        const TransitionViewportStatus(transition: fly, toState: follow),
        ViewportStatusChangeReason.transitionStarted,
      ),
    ]);
  });

  test('a successful reply settles in the target state', () {
    final token = tracker.apply(follow, fly);
    tracker.reply(token, true);

    expect(events.last, (
      const TransitionViewportStatus(transition: fly, toState: follow),
      const StateViewportStatus(follow),
      ViewportStatusChangeReason.transitionSucceeded,
    ));
    expect(tracker.status, const StateViewportStatus(follow));
  });

  test('a state applied without a transition changes on the reply only', () {
    final token = tracker.apply(camera, null);
    expect(events, isEmpty);

    tracker.reply(token, true);
    expect(events, [
      (
        const IdleViewportStatus(),
        const StateViewportStatus(camera),
        ViewportStatusChangeReason.transitionSucceeded,
      ),
    ]);
  });

  test('a failed reply of the current apply goes idle', () {
    final token = tracker.apply(follow, fly);
    tracker.reply(token, false);

    expect(events.last, (
      const TransitionViewportStatus(transition: fly, toState: follow),
      const IdleViewportStatus(),
      ViewportStatusChangeReason.transitionFailed,
    ));
  });

  test('a failed reply of a replaced apply emits nothing', () {
    final first = tracker.apply(follow, fly);
    final second = tracker.apply(camera, fly);
    events.clear();

    tracker.reply(first, false);
    expect(events, isEmpty);
    expect(
      tracker.status,
      const TransitionViewportStatus(transition: fly, toState: camera),
    );

    tracker.reply(second, true);
    expect(events.single.$3, ViewportStatusChangeReason.transitionSucceeded);
  });

  test('a gesture in a state goes idle with userInteraction', () {
    tracker.reply(tracker.apply(follow, fly), true);
    events.clear();

    tracker.userInteraction();

    expect(events, [
      (
        const StateViewportStatus(follow),
        const IdleViewportStatus(),
        ViewportStatusChangeReason.userInteraction,
      ),
    ]);
  });

  test('a gesture in a transition goes idle, and its failed reply is '
      'ignored', () {
    final token = tracker.apply(follow, fly);
    events.clear();

    tracker.userInteraction();
    tracker.reply(token, false);

    expect(events, [
      (
        const TransitionViewportStatus(transition: fly, toState: follow),
        const IdleViewportStatus(),
        ViewportStatusChangeReason.userInteraction,
      ),
    ]);
  });

  test('an idle request in a state goes idle with idleRequested', () {
    tracker.reply(tracker.apply(follow, fly), true);
    events.clear();

    tracker.apply(const IdleViewportState(), null);

    expect(events.single.$2, const IdleViewportStatus());
    expect(events.single.$3, ViewportStatusChangeReason.idleRequested);
  });

  test('an idle request cancels the reply of the running transition', () {
    final token = tracker.apply(follow, fly);
    tracker.apply(const IdleViewportState(), fly);
    events.clear();

    tracker.reply(token, true);
    expect(events, isEmpty);
    expect(tracker.status, const IdleViewportStatus());
  });

  test('idle inputs in idle emit nothing', () {
    tracker.apply(const IdleViewportState(), null);
    tracker.userInteraction();

    expect(events, isEmpty);
  });

  test('a successful reply to an equal settled state emits nothing', () {
    tracker.reply(tracker.apply(camera, null), true);
    events.clear();

    tracker.reply(tracker.apply(camera, null), true);
    expect(events, isEmpty);
  });

  test('a new transition replaces the running transition', () {
    tracker.apply(follow, fly);
    events.clear();

    tracker.apply(camera, fly);
    expect(events, [
      (
        const TransitionViewportStatus(transition: fly, toState: follow),
        const TransitionViewportStatus(transition: fly, toState: camera),
        ViewportStatusChangeReason.transitionStarted,
      ),
    ]);
  });

  test('a successful reply of a replaced apply emits nothing', () {
    final first = tracker.apply(follow, fly);
    final second = tracker.apply(camera, fly);
    events.clear();

    tracker.reply(first, true);
    expect(events, isEmpty);

    tracker.reply(second, true);
    expect(tracker.status, const StateViewportStatus(camera));
  });

  test('a successful reply after a gesture emits nothing', () {
    final token = tracker.apply(follow, fly);
    tracker.userInteraction();
    events.clear();

    tracker.reply(token, true);
    expect(events, isEmpty);
    expect(tracker.status, const IdleViewportStatus());
  });

  test('a second reply to the same apply emits nothing', () {
    final token = tracker.apply(follow, fly);
    tracker.reply(token, true);
    events.clear();

    tracker.reply(token, false);
    expect(events, isEmpty);
    expect(tracker.status, const StateViewportStatus(follow));
  });

  test('a failed reply of an apply without a transition goes idle', () {
    tracker.reply(tracker.apply(camera, null), true);
    events.clear();

    tracker.reply(tracker.apply(follow, null), false);
    expect(events, [
      (
        const StateViewportStatus(camera),
        const IdleViewportStatus(),
        ViewportStatusChangeReason.transitionFailed,
      ),
    ]);
  });

  test('status values compare by value', () {
    expect(
      const StateViewportStatus(CameraViewportState(zoom: 1)),
      const StateViewportStatus(CameraViewportState(zoom: 1)),
    );
    expect(
      const TransitionViewportStatus(transition: fly, toState: follow),
      isNot(const TransitionViewportStatus(transition: fly, toState: camera)),
    );
  });
}
