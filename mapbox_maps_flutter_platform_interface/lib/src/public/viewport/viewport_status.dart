import 'package:meta/meta.dart';

import 'viewport_state.dart';
import 'viewport_transition.dart';

/// The current status of the viewport.
///
/// The viewport is idle, runs a transition to a [ViewportState], or keeps the
/// camera in a [ViewportState].
///
/// See also:
/// - [IdleViewportStatus]
/// - [StateViewportStatus]
/// - [TransitionViewportStatus]
@immutable
sealed class ViewportStatus {
  /// Creates a [ViewportStatus].
  const ViewportStatus();
}

/// The viewport does not control the camera.
final class IdleViewportStatus extends ViewportStatus {
  /// Creates an [IdleViewportStatus].
  const IdleViewportStatus();

  @override
  bool operator ==(Object other) => other is IdleViewportStatus;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'IdleViewportStatus()';
}

/// The viewport keeps the camera in [state].
final class StateViewportStatus extends ViewportStatus {
  /// The state that controls the camera.
  final ViewportState state;

  /// Creates a [StateViewportStatus] for [state].
  const StateViewportStatus(this.state);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StateViewportStatus && state == other.state;

  @override
  int get hashCode => state.hashCode;

  @override
  String toString() => 'StateViewportStatus($state)';
}

/// The viewport runs [transition] to [toState].
final class TransitionViewportStatus extends ViewportStatus {
  /// The transition that moves the camera.
  final ViewportTransition transition;

  /// The state that controls the camera when [transition] completes.
  final ViewportState toState;

  /// Creates a [TransitionViewportStatus].
  const TransitionViewportStatus({
    required this.transition,
    required this.toState,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransitionViewportStatus &&
          transition == other.transition &&
          toState == other.toState;

  @override
  int get hashCode => Object.hash(transition, toState);

  @override
  String toString() =>
      'TransitionViewportStatus(transition: $transition, toState: $toState)';
}

/// The cause of a [ViewportStatus] change.
enum ViewportStatusChangeReason {
  /// The app requested [IdleViewportState].
  idleRequested,

  /// A transition to a new state started.
  transitionStarted,

  /// A transition completed, and its target state controls the camera.
  transitionSucceeded,

  /// A transition stopped before it completed, for example because a camera
  /// animation started.
  transitionFailed,

  /// A user gesture stopped the state or the transition.
  userInteraction,
}

/// Signature of a callback that receives a [ViewportStatus] change.
typedef ViewportStatusChangedCallback =
    void Function(
      ViewportStatus from,
      ViewportStatus to,
      ViewportStatusChangeReason reason,
    );

/// Options that change how the viewport reacts to the user.
@immutable
final class ViewportOptions {
  /// Whether a user gesture stops the active viewport state or transition.
  ///
  /// When `true`, a gesture makes the viewport idle and reports
  /// [ViewportStatusChangeReason.userInteraction]. When `false`, the state
  /// keeps control of the camera, for example [FollowPuckViewportState] moves
  /// the camera back to the puck after a drag.
  ///
  /// Defaults to `true`.
  final bool transitionsToIdleUponUserInteraction;

  /// Creates [ViewportOptions].
  const ViewportOptions({this.transitionsToIdleUponUserInteraction = true});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ViewportOptions &&
          transitionsToIdleUponUserInteraction ==
              other.transitionsToIdleUponUserInteraction;

  @override
  int get hashCode => transitionsToIdleUponUserInteraction.hashCode;
}
