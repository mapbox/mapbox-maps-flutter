// AndroidPlatformViewHostingMode is @experimental on the platform_interface.
// ignore_for_file: experimental_member_use

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_mobile/mapbox_maps_flutter_mobile.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart'
    hide Size;

void main() {
  group('MapWidget.isOpaque assert', () {
    test('throws when isOpaque:false and textureView:false', () {
      expect(
        () => MapWidget(
          isOpaque: false,
          textureView: false,
          androidHostingMode: AndroidPlatformViewHostingMode.HC,
        ),
        throwsAssertionError,
      );
    });

    test('throws when isOpaque:false and textureView is unset', () {
      expect(
        () => MapWidget(
          isOpaque: false,
          androidHostingMode: AndroidPlatformViewHostingMode.HC,
        ),
        throwsAssertionError,
      );
    });

    test('allows isOpaque:false with textureView:true', () {
      expect(
        () => MapWidget(
          isOpaque: false,
          textureView: true,
          androidHostingMode: AndroidPlatformViewHostingMode.HC,
        ),
        returnsNormally,
      );
    });

    test('allows isOpaque:true with textureView:false', () {
      expect(
        () => MapWidget(
          isOpaque: true,
          textureView: false,
          androidHostingMode: AndroidPlatformViewHostingMode.HC,
        ),
        returnsNormally,
      );
    });

    test('defaults to opaque', () {
      expect(
        MapWidget(
          androidHostingMode: AndroidPlatformViewHostingMode.HC,
        ).isOpaque,
        isTrue,
      );
    });
  });

  group('MapWidget platform-view creation timing', () {
    // Regression test: the platform-view-created callback used to read this
    // element's render-object size unguarded. That read throws instead of
    // returning null when the element is mounted but hasn't been through
    // layout yet, and because it happened inside an unawaited async
    // callback, the throw escaped every app-level try/catch as an unhandled
    // error. Reachable on iOS always, and on Android's default HC hosting
    // mode exercised here, since neither gates native-view creation on
    // layout completing first.
    testWidgets('does not crash when the platform view is created before this '
        'element has been laid out', (tester) async {
      final createStarted = Completer<void>();
      final releaseCreate = Completer<void>();

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform_views, (
            call,
          ) async {
            if (call.method == 'create' && !createStarted.isCompleted) {
              createStarted.complete();
              await releaseCreate.future;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              SystemChannels.platform_views,
              (call) async => null,
            ),
      );

      // No need to force defaultTargetPlatform: flutter_test always
      // reports TargetPlatform.android regardless of the host OS.
      //
      // Stops the pipeline right after the build phase, before layout, so
      // the MapWidget's element is mounted but not yet laid out.
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, child) => const MapWidget(
            androidHostingMode: AndroidPlatformViewHostingMode.HC,
          ),
        ),
        phase: EnginePhase.build,
      );

      // The native "create" round trip has started and is held open by
      // our mock handler.
      await createStarted.future;

      // Let it reply now, while this element still hasn't been laid out.
      releaseCreate.complete();
      await tester.idle();

      // A regression here surfaces as an uncaught exception that fails
      // this test, not as a normal assertion failure. Settling afterwards
      // also confirms the widget recovers normally once layout does run.
      await tester.pumpAndSettle();
    });
  });

  group('MapWidget viewport options', () {
    testWidgets('a rebuild before the native map exists keeps the options', (
      tester,
    ) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final codec = const StandardMessageCodec();
      int? suffix;
      messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
        call,
      ) async {
        if (call.method == 'create') {
          final args = call.arguments as Map<Object?, Object?>;
          final params = args['params'] as Uint8List;
          final creation =
              codec.decodeMessage(ByteData.sublistView(params))
                  as Map<Object?, Object?>;
          suffix = creation['channelSuffix'] as int;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          SystemChannels.platform_views,
          null,
        ),
      );

      final rebuild = ValueNotifier(0);
      addTearDown(rebuild.dispose);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, child) => ValueListenableBuilder<int>(
            valueListenable: rebuild,
            builder: (context, _, _) => MapWidget(
              androidHostingMode: AndroidPlatformViewHostingMode.HC,
              viewportOptions: const ViewportOptions(
                transitionsToIdleUponUserInteraction: false,
              ),
            ),
          ),
        ),
      );
      expect(suffix, isNotNull);

      // A parent rebuild before the native map exists.
      rebuild.value++;
      await tester.pump();

      final sent = <bool>[];
      messenger.setMockMessageHandler(
        'dev.flutter.pigeon.mapbox_maps_flutter._ViewportMessenger.'
        'setTransitionsToIdleUponUserInteraction.$suffix',
        (message) async {
          final args = codec.decodeMessage(message) as List<Object?>;
          sent.add(args.single as bool);
          return codec.encodeMessage(<Object?>[]);
        },
      );
      await messenger.handlePlatformMessage(
        'plugins.flutter.io.$suffix',
        const StandardMethodCodec().encodeMethodCall(
          const MethodCall('mapView#onMapCreated'),
        ),
        (_) {},
      );
      await tester.pump();

      expect(sent, [false]);
    });
  });

  group('MapWidget channel suffix reuse', () {
    // Regression test: a disposed map gave its channel suffix back before
    // `platform#releaseMethodChannels` replied, and cleared the method call
    // handler only after the reply. A map built in the meantime took the
    // suffix and lost its handler, so its `onMapCreated` never fired.
    testWidgets('a map built while another map releases its channels gets '
        'its own suffix and onMapCreated', (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final suffixes = _recordMapSuffixes(messenger);

      // The first map is created, so it releases its channels on dispose.
      await tester.pumpWidget(_app(_map()));
      final suffix = suffixes.single;
      await _sendMapCreated(messenger, suffix);

      final release = Completer<void>();
      final channel = MethodChannel('plugins.flutter.io.$suffix');
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method == 'platform#releaseMethodChannels') {
          await release.future;
        }
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      // Dispose the first map and hold its release reply.
      await tester.pumpWidget(_app(const SizedBox()));

      MapboxMap? created;
      await tester.pumpWidget(_app(_map(onMapCreated: (map) => created = map)));
      expect(suffixes.last, isNot(suffix));

      release.complete();
      await tester.pump();

      await _sendMapCreated(messenger, suffixes.last);
      expect(created, isNotNull);
    });

    // Regression test: a map disposed before its native map was created never
    // released it, and its late `mapView#onMapCreated` reached the next map
    // that took the suffix.
    testWidgets('a map disposed before it is created is released when its '
        'native map is created', (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final suffixes = _recordMapSuffixes(messenger);

      await tester.pumpWidget(_app(_map()));
      final suffix = suffixes.single;

      final calls = <String>[];
      final channel = MethodChannel('plugins.flutter.io.$suffix');
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      // Dispose the map before its native map is created.
      await tester.pumpWidget(_app(const SizedBox()));

      MapboxMap? created;
      await tester.pumpWidget(_app(_map(onMapCreated: (map) => created = map)));
      expect(suffixes.last, isNot(suffix));

      // The native map of the disposed map is created late.
      await _sendMapCreated(messenger, suffix);
      await tester.pump();

      expect(calls, ['platform#releaseMethodChannels']);
      expect(created, isNull);
    });
  });
}

Widget _app(Widget child) =>
    WidgetsApp(color: const Color(0xFF000000), builder: (context, _) => child);

MapWidget _map({void Function(MapboxMap)? onMapCreated}) => MapWidget(
  androidHostingMode: AndroidPlatformViewHostingMode.HC,
  onMapCreated: onMapCreated,
);

/// Records the channel suffix of each native map view that is created.
List<int> _recordMapSuffixes(TestDefaultBinaryMessenger messenger) {
  const codec = StandardMessageCodec();
  final suffixes = <int>[];
  messenger.setMockMethodCallHandler(SystemChannels.platform_views, (
    call,
  ) async {
    if (call.method == 'create') {
      final args = call.arguments as Map<Object?, Object?>;
      final params = args['params'] as Uint8List;
      final creation =
          codec.decodeMessage(ByteData.sublistView(params))
              as Map<Object?, Object?>;
      suffixes.add(creation['channelSuffix'] as int);
    }
    return null;
  });
  addTearDown(
    () =>
        messenger.setMockMethodCallHandler(SystemChannels.platform_views, null),
  );
  return suffixes;
}

/// Sends `mapView#onMapCreated` from the native map on [suffix].
Future<void> _sendMapCreated(
  TestDefaultBinaryMessenger messenger,
  int suffix,
) => messenger.handlePlatformMessage(
  'plugins.flutter.io.$suffix',
  const StandardMethodCodec().encodeMethodCall(
    const MethodCall('mapView#onMapCreated'),
  ),
  (_) {},
);
