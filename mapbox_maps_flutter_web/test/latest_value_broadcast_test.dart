import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_web/src/utils/latest_value_broadcast.dart';

void main() {
  late LatestValueBroadcast<int> broadcast;

  setUp(() => broadcast = LatestValueBroadcast<int>());
  tearDown(() => broadcast.close());

  test('a new listener gets the latest value first', () async {
    broadcast.add(1);
    broadcast.add(2);

    final received = <int>[];
    broadcast.stream.listen(received.add);
    await pumpEventQueue();
    broadcast.add(3);
    await pumpEventQueue();

    expect(received, [2, 3]);
  });

  test('a listener gets no value before the first add', () async {
    final received = <int>[];
    broadcast.stream.listen(received.add);
    await pumpEventQueue();

    expect(received, isEmpty);
  });

  test('clear removes the latest value', () async {
    broadcast.add(1);
    broadcast.clear();

    final received = <int>[];
    broadcast.stream.listen(received.add);
    await pumpEventQueue();

    expect(received, isEmpty);
  });

  test('each listener gets each later value once', () async {
    final first = <int>[];
    final second = <int>[];
    broadcast.stream.listen(first.add);
    broadcast.stream.listen(second.add);
    await pumpEventQueue();
    broadcast.add(1);
    await pumpEventQueue();

    expect(first, [1]);
    expect(second, [1]);
  });
}
