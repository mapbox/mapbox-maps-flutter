// AndroidPlatformViewHostingMode is @experimental on the platform_interface.
// ignore_for_file: experimental_member_use

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_mobile/mapbox_maps_flutter_mobile.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart'
    hide Size;

void main() {
  group('MapboxMap.fromNativeController', () {
    // Regression test: this map shares its dispose with `MapWidget`, but its
    // native map exists before the Dart object, so it never gets
    // `mapView#onMapCreated`. Dispose must still release the native map, and
    // the suffix belongs to the caller, so it must not go to the registry.
    testWidgets('dispose releases the native map and leaves the suffix to '
        'the caller', (tester) async {
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      // Not a suffix the registry hands out, which starts at 0.
      const suffix = 100;
      final calls = <String>[];
      final channel = MethodChannel('plugins.flutter.io.$suffix');
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        return null;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      MapboxMap.fromNativeController(suffix).dispose();
      await tester.pump();
      expect(calls, ['platform#releaseMethodChannels']);

      // No other map in this file uses the registry, so a map built now
      // would take the caller's suffix if dispose had given it back.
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
        () => messenger.setMockMethodCallHandler(
          SystemChannels.platform_views,
          null,
        ),
      );
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFF000000),
          builder: (context, _) => const MapWidget(
            androidHostingMode: AndroidPlatformViewHostingMode.HC,
          ),
        ),
      );
      expect(suffixes.single, isNot(suffix));
    });
  });
}
