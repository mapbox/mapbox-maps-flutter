// The settings bag tests cover the deprecated GesturesSettings API.
// ignore_for_file: deprecated_member_use
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter_mobile/mapbox_maps_flutter_mobile.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const suffix = 'test';
  const channel =
      'dev.flutter.pigeon.mapbox_maps_flutter._GesturesSettingsMessenger.getPanEnabled.$suffix';
  const codec = StandardMessageCodec();

  late GesturesController controller;

  void replyWithError(String code) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
          channel,
          (_) async => codec.encodeMessage(<Object?>[code, 'message', null]),
        );
  }

  setUp(() {
    controller = GesturesController(messageChannelSuffix: suffix);
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(channel, null);
  });

  test('converts the unsupported setting code to UnsupportedError', () {
    replyWithError('unsupported_gesture_setting');
    expect(controller.getPanEnabled(), throwsUnsupportedError);
  });

  test('rethrows a PlatformException with another code unchanged', () {
    replyWithError('other_code');
    expect(
      controller.getPanEnabled(),
      throwsA(
        isA<PlatformException>()
            .having((e) => e.code, 'code', 'other_code')
            .having((e) => e.message, 'message', 'message'),
      ),
    );
  });

  test('throws UnsupportedError for a web-only setting', () {
    expect(controller.getZoomScrollZoomEnabled(), throwsUnsupportedError);
    expect(controller.setKeyboardPanEnabled(true), throwsUnsupportedError);
  });

  group('settings bag', () {
    const prefix =
        'dev.flutter.pigeon.mapbox_maps_flutter._GesturesSettingsMessenger';
    const bagCodec = _PanModeCodec();
    const iosUnsupported = {
      'PinchToZoomDecelerationEnabled',
      'ZoomAnimationAmount',
      'RotateDecelerationEnabled',
      'IncreasePinchToZoomThresholdWhenRotating',
      'IncreaseRotateThresholdWhenPinchingToZoom',
    };
    const settings = [
      'PanEnabled',
      'PanDecelerationEnabled',
      'PanMode',
      'PinchToZoomEnabled',
      'DoubleTapToZoomInEnabled',
      'QuickZoomEnabled',
      'DoubleTouchToZoomOutEnabled',
      'PinchToZoomDecelerationEnabled',
      'ZoomAnimationAmount',
      'RotateEnabled',
      'RotateDecelerationEnabled',
      'PitchEnabled',
      'FocalPoint',
      'SimultaneousRotateAndPinchZoomEnabled',
      'PinchPanEnabled',
      'IncreasePinchToZoomThresholdWhenRotating',
      'IncreaseRotateThresholdWhenPinchingToZoom',
    ];
    late List<String> calls;

    String channelFor(String method) => '$prefix.$method.$suffix';

    /// Answers each per-setting call like the iOS host does.
    void mockIosHost() {
      calls = [];
      for (final setting in settings) {
        for (final method in ['get$setting', 'set$setting']) {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMessageHandler(channelFor(method), (_) async {
                calls.add(method);
                if (iosUnsupported.contains(setting)) {
                  return bagCodec.encodeMessage(<Object?>[
                    'unsupported_gesture_setting',
                    '$setting is not supported on iOS.',
                    null,
                  ]);
                }
                final Object? value = switch (method) {
                  'getPanMode' => PanMode.VERTICAL,
                  'getFocalPoint' => null,
                  'getRotateEnabled' => false,
                  _ when method.startsWith('get') => true,
                  _ => null,
                };
                return bagCodec.encodeMessage(<Object?>[value]);
              });
        }
      }
    }

    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      mockIosHost();
    });

    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      for (final setting in settings) {
        for (final method in ['get$setting', 'set$setting']) {
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
              .setMockMessageHandler(channelFor(method), null);
        }
      }
    });

    test(
      'getSettings uses false and 0 for unsupported fields on iOS',
      () async {
        final bag = await controller.getSettings();

        expect(bag.pinchToZoomDecelerationEnabled, isFalse);
        expect(bag.rotateDecelerationEnabled, isFalse);
        expect(bag.increaseRotateThresholdWhenPinchingToZoom, isFalse);
        expect(bag.increasePinchToZoomThresholdWhenRotating, isFalse);
        expect(bag.zoomAnimationAmount, 0);
        expect(bag.scrollMode, PanMode.VERTICAL);
        expect(bag.scrollEnabled, isTrue);
        expect(bag.focalPoint, isNull);
        expect(bag.scrollZoomEnabled, isNull);
        expect(bag.boxZoomEnabled, isNull);
        expect(bag.pitchWithRotateEnabled, isNull);
      },
    );

    test(
      'getSettings reports rotateEnabled for simultaneous rotate on iOS',
      () async {
        final bag = await controller.getSettings();

        expect(bag.simultaneousRotateAndPinchToZoomEnabled, isFalse);
        expect(
          calls,
          isNot(contains('getSimultaneousRotateAndPinchZoomEnabled')),
        );
      },
    );

    test('updateSettings ignores an unsupported field on iOS', () async {
      await controller.updateSettings(
        GesturesSettings(
          zoomAnimationAmount: 2,
          rotateDecelerationEnabled: true,
        ),
      );

      expect(
        calls,
        unorderedEquals([
          'setZoomAnimationAmount',
          'setRotateDecelerationEnabled',
        ]),
      );
    });

    test('updateSettings sends one write per non-null field', () async {
      await controller.updateSettings(
        GesturesSettings(rotateEnabled: false, scrollMode: PanMode.HORIZONTAL),
      );

      expect(calls, unorderedEquals(['setRotateEnabled', 'setPanMode']));
    });
  });
}

/// Encodes [PanMode] like the generated gestures settings codec.
class _PanModeCodec extends StandardMessageCodec {
  const _PanModeCodec();

  @override
  void writeValue(WriteBuffer buffer, Object? value) {
    if (value is PanMode) {
      buffer.putUint8(129);
      writeValue(buffer, value.index);
    } else {
      super.writeValue(buffer, value);
    }
  }
}
