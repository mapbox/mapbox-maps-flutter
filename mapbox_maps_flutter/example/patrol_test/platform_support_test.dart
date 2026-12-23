// ignore_for_file: experimental_member_use
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:mapbox_maps_flutter_examples/platform.dart'
    show isAndroid, isMobile;

import 'empty_map_widget.dart' as app;
import 'patrol.dart';
import 'platform_support.g.dart';

const _accessToken = String.fromEnvironment('ACCESS_TOKEN');

/// A call of one API on the shared map.
class PlatformSupportCall {
  const PlatformSupportCall(this.invoke, {this.sample = false});

  final FutureOr<Object?> Function(MapboxMap map) invoke;

  /// Whether the test also calls the API on a platform that supports it. Set
  /// it only for a call that does not change the state of the map.
  final bool sample;
}

/// The call table: one call for each API that Android or iOS does not support.
///
/// The key is the qualified name of the API. The table has no platform data.
/// The platforms come from the `@SupportedOn` annotations, through
/// `platform_support.g.dart`. The platform support check of the lints package
/// reads the keys, and fails when an API has no entry.
final platformSupportCalls = <String, PlatformSupportCall>{
  'MapKeyboardGesture.getPanEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.getPanEnabled(),
  ),
  'MapKeyboardGesture.getPitchEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.getPitchEnabled(),
  ),
  'MapKeyboardGesture.getRotateEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.getRotateEnabled(),
  ),
  'MapKeyboardGesture.getZoomEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.getZoomEnabled(),
  ),
  'MapKeyboardGesture.setPanEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.setPanEnabled(true),
  ),
  'MapKeyboardGesture.setPitchEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.setPitchEnabled(true),
  ),
  'MapKeyboardGesture.setRotateEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.setRotateEnabled(true),
  ),
  'MapKeyboardGesture.setZoomEnabled': PlatformSupportCall(
    (map) => map.gestures.keyboard.setZoomEnabled(true),
  ),
  'MapPitchGesture.getSimultaneousRotateEnabled': PlatformSupportCall(
    (map) => map.gestures.pitch.getSimultaneousRotateEnabled(),
  ),
  'MapPitchGesture.setSimultaneousRotateEnabled': PlatformSupportCall(
    (map) => map.gestures.pitch.setSimultaneousRotateEnabled(true),
  ),
  'MapRotateGesture.getDecelerationEnabled': PlatformSupportCall(
    (map) => map.gestures.rotate.getDecelerationEnabled(),
    sample: true,
  ),
  'MapRotateGesture.setDecelerationEnabled': PlatformSupportCall(
    (map) => map.gestures.rotate.setDecelerationEnabled(true),
  ),
  'MapZoomGesture.getBoxZoomEnabled': PlatformSupportCall(
    (map) => map.gestures.zoom.getBoxZoomEnabled(),
  ),
  'MapZoomGesture.getDoubleTapZoomAmount': PlatformSupportCall(
    (map) => map.gestures.zoom.getDoubleTapZoomAmount(),
    sample: true,
  ),
  'MapZoomGesture.getIncreasePinchThresholdWhenRotating': PlatformSupportCall(
    (map) => map.gestures.zoom.getIncreasePinchThresholdWhenRotating(),
    sample: true,
  ),
  'MapZoomGesture.getPinchDecelerationEnabled': PlatformSupportCall(
    (map) => map.gestures.zoom.getPinchDecelerationEnabled(),
    sample: true,
  ),
  'MapZoomGesture.getScrollZoomEnabled': PlatformSupportCall(
    (map) => map.gestures.zoom.getScrollZoomEnabled(),
  ),
  'MapZoomGesture.setBoxZoomEnabled': PlatformSupportCall(
    (map) => map.gestures.zoom.setBoxZoomEnabled(true),
  ),
  'MapZoomGesture.setDoubleTapZoomAmount': PlatformSupportCall(
    (map) => map.gestures.zoom.setDoubleTapZoomAmount(1),
  ),
  'MapZoomGesture.setIncreasePinchThresholdWhenRotating': PlatformSupportCall(
    (map) => map.gestures.zoom.setIncreasePinchThresholdWhenRotating(true),
  ),
  'MapZoomGesture.setPinchDecelerationEnabled': PlatformSupportCall(
    (map) => map.gestures.zoom.setPinchDecelerationEnabled(true),
  ),
  'MapZoomGesture.setScrollZoomEnabled': PlatformSupportCall(
    (map) => map.gestures.zoom.setScrollZoomEnabled(true),
  ),
};

/// Calls the API and returns the error that the call gives, or `null`. The
/// error is also returned when the API throws before it returns a future.
Future<Object?> _errorOf(PlatformSupportCall call, MapboxMap map) async {
  try {
    await call.invoke(map);
    return null;
  } catch (error) {
    return error;
  }
}

// The static platform support check covers web. These tests run on Android
// and iOS only.
void main() {
  setUpAll(() => MapboxOptions.setAccessToken(_accessToken));

  final platform = isAndroid ? 'android' : 'ios';

  patrolTest(
    'An API throws UnsupportedError on a platform that does not support it',
    skip: !isMobile,
    ($) async {
      expect(platformSupportCalls.keys, unorderedEquals(platformSupport.keys));
      final map = await app.pumpMap(tester: $.tester);
      await $.tester.pumpAndSettle();

      // Collect all results first, so that one run reports each wrong API.
      final wrong = <String>[];
      for (final MapEntry(key: name, value: call)
          in platformSupportCalls.entries) {
        if (platformSupport[name]!.contains(platform)) continue;
        final error = await _errorOf(call, map);
        if (error is! UnsupportedError) {
          wrong.add('$name: ${error ?? 'no error'}');
        }
      }
      expect(wrong, isEmpty, reason: 'APIs without UnsupportedError');
    },
  );

  patrolTest(
    'An API does not throw on a platform that supports it',
    skip: !isMobile,
    ($) async {
      final map = await app.pumpMap(tester: $.tester);
      await $.tester.pumpAndSettle();

      final wrong = <String>[];
      for (final MapEntry(key: name, value: call)
          in platformSupportCalls.entries) {
        if (!call.sample || !platformSupport[name]!.contains(platform)) {
          continue;
        }
        final error = await _errorOf(call, map);
        if (error != null) wrong.add('$name: $error');
      }
      expect(wrong, isEmpty, reason: 'APIs that throw');
    },
  );
}
