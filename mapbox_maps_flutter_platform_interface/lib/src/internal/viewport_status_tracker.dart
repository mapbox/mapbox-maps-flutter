import '../public/viewport/viewport_state.dart';
import '../public/viewport/viewport_status.dart';
import '../public/viewport/viewport_transition.dart';

/// Computes the [ViewportStatus] from viewport requests, their replies, and
/// user gestures.
///
/// Each platform feeds the same inputs, so all platforms emit the same
/// sequence of status changes for the same input.
class ViewportStatusTracker {
  /// Creates a tracker with the initial status [IdleViewportStatus].
  ViewportStatusTracker({required this.onStatusChanged});

  /// Receives each status change. The tracker sends no event when the status
  /// does not change.
  final ViewportStatusChangedCallback onStatusChanged;

  ViewportStatus _status = const IdleViewportStatus();
  int _token = 0;
  ViewportState? _pendingState;

  /// The current status.
  ViewportStatus get status => _status;

  /// Records a request to apply [state] with [transition].
  ///
  /// Returns the token to pass to [reply] when the request completes. A newer
  /// request, an idle request, or a gesture makes older tokens stale.
  int apply(ViewportState state, ViewportTransition? transition) {
    final token = ++_token;
    if (state is IdleViewportState) {
      _pendingState = null;
      _update(
        const IdleViewportStatus(),
        ViewportStatusChangeReason.idleRequested,
      );
      return token;
    }
    _pendingState = state;
    if (transition != null) {
      _update(
        TransitionViewportStatus(transition: transition, toState: state),
        ViewportStatusChangeReason.transitionStarted,
      );
    }
    return token;
  }

  /// Records the result of the request that returned [token].
  ///
  /// A stale token has no effect.
  void reply(int token, bool success) {
    final state = _pendingState;
    if (token != _token || state == null) return;
    _pendingState = null;
    if (success) {
      _update(
        StateViewportStatus(state),
        ViewportStatusChangeReason.transitionSucceeded,
      );
    } else {
      _update(
        const IdleViewportStatus(),
        ViewportStatusChangeReason.transitionFailed,
      );
    }
  }

  /// Records a user gesture that stops the active state or transition.
  void userInteraction() {
    _token++;
    _pendingState = null;
    _update(
      const IdleViewportStatus(),
      ViewportStatusChangeReason.userInteraction,
    );
  }

  void _update(ViewportStatus to, ViewportStatusChangeReason reason) {
    final from = _status;
    if (from == to) return;
    _status = to;
    onStatusChanged(from, to, reason);
  }
}
