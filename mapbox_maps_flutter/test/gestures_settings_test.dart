// The settings bag tests cover the deprecated GesturesSettings API.
// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

class MockGesturesSettingsPlatformInterface
    implements GesturesSettingsPlatformInterface {
  GesturesSettings? lastUpdatedSettings;
  GesturesSettings settingsToReturn = GesturesSettings();
  int getSettingsCallCount = 0;
  int updateSettingsCallCount = 0;

  final panController = StreamController<MapContentGestureContext>.broadcast();
  final zoomController = StreamController<MapContentGestureContext>.broadcast();
  final rotateController =
      StreamController<MapContentGestureContext>.broadcast();
  final pitchController =
      StreamController<MapContentGestureContext>.broadcast();
  final keyboardController =
      StreamController<MapKeyboardGestureContext>.broadcast();

  @override
  Stream<MapContentGestureContext> get panEvents => panController.stream;

  @override
  Stream<MapContentGestureContext> get zoomEvents => zoomController.stream;

  @override
  Stream<MapContentGestureContext> get rotateEvents => rotateController.stream;

  @override
  Stream<MapContentGestureContext> get pitchEvents => pitchController.stream;

  @override
  Stream<MapKeyboardGestureContext> get keyboardEvents =>
      keyboardController.stream;

  @override
  Future<GesturesSettings> getSettings() async {
    getSettingsCallCount++;
    return settingsToReturn;
  }

  @override
  Future<void> updateSettings(GesturesSettings settings) async {
    updateSettingsCallCount++;
    lastUpdatedSettings = settings;
  }

  /// Values received by setters and returned by getters, keyed by the
  /// setting name without the `get` / `set` prefix.
  final Map<String, Object?> values = {};
  final Map<String, int> setCallCounts = {};
  Object? errorToThrow;

  Future<T> _get<T>(String name) async {
    final error = errorToThrow;
    if (error != null) throw error;
    return values[name] as T;
  }

  Future<void> _set(String name, Object? value) async {
    final error = errorToThrow;
    if (error != null) throw error;
    values[name] = value;
    setCallCounts[name] = (setCallCounts[name] ?? 0) + 1;
  }

  @override
  Future<bool> getPanEnabled() => _get('PanEnabled');

  @override
  Future<void> setPanEnabled(bool value) => _set('PanEnabled', value);

  @override
  Future<bool> getPanDecelerationEnabled() => _get('PanDecelerationEnabled');

  @override
  Future<void> setPanDecelerationEnabled(bool value) =>
      _set('PanDecelerationEnabled', value);

  @override
  Future<PanMode> getPanMode() => _get('PanMode');

  @override
  Future<void> setPanMode(PanMode value) => _set('PanMode', value);

  @override
  Future<bool> getZoomPinchEnabled() => _get('ZoomPinchEnabled');

  @override
  Future<void> setZoomPinchEnabled(bool value) =>
      _set('ZoomPinchEnabled', value);

  @override
  Future<bool> getZoomDoubleTapToZoomInEnabled() =>
      _get('ZoomDoubleTapToZoomInEnabled');

  @override
  Future<void> setZoomDoubleTapToZoomInEnabled(bool value) =>
      _set('ZoomDoubleTapToZoomInEnabled', value);

  @override
  Future<bool> getZoomQuickZoomEnabled() => _get('ZoomQuickZoomEnabled');

  @override
  Future<void> setZoomQuickZoomEnabled(bool value) =>
      _set('ZoomQuickZoomEnabled', value);

  @override
  Future<bool> getZoomDoubleTapToZoomOutEnabled() =>
      _get('ZoomDoubleTapToZoomOutEnabled');

  @override
  Future<void> setZoomDoubleTapToZoomOutEnabled(bool value) =>
      _set('ZoomDoubleTapToZoomOutEnabled', value);

  @override
  Future<bool> getZoomScrollZoomEnabled() => _get('ZoomScrollZoomEnabled');

  @override
  Future<void> setZoomScrollZoomEnabled(bool value) =>
      _set('ZoomScrollZoomEnabled', value);

  @override
  Future<bool> getZoomBoxZoomEnabled() => _get('ZoomBoxZoomEnabled');

  @override
  Future<void> setZoomBoxZoomEnabled(bool value) =>
      _set('ZoomBoxZoomEnabled', value);

  @override
  Future<bool> getZoomPinchDecelerationEnabled() =>
      _get('ZoomPinchDecelerationEnabled');

  @override
  Future<void> setZoomPinchDecelerationEnabled(bool value) =>
      _set('ZoomPinchDecelerationEnabled', value);

  @override
  Future<double> getZoomDoubleTapZoomAmount() =>
      _get('ZoomDoubleTapZoomAmount');

  @override
  Future<void> setZoomDoubleTapZoomAmount(double value) =>
      _set('ZoomDoubleTapZoomAmount', value);

  @override
  Future<bool> getRotateEnabled() => _get('RotateEnabled');

  @override
  Future<void> setRotateEnabled(bool value) => _set('RotateEnabled', value);

  @override
  Future<bool> getRotateDecelerationEnabled() =>
      _get('RotateDecelerationEnabled');

  @override
  Future<void> setRotateDecelerationEnabled(bool value) =>
      _set('RotateDecelerationEnabled', value);

  @override
  Future<bool> getPitchEnabled() => _get('PitchEnabled');

  @override
  Future<void> setPitchEnabled(bool value) => _set('PitchEnabled', value);

  @override
  Future<bool> getKeyboardPanEnabled() => _get('KeyboardPanEnabled');

  @override
  Future<void> setKeyboardPanEnabled(bool value) =>
      _set('KeyboardPanEnabled', value);

  @override
  Future<bool> getKeyboardZoomEnabled() => _get('KeyboardZoomEnabled');

  @override
  Future<void> setKeyboardZoomEnabled(bool value) =>
      _set('KeyboardZoomEnabled', value);

  @override
  Future<bool> getKeyboardRotateEnabled() => _get('KeyboardRotateEnabled');

  @override
  Future<void> setKeyboardRotateEnabled(bool value) =>
      _set('KeyboardRotateEnabled', value);

  @override
  Future<bool> getKeyboardPitchEnabled() => _get('KeyboardPitchEnabled');

  @override
  Future<void> setKeyboardPitchEnabled(bool value) =>
      _set('KeyboardPitchEnabled', value);

  @override
  Future<ScreenCoordinate?> getZoomFocalPoint() => _get('ZoomFocalPoint');

  @override
  Future<void> setZoomFocalPoint(ScreenCoordinate? value) =>
      _set('ZoomFocalPoint', value);

  @override
  Future<bool> getRotateSimultaneousPinchZoomEnabled() =>
      _get('RotateSimultaneousPinchZoomEnabled');

  @override
  Future<void> setRotateSimultaneousPinchZoomEnabled(bool value) =>
      _set('RotateSimultaneousPinchZoomEnabled', value);

  @override
  Future<bool> getZoomSimultaneousPanEnabled() =>
      _get('ZoomSimultaneousPanEnabled');

  @override
  Future<void> setZoomSimultaneousPanEnabled(bool value) =>
      _set('ZoomSimultaneousPanEnabled', value);

  @override
  Future<bool> getPitchSimultaneousRotateEnabled() =>
      _get('PitchSimultaneousRotateEnabled');

  @override
  Future<void> setPitchSimultaneousRotateEnabled(bool value) =>
      _set('PitchSimultaneousRotateEnabled', value);

  @override
  Future<bool> getZoomIncreasePinchThresholdWhenRotating() =>
      _get('ZoomIncreasePinchThresholdWhenRotating');

  @override
  Future<void> setZoomIncreasePinchThresholdWhenRotating(bool value) =>
      _set('ZoomIncreasePinchThresholdWhenRotating', value);
}

class _Setting {
  const _Setting(this.name, this.value, this.get, this.set);

  final String name;
  final Object? value;
  final Future<Object?> Function(GesturesSettingsManager) get;
  final Future<void> Function(GesturesSettingsManager, Object?) set;
}

final _settings = <_Setting>[
  _Setting(
    'PanEnabled',
    true,
    (g) => g.pan.getEnabled(),
    (g, v) => g.pan.setEnabled(v as bool),
  ),
  _Setting(
    'PanDecelerationEnabled',
    true,
    (g) => g.pan.getDecelerationEnabled(),
    (g, v) => g.pan.setDecelerationEnabled(v as bool),
  ),
  _Setting(
    'PanMode',
    PanMode.HORIZONTAL,
    (g) => g.pan.getMode(),
    (g, v) => g.pan.setMode(v as PanMode),
  ),
  _Setting(
    'ZoomPinchEnabled',
    true,
    (g) => g.zoom.getPinchEnabled(),
    (g, v) => g.zoom.setPinchEnabled(v as bool),
  ),
  _Setting(
    'ZoomDoubleTapToZoomInEnabled',
    true,
    (g) => g.zoom.getDoubleTapToZoomInEnabled(),
    (g, v) => g.zoom.setDoubleTapToZoomInEnabled(v as bool),
  ),
  _Setting(
    'ZoomQuickZoomEnabled',
    true,
    (g) => g.zoom.getQuickZoomEnabled(),
    (g, v) => g.zoom.setQuickZoomEnabled(v as bool),
  ),
  _Setting(
    'ZoomDoubleTapToZoomOutEnabled',
    true,
    (g) => g.zoom.getDoubleTapToZoomOutEnabled(),
    (g, v) => g.zoom.setDoubleTapToZoomOutEnabled(v as bool),
  ),
  _Setting(
    'ZoomScrollZoomEnabled',
    true,
    (g) => g.zoom.getScrollZoomEnabled(),
    (g, v) => g.zoom.setScrollZoomEnabled(v as bool),
  ),
  _Setting(
    'ZoomBoxZoomEnabled',
    true,
    (g) => g.zoom.getBoxZoomEnabled(),
    (g, v) => g.zoom.setBoxZoomEnabled(v as bool),
  ),
  _Setting(
    'ZoomPinchDecelerationEnabled',
    true,
    (g) => g.zoom.getPinchDecelerationEnabled(),
    (g, v) => g.zoom.setPinchDecelerationEnabled(v as bool),
  ),
  _Setting(
    'ZoomDoubleTapZoomAmount',
    1.5,
    (g) => g.zoom.getDoubleTapZoomAmount(),
    (g, v) => g.zoom.setDoubleTapZoomAmount(v as double),
  ),
  _Setting(
    'RotateEnabled',
    true,
    (g) => g.rotate.getEnabled(),
    (g, v) => g.rotate.setEnabled(v as bool),
  ),
  _Setting(
    'RotateDecelerationEnabled',
    true,
    (g) => g.rotate.getDecelerationEnabled(),
    (g, v) => g.rotate.setDecelerationEnabled(v as bool),
  ),
  _Setting(
    'PitchEnabled',
    true,
    (g) => g.pitch.getEnabled(),
    (g, v) => g.pitch.setEnabled(v as bool),
  ),
  _Setting(
    'KeyboardPanEnabled',
    true,
    (g) => g.keyboard.getPanEnabled(),
    (g, v) => g.keyboard.setPanEnabled(v as bool),
  ),
  _Setting(
    'KeyboardZoomEnabled',
    true,
    (g) => g.keyboard.getZoomEnabled(),
    (g, v) => g.keyboard.setZoomEnabled(v as bool),
  ),
  _Setting(
    'KeyboardRotateEnabled',
    true,
    (g) => g.keyboard.getRotateEnabled(),
    (g, v) => g.keyboard.setRotateEnabled(v as bool),
  ),
  _Setting(
    'KeyboardPitchEnabled',
    true,
    (g) => g.keyboard.getPitchEnabled(),
    (g, v) => g.keyboard.setPitchEnabled(v as bool),
  ),
  _Setting(
    'ZoomFocalPoint',
    ScreenCoordinate(x: 1, y: 2),
    (g) => g.zoom.getFocalPoint(),
    (g, v) => g.zoom.setFocalPoint(v as ScreenCoordinate?),
  ),
  _Setting(
    'RotateSimultaneousPinchZoomEnabled',
    true,
    (g) => g.rotate.getSimultaneousPinchZoomEnabled(),
    (g, v) => g.rotate.setSimultaneousPinchZoomEnabled(v as bool),
  ),
  _Setting(
    'ZoomSimultaneousPanEnabled',
    true,
    (g) => g.zoom.getSimultaneousPanEnabled(),
    (g, v) => g.zoom.setSimultaneousPanEnabled(v as bool),
  ),
  _Setting(
    'PitchSimultaneousRotateEnabled',
    true,
    (g) => g.pitch.getSimultaneousRotateEnabled(),
    (g, v) => g.pitch.setSimultaneousRotateEnabled(v as bool),
  ),
  _Setting(
    'ZoomIncreasePinchThresholdWhenRotating',
    true,
    (g) => g.zoom.getIncreasePinchThresholdWhenRotating(),
    (g, v) => g.zoom.setIncreasePinchThresholdWhenRotating(v as bool),
  ),
];

void main() {
  late MockGesturesSettingsPlatformInterface mockImpl;
  late GesturesSettingsManager gesturesSettings;

  setUp(() {
    mockImpl = MockGesturesSettingsPlatformInterface();
    gesturesSettings = GesturesSettingsManager(mockImpl);
  });

  group('GesturesSettingsManager', () {
    test('getSettings delegates to interface', () async {
      final expected = GesturesSettings(rotateEnabled: true);
      mockImpl.settingsToReturn = expected;

      final result = await gesturesSettings.getSettings();

      expect(result, same(expected));
      expect(mockImpl.getSettingsCallCount, 1);
    });

    test('updateSettings delegates to interface', () async {
      final settings = GesturesSettings(
        rotateEnabled: true,
        pinchToZoomEnabled: false,
      );

      await gesturesSettings.updateSettings(settings);

      expect(mockImpl.updateSettingsCallCount, 1);
      expect(mockImpl.lastUpdatedSettings, same(settings));
    });

    test('ScrollMode is a deprecated alias of PanMode', () {
      const ScrollMode legacy = ScrollMode.HORIZONTAL;

      expect(identical(legacy, PanMode.HORIZONTAL), isTrue);
    });

    test('getSettings can be called multiple times', () async {
      await gesturesSettings.getSettings();
      await gesturesSettings.getSettings();

      expect(mockImpl.getSettingsCallCount, 2);
    });

    test('updateSettings passes all fields correctly', () async {
      final settings = GesturesSettings(
        rotateEnabled: true,
        pinchToZoomEnabled: false,
        scrollEnabled: true,
        pitchEnabled: false,
        doubleTapToZoomInEnabled: true,
        quickZoomEnabled: false,
        scrollZoomEnabled: true,
        boxZoomEnabled: false,
        pitchWithRotateEnabled: true,
      );

      await gesturesSettings.updateSettings(settings);

      final updated = mockImpl.lastUpdatedSettings!;
      expect(updated.rotateEnabled, true);
      expect(updated.pinchToZoomEnabled, false);
      expect(updated.scrollEnabled, true);
      expect(updated.pitchEnabled, false);
      expect(updated.doubleTapToZoomInEnabled, true);
      expect(updated.quickZoomEnabled, false);
      expect(updated.scrollZoomEnabled, true);
      expect(updated.boxZoomEnabled, false);
      expect(updated.pitchWithRotateEnabled, true);
    });

    MapContentGestureContext fakeContext() => MapContentGestureContext(
      touchPosition: ScreenCoordinate(x: 12, y: 34),
      point: Point(coordinates: Position(0.5, 0.6)),
      gestureState: GestureState.changed,
    );

    test('pan.gestureEvents forwards from interface.panEvents', () async {
      final pushed = fakeContext();
      final received = gesturesSettings.pan.gestureEvents.first;
      mockImpl.panController.add(pushed);
      expect(await received, same(pushed));
    });

    test('zoom.gestureEvents forwards from interface.zoomEvents', () async {
      final pushed = fakeContext();
      final received = gesturesSettings.zoom.gestureEvents.first;
      mockImpl.zoomController.add(pushed);
      expect(await received, same(pushed));
    });

    test('rotate.gestureEvents forwards from interface.rotateEvents', () async {
      final pushed = fakeContext();
      final received = gesturesSettings.rotate.gestureEvents.first;
      mockImpl.rotateController.add(pushed);
      expect(await received, same(pushed));
    });

    test('pitch.gestureEvents forwards from interface.pitchEvents', () async {
      final pushed = fakeContext();
      final received = gesturesSettings.pitch.gestureEvents.first;
      mockImpl.pitchController.add(pushed);
      expect(await received, same(pushed));
    });

    MapKeyboardGestureContext fakeKeyboardContext() =>
        MapKeyboardGestureContext(
          cameraState: CameraState(
            center: Point(coordinates: Position(0.5, 0.6)),
            padding: MbxEdgeInsets(top: 0, left: 0, bottom: 0, right: 0),
            zoom: 10,
            bearing: 0,
            pitch: 0,
          ),
          gestureState: GestureState.changed,
        );

    test(
      'keyboard.gestureEvents forwards from interface.keyboardEvents',
      () async {
        final pushed = fakeKeyboardContext();
        final received = gesturesSettings.keyboard.gestureEvents.first;
        mockImpl.keyboardController.add(pushed);
        expect(await received, same(pushed));
      },
    );
  });

  group('per-setting members', () {
    test('cover the supported settings', () {
      expect(_settings.map((s) => s.name), hasLength(23));
      expect(
        _settings.map((s) => s.name),
        isNot(contains('IncreaseRotateThresholdWhenPinchingToZoom')),
      );
    });

    for (final setting in _settings) {
      test('${setting.name} setter forwards the value once', () async {
        await setting.set(gesturesSettings, setting.value);

        expect(mockImpl.values[setting.name], setting.value);
        expect(mockImpl.setCallCounts[setting.name], 1);
      });

      test('${setting.name} getter returns the interface value', () async {
        mockImpl.values[setting.name] = setting.value;

        expect(await setting.get(gesturesSettings), setting.value);
      });

      test('${setting.name} getter passes UnsupportedError through', () {
        mockImpl.errorToThrow = UnsupportedError(setting.name);

        expect(setting.get(gesturesSettings), throwsUnsupportedError);
      });
    }
  });
}
