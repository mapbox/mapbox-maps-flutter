// ignore_for_file: experimental_member_use, invalid_use_of_visible_for_testing_member
// The bag tests below cover the deprecated GesturesSettings API.
// ignore_for_file: deprecated_member_use
import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:mapbox_maps_flutter_examples/platform.dart'
    show isAndroid, isIOS, isMobile, isWeb;
import 'patrol.dart';
import 'empty_map_widget.dart' as app;

const ACCESS_TOKEN = String.fromEnvironment('ACCESS_TOKEN');

void main() {
  setUpAll(() => MapboxOptions.setAccessToken(ACCESS_TOKEN));

  patrolTest('Gestures settings', ($) async {
    final tester = $.tester;
    final mapboxMap = await app.pumpMap(tester: $.tester);
    await tester.pumpAndSettle();
    final gestures = mapboxMap.gestures;
    var settings = GesturesSettings(
      rotateEnabled: false,
      pinchToZoomEnabled: true,
      scrollEnabled: false,
      simultaneousRotateAndPinchToZoomEnabled: false,
      pitchEnabled: true,
      scrollMode: PanMode.HORIZONTAL,
      doubleTapToZoomInEnabled: false,
      doubleTouchToZoomOutEnabled: true,
      quickZoomEnabled: true,
      focalPoint: ScreenCoordinate(x: 10, y: 10),
      pinchToZoomDecelerationEnabled: false,
      rotateDecelerationEnabled: true,
      scrollDecelerationEnabled: false,
      increaseRotateThresholdWhenPinchingToZoom: true,
      increasePinchToZoomThresholdWhenRotating: true,
      zoomAnimationAmount: 42,
      pinchPanEnabled: true,
      scrollZoomEnabled: false,
      boxZoomEnabled: true,
      pitchWithRotateEnabled: false,
    );

    await gestures.updateSettings(settings);
    final updatedSettings = await gestures.getSettings();

    // Supported platforms: mobile, web.
    expect(updatedSettings.rotateEnabled, settings.rotateEnabled);
    expect(updatedSettings.pinchToZoomEnabled, settings.pinchToZoomEnabled);
    expect(updatedSettings.scrollEnabled, settings.scrollEnabled);
    expect(updatedSettings.pitchEnabled, settings.pitchEnabled);
    expect(
      updatedSettings.doubleTapToZoomInEnabled,
      settings.doubleTapToZoomInEnabled,
    );

    if (isWeb) {
      expect(updatedSettings.scrollZoomEnabled, settings.scrollZoomEnabled);
      expect(updatedSettings.boxZoomEnabled, settings.boxZoomEnabled);
      expect(
        updatedSettings.pitchWithRotateEnabled,
        settings.pitchWithRotateEnabled,
      );

      expect(updatedSettings.pinchToZoomEnabled, true);
      expect(updatedSettings.scrollZoomEnabled, false);
      expect(updatedSettings.pitchEnabled, true);
      expect(updatedSettings.pitchWithRotateEnabled, false);
    }

    if (isMobile) {
      // Supported platforms: mobile.
      expect(
        updatedSettings.simultaneousRotateAndPinchToZoomEnabled,
        settings.simultaneousRotateAndPinchToZoomEnabled,
      );
      expect(updatedSettings.scrollMode, settings.scrollMode);
      expect(
        updatedSettings.doubleTouchToZoomOutEnabled,
        settings.doubleTouchToZoomOutEnabled,
      );
      expect(updatedSettings.quickZoomEnabled, settings.quickZoomEnabled);
      expect(updatedSettings.focalPoint?.x, settings.focalPoint?.x);
      expect(updatedSettings.focalPoint?.y, settings.focalPoint?.y);
      expect(updatedSettings.pinchPanEnabled, settings.pinchPanEnabled);

      if (isAndroid) {
        expect(
          updatedSettings.increaseRotateThresholdWhenPinchingToZoom,
          settings.increaseRotateThresholdWhenPinchingToZoom,
        );
        expect(
          updatedSettings.increasePinchToZoomThresholdWhenRotating,
          settings.increasePinchToZoomThresholdWhenRotating,
        );
        expect(
          updatedSettings.pinchToZoomDecelerationEnabled,
          settings.pinchToZoomDecelerationEnabled,
        );
        expect(
          updatedSettings.rotateDecelerationEnabled,
          settings.rotateDecelerationEnabled,
        );
        expect(
          updatedSettings.scrollDecelerationEnabled,
          settings.scrollDecelerationEnabled,
        );
        expect(
          updatedSettings.zoomAnimationAmount,
          settings.zoomAnimationAmount,
        );
      }
    }
  });

  patrolTest('Gestures settings scrollMode round trip', skip: !isMobile, (
    $,
  ) async {
    final mapboxMap = await app.pumpMap(tester: $.tester);
    await $.tester.pumpAndSettle();
    final gestures = mapboxMap.gestures;

    await gestures.updateSettings(
      GesturesSettings(scrollMode: PanMode.VERTICAL),
    );
    final updated = await gestures.getSettings();

    expect(updated.scrollMode, PanMode.VERTICAL);
  });

  patrolTest(
    'Gestures settings partial update preserves other fields',
    skip: !isMobile,
    ($) async {
      final tester = $.tester;
      final mapboxMap = await app.pumpMap(tester: $.tester);
      await tester.pumpAndSettle();
      final gestures = mapboxMap.gestures;

      await gestures.updateSettings(
        GesturesSettings(
          rotateEnabled: false,
          scrollDecelerationEnabled: false,
        ),
      );
      final baseline = await gestures.getSettings();
      expect(baseline.rotateEnabled, false);
      expect(baseline.scrollDecelerationEnabled, false);

      await gestures.updateSettings(
        GesturesSettings(scrollDecelerationEnabled: true),
      );
      final updated = await gestures.getSettings();

      expect(updated.scrollDecelerationEnabled, true);
      expect(
        updated.rotateEnabled,
        baseline.rotateEnabled,
        reason:
            'A partial update only sets scrollDecelerationEnabled and must not reset rotateEnabled back to its default value.',
      );
    },
  );

  patrolTest('Gesture settings support matrix', ($) async {
    final mapboxMap = await app.pumpMap(tester: $.tester);
    await $.tester.pumpAndSettle();
    final gestures = mapboxMap.gestures;

    const all = {_Platform.android, _Platform.iOS, _Platform.web};
    const mobile = {_Platform.android, _Platform.iOS};
    const android = {_Platform.android};
    const web = {_Platform.web};

    final settings = <_Setting>[
      _Setting.toggle(
        'pan.enabled',
        all,
        gestures.pan.getEnabled,
        gestures.pan.setEnabled,
      ),
      _Setting.toggle(
        'pan.decelerationEnabled',
        all,
        gestures.pan.getDecelerationEnabled,
        gestures.pan.setDecelerationEnabled,
      ),
      _Setting<PanMode>(
        'pan.mode',
        mobile,
        gestures.pan.getMode,
        gestures.pan.setMode,
        (value) =>
            value == PanMode.VERTICAL ? PanMode.HORIZONTAL : PanMode.VERTICAL,
      ),
      _Setting.toggle(
        'zoom.pinchEnabled',
        all,
        gestures.zoom.getPinchEnabled,
        gestures.zoom.setPinchEnabled,
      ),
      _Setting.toggle(
        'zoom.doubleTapToZoomInEnabled',
        all,
        gestures.zoom.getDoubleTapToZoomInEnabled,
        gestures.zoom.setDoubleTapToZoomInEnabled,
      ),
      _Setting.toggle(
        'zoom.quickZoomEnabled',
        all,
        gestures.zoom.getQuickZoomEnabled,
        gestures.zoom.setQuickZoomEnabled,
      ),
      _Setting.toggle(
        'zoom.doubleTapToZoomOutEnabled',
        mobile,
        gestures.zoom.getDoubleTapToZoomOutEnabled,
        gestures.zoom.setDoubleTapToZoomOutEnabled,
      ),
      _Setting.toggle(
        'zoom.scrollZoomEnabled',
        web,
        gestures.zoom.getScrollZoomEnabled,
        gestures.zoom.setScrollZoomEnabled,
      ),
      _Setting.toggle(
        'zoom.boxZoomEnabled',
        web,
        gestures.zoom.getBoxZoomEnabled,
        gestures.zoom.setBoxZoomEnabled,
      ),
      _Setting.toggle(
        'zoom.pinchDecelerationEnabled',
        android,
        gestures.zoom.getPinchDecelerationEnabled,
        gestures.zoom.setPinchDecelerationEnabled,
      ),
      _Setting<double>(
        'zoom.doubleTapZoomAmount',
        android,
        gestures.zoom.getDoubleTapZoomAmount,
        gestures.zoom.setDoubleTapZoomAmount,
        (value) => value + 1,
      ),
      _Setting.toggle(
        'rotate.enabled',
        all,
        gestures.rotate.getEnabled,
        gestures.rotate.setEnabled,
      ),
      _Setting.toggle(
        'rotate.decelerationEnabled',
        android,
        gestures.rotate.getDecelerationEnabled,
        gestures.rotate.setDecelerationEnabled,
      ),
      _Setting.toggle(
        'pitch.enabled',
        all,
        gestures.pitch.getEnabled,
        gestures.pitch.setEnabled,
      ),
      _Setting.toggle(
        'keyboard.panEnabled',
        web,
        gestures.keyboard.getPanEnabled,
        gestures.keyboard.setPanEnabled,
      ),
      _Setting.toggle(
        'keyboard.zoomEnabled',
        web,
        gestures.keyboard.getZoomEnabled,
        gestures.keyboard.setZoomEnabled,
      ),
      _Setting.toggle(
        'keyboard.rotateEnabled',
        web,
        gestures.keyboard.getRotateEnabled,
        gestures.keyboard.setRotateEnabled,
      ),
      _Setting.toggle(
        'keyboard.pitchEnabled',
        web,
        gestures.keyboard.getPitchEnabled,
        gestures.keyboard.setPitchEnabled,
      ),
      _Setting<ScreenCoordinate?>(
        'zoom.focalPoint',
        mobile,
        gestures.zoom.getFocalPoint,
        gestures.zoom.setFocalPoint,
        (value) => value?.x == 10
            ? ScreenCoordinate(x: 20, y: 30)
            : ScreenCoordinate(x: 10, y: 15),
        encode: (value) => value == null ? null : [value.x, value.y],
      ),
      _Setting.toggle(
        'rotate.simultaneousPinchZoomEnabled',
        mobile,
        gestures.rotate.getSimultaneousPinchZoomEnabled,
        gestures.rotate.setSimultaneousPinchZoomEnabled,
      ),
      _Setting.toggle(
        'zoom.simultaneousPanEnabled',
        mobile,
        gestures.zoom.getSimultaneousPanEnabled,
        gestures.zoom.setSimultaneousPanEnabled,
      ),
      _Setting.toggle(
        'pitch.simultaneousRotateEnabled',
        web,
        gestures.pitch.getSimultaneousRotateEnabled,
        gestures.pitch.setSimultaneousRotateEnabled,
      ),
      _Setting.toggle(
        'zoom.increasePinchThresholdWhenRotating',
        android,
        gestures.zoom.getIncreasePinchThresholdWhenRotating,
        gestures.zoom.setIncreasePinchThresholdWhenRotating,
      ),
    ];

    for (final setting in settings) {
      if (setting.supportedOn.contains(_Platform.current)) {
        await setting.expectRoundTrip();
      } else {
        await setting.expectUnsupported();
      }
    }
  });

  patrolTest(
    'Gesture settings zoom.focalPoint clears with null',
    skip: !isMobile,
    ($) async {
      final mapboxMap = await app.pumpMap(tester: $.tester);
      await $.tester.pumpAndSettle();
      final gestures = mapboxMap.gestures;

      await gestures.zoom.setFocalPoint(ScreenCoordinate(x: 10, y: 15));
      expect(await gestures.zoom.getFocalPoint(), isNotNull);

      await gestures.zoom.setFocalPoint(null);
      expect(await gestures.zoom.getFocalPoint(), isNull);
    },
  );

  patrolTest(
    'Gesture settings rotate.simultaneousPinchZoomEnabled is independent of rotate.enabled',
    skip: !isIOS,
    ($) async {
      final mapboxMap = await app.pumpMap(tester: $.tester);
      await $.tester.pumpAndSettle();
      final gestures = mapboxMap.gestures;

      await gestures.rotate.setEnabled(true);
      await gestures.rotate.setSimultaneousPinchZoomEnabled(false);

      expect(await gestures.rotate.getEnabled(), true);
      expect(await gestures.rotate.getSimultaneousPinchZoomEnabled(), false);

      await gestures.rotate.setSimultaneousPinchZoomEnabled(true);
    },
  );
}

enum _Platform {
  android,
  iOS,
  web;

  static _Platform get current => isWeb
      ? web
      : isAndroid
      ? android
      : iOS;
}

/// One per-handler gesture setting, with a way to make a value that differs
/// from the current one.
class _Setting<T> {
  _Setting(
    this.name,
    this.supportedOn,
    this.get,
    this.set,
    this.next, {
    Object? Function(T value)? encode,
  }) : encode = encode ?? ((value) => value);

  static _Setting<bool> toggle(
    String name,
    Set<_Platform> supportedOn,
    Future<bool> Function() get,
    Future<void> Function(bool) set,
  ) => _Setting<bool>(name, supportedOn, get, set, (value) => !value);

  final String name;
  final Set<_Platform> supportedOn;
  final Future<T> Function() get;
  final Future<void> Function(T value) set;
  final T Function(T current) next;
  final Object? Function(T value) encode;

  /// Sets a new value, reads it back and restores the original value, as all
  /// tests share one map.
  Future<void> expectRoundTrip() async {
    final original = await get();
    final value = next(original);
    await set(value);
    expect(encode(await get()), encode(value), reason: name);
    await set(original);
  }

  Future<void> expectUnsupported() async {
    final value = next(await _sample());
    await expectLater(get(), throwsUnsupportedError, reason: name);
    await expectLater(set(value), throwsUnsupportedError, reason: name);
  }

  /// A seed value for [next] when the getter is unsupported.
  Future<T> _sample() async => switch (T) {
    const (bool) => false as T,
    const (double) => 1.0 as T,
    const (PanMode) => PanMode.HORIZONTAL_AND_VERTICAL as T,
    _ when null is T => null as T,
    _ => throw StateError('No sample value for $name.'),
  };
}
