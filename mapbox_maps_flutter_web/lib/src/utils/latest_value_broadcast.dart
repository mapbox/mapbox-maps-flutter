import 'dart:async';

/// A broadcast stream that sends its latest value to each new listener.
///
/// A new listener gets the latest value first, then each later value.
class LatestValueBroadcast<T> {
  final _controller = StreamController<T>.broadcast(sync: true);
  T? _latest;
  bool _hasLatest = false;

  /// The stream of values. Each listener starts with the latest value, if
  /// one exists.
  Stream<T> get stream => Stream.multi((listener) {
    if (_hasLatest) listener.add(_latest as T);
    final subscription = _controller.stream.listen(
      listener.add,
      onError: listener.addError,
      onDone: listener.close,
    );
    listener.onCancel = subscription.cancel;
  });

  /// Sends [value] to all listeners and keeps it as the latest value.
  void add(T value) {
    _latest = value;
    _hasLatest = true;
    _controller.add(value);
  }

  /// Removes the latest value. New listeners get only later values.
  void clear() {
    _latest = null;
    _hasLatest = false;
  }

  /// Closes the stream.
  Future<void> close() => _controller.close();
}
