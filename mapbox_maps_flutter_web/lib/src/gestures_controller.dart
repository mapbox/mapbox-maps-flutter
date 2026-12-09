// The settings bag implementation uses the deprecated GesturesSettings.
// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';
import 'package:turf/turf.dart' show Point, Position;
import 'package:web/web.dart' as web;

import 'bindings/binding_adapters.dart';
import 'bindings/map_bindings.dart';

class GesturesController implements GesturesSettingsPlatformInterface {
  GesturesController(this._map) {
    _registerDrag();
    _registerZoom();
    _registerRotate();
    _registerPitch();
    _registerKeyboard();
  }

  final JSMap _map;

  final _panController = StreamController<MapContentGestureContext>.broadcast();
  final _zoomController =
      StreamController<MapContentGestureContext>.broadcast();
  final _rotateController =
      StreamController<MapContentGestureContext>.broadcast();
  final _pitchController =
      StreamController<MapContentGestureContext>.broadcast();
  final _keyboardController =
      StreamController<MapKeyboardGestureContext>.broadcast();

  @override
  Stream<MapContentGestureContext> get panEvents => _panController.stream;

  @override
  Stream<MapContentGestureContext> get zoomEvents => _zoomController.stream;

  @override
  Stream<MapContentGestureContext> get rotateEvents => _rotateController.stream;

  @override
  Stream<MapContentGestureContext> get pitchEvents => _pitchController.stream;

  @override
  Stream<MapKeyboardGestureContext> get keyboardEvents =>
      _keyboardController.stream;

  @override
  Future<bool> getPanEnabled() async => _map.dragPan.isEnabled();

  @override
  Future<void> setPanEnabled(bool value) async {
    if (value) {
      _map.dragPan.enable(
        _hasInertiaAccessors ? _map.dragPan.getInertiaOptions() : null,
      );
    } else {
      _map.dragPan.disable();
    }
  }

  @override
  Future<bool> getPanDecelerationEnabled() async {
    if (!_hasInertiaAccessors) {
      return _unsupported('pan.getDecelerationEnabled');
    }
    return _map.dragPan.getInertiaOptions().maxSpeed != 0;
  }

  @override
  Future<void> setPanDecelerationEnabled(bool value) async {
    if (!_hasInertiaAccessors) {
      await _unsupported('pan.setDecelerationEnabled');
    }
    final options = _map.dragPan.getInertiaOptions();
    if (value) {
      // An unset `maxSpeed` uses the GL JS default.
      (options as JSObject).delete('maxSpeed'.toJS);
    } else {
      // A zero maximum speed gives a zero inertia distance.
      options.maxSpeed = 0;
    }
    _map.dragPan.setInertiaOptions(options);
  }

  @override
  Future<PanMode> getPanMode() => _unsupported('pan.getMode');

  @override
  Future<void> setPanMode(PanMode value) => _unsupported('pan.setMode');

  @override
  Future<bool> getZoomPinchEnabled() async => _map.touchZoomRotate.isEnabled();

  @override
  Future<void> setZoomPinchEnabled(bool value) async =>
      _toggle(value, _map.touchZoomRotate);

  @override
  Future<bool> getZoomDoubleTapToZoomInEnabled() async =>
      _map.doubleClickZoom.isEnabled();

  @override
  Future<void> setZoomDoubleTapToZoomInEnabled(bool value) async =>
      _toggle(value, _map.doubleClickZoom);

  @override
  Future<bool> getZoomQuickZoomEnabled() async =>
      _map.touchZoomRotate.isTapDragZoomEnabled();

  @override
  Future<void> setZoomQuickZoomEnabled(bool value) async => value
      ? _map.touchZoomRotate.enableTapDragZoom()
      : _map.touchZoomRotate.disableTapDragZoom();

  @override
  Future<bool> getZoomDoubleTapToZoomOutEnabled() =>
      _unsupported('zoom.getDoubleTapToZoomOutEnabled');

  @override
  Future<void> setZoomDoubleTapToZoomOutEnabled(bool value) =>
      _unsupported('zoom.setDoubleTapToZoomOutEnabled');

  @override
  Future<bool> getZoomScrollZoomEnabled() async => _map.scrollZoom.isEnabled();

  @override
  Future<void> setZoomScrollZoomEnabled(bool value) async =>
      _toggle(value, _map.scrollZoom);

  @override
  Future<bool> getZoomBoxZoomEnabled() async => _map.boxZoom.isEnabled();

  @override
  Future<void> setZoomBoxZoomEnabled(bool value) async =>
      _toggle(value, _map.boxZoom);

  @override
  Future<bool> getZoomPinchDecelerationEnabled() =>
      _unsupported('zoom.getPinchDecelerationEnabled');

  @override
  Future<void> setZoomPinchDecelerationEnabled(bool value) =>
      _unsupported('zoom.setPinchDecelerationEnabled');

  @override
  Future<double> getZoomDoubleTapZoomAmount() =>
      _unsupported('zoom.getDoubleTapZoomAmount');

  @override
  Future<void> setZoomDoubleTapZoomAmount(double value) =>
      _unsupported('zoom.setDoubleTapZoomAmount');

  @override
  Future<bool> getRotateEnabled() async => _map.dragRotate.isRotationEnabled();

  @override
  Future<void> setRotateEnabled(bool value) async {
    if (value) {
      _map.dragRotate.enableRotation();
      _map.touchZoomRotate.enableRotation();
    } else {
      _map.dragRotate.disableRotation();
      _map.touchZoomRotate.disableRotation();
    }
  }

  @override
  Future<bool> getRotateDecelerationEnabled() =>
      _unsupported('rotate.getDecelerationEnabled');

  @override
  Future<void> setRotateDecelerationEnabled(bool value) =>
      _unsupported('rotate.setDecelerationEnabled');

  @override
  Future<bool> getPitchEnabled() async => _map.touchPitch.isEnabled();

  @override
  Future<void> setPitchEnabled(bool value) async =>
      _toggle(value, _map.touchPitch);

  @override
  Future<bool> getKeyboardPanEnabled() async => _map.keyboard.isPanEnabled();

  @override
  Future<void> setKeyboardPanEnabled(bool value) async =>
      value ? _map.keyboard.enablePan() : _map.keyboard.disablePan();

  @override
  Future<bool> getKeyboardZoomEnabled() async => _map.keyboard.isZoomEnabled();

  @override
  Future<void> setKeyboardZoomEnabled(bool value) async =>
      value ? _map.keyboard.enableZoom() : _map.keyboard.disableZoom();

  @override
  Future<bool> getKeyboardRotateEnabled() async =>
      _map.keyboard.isBearingEnabled();

  @override
  Future<void> setKeyboardRotateEnabled(bool value) async =>
      value ? _map.keyboard.enableBearing() : _map.keyboard.disableBearing();

  @override
  Future<bool> getKeyboardPitchEnabled() async =>
      _map.keyboard.isPitchEnabled();

  @override
  Future<void> setKeyboardPitchEnabled(bool value) async =>
      value ? _map.keyboard.enablePitch() : _map.keyboard.disablePitch();

  @override
  Future<ScreenCoordinate?> getZoomFocalPoint() =>
      _unsupported('zoom.getFocalPoint');

  @override
  Future<void> setZoomFocalPoint(ScreenCoordinate? value) =>
      _unsupported('zoom.setFocalPoint');

  @override
  Future<bool> getRotateSimultaneousPinchZoomEnabled() =>
      _unsupported('rotate.getSimultaneousPinchZoomEnabled');

  @override
  Future<void> setRotateSimultaneousPinchZoomEnabled(bool value) =>
      _unsupported('rotate.setSimultaneousPinchZoomEnabled');

  @override
  Future<bool> getZoomSimultaneousPanEnabled() =>
      _unsupported('zoom.getSimultaneousPanEnabled');

  @override
  Future<void> setZoomSimultaneousPanEnabled(bool value) =>
      _unsupported('zoom.setSimultaneousPanEnabled');

  @override
  Future<bool> getPitchSimultaneousRotateEnabled() async =>
      _map.dragRotate.isPitchEnabled();

  @override
  Future<void> setPitchSimultaneousRotateEnabled(bool value) async =>
      value ? _map.dragRotate.enablePitch() : _map.dragRotate.disablePitch();

  @override
  Future<bool> getZoomIncreasePinchThresholdWhenRotating() =>
      _unsupported('zoom.getIncreasePinchThresholdWhenRotating');

  @override
  Future<void> setZoomIncreasePinchThresholdWhenRotating(bool value) =>
      _unsupported('zoom.setIncreasePinchThresholdWhenRotating');

  static void _toggle(bool value, JSGestureHandler handler) =>
      value ? handler.enable() : handler.disable();

  /// GL JS versions before the inertia accessors do not have
  /// `getInertiaOptions` and `setInertiaOptions`.
  bool get _hasInertiaAccessors =>
      (_map.dragPan as JSObject).has('getInertiaOptions');

  static Future<Never> _unsupported(String method) => Future.error(
    UnsupportedError('Gestures $method is not supported on web.'),
  );

  @override
  Future<GesturesSettings> getSettings() => Future.value(
    GesturesSettings(
      scrollEnabled: _map.dragPan.isEnabled(),
      pinchToZoomEnabled: _map.touchZoomRotate.isEnabled(),
      // Not `dragRotate.isEnabled()`: that aggregates rotate and pitch, and
      // is true whenever either sub-toggle is on. `isRotationEnabled()`
      // reports the rotate sub-toggle alone.
      rotateEnabled: _map.dragRotate.isRotationEnabled(),
      pitchEnabled: _map.touchPitch.isEnabled(),
      doubleTapToZoomInEnabled: _map.doubleClickZoom.isEnabled(),
      scrollZoomEnabled: _map.scrollZoom.isEnabled(),
      boxZoomEnabled: _map.boxZoom.isEnabled(),
      pitchWithRotateEnabled: _map.dragRotate.isPitchEnabled(),
      quickZoomEnabled: _map.touchZoomRotate.isTapDragZoomEnabled(),
    ),
  );

  @override
  Future<void> updateSettings(GesturesSettings settings) async {
    if (settings.scrollEnabled case final value?) {
      await setPanEnabled(value);
      value ? _map.keyboard.enablePan() : _map.keyboard.disablePan();
    }
    if (settings.pinchToZoomEnabled case final value?) {
      _toggle(value, _map.touchZoomRotate);
    }
    if (settings.rotateEnabled case final value?) {
      if (value) {
        _map.dragRotate.enableRotation();
        _map.touchZoomRotate.enableRotation();
        _map.keyboard.enableBearing();
      } else {
        _map.dragRotate.disableRotation();
        _map.touchZoomRotate.disableRotation();
        _map.keyboard.disableBearing();
      }
    }
    if (settings.pitchWithRotateEnabled case final value?) {
      await setPitchSimultaneousRotateEnabled(value);
    }
    if (settings.pitchEnabled case final value?) {
      _toggle(value, _map.touchPitch);
      value ? _map.keyboard.enablePitch() : _map.keyboard.disablePitch();
    }
    if (settings.doubleTapToZoomInEnabled case final value?) {
      _toggle(value, _map.doubleClickZoom);
    }
    if (settings.scrollZoomEnabled case final value?) {
      _toggle(value, _map.scrollZoom);
    }
    if (settings.boxZoomEnabled case final value?) {
      _toggle(value, _map.boxZoom);
    }
    if (settings.quickZoomEnabled case final value?) {
      value
          ? _map.touchZoomRotate.enableTapDragZoom()
          : _map.touchZoomRotate.disableTapDragZoom();
    }
  }

  void _registerDrag() {
    _addHandler('dragstart', GestureState.started, _panController);
    _addHandler('drag', GestureState.changed, _panController);
    _addHandler('dragend', GestureState.ended, _panController);
  }

  void _registerZoom() {
    _addHandler('zoomstart', GestureState.started, _zoomController);
    _addHandler('zoom', GestureState.changed, _zoomController);
    _addHandler('zoomend', GestureState.ended, _zoomController);
  }

  void _registerRotate() {
    _addHandler('rotatestart', GestureState.started, _rotateController);
    _addHandler('rotate', GestureState.changed, _rotateController);
    _addHandler('rotateend', GestureState.ended, _rotateController);
  }

  void _registerPitch() {
    _addHandler('pitchstart', GestureState.started, _pitchController);
    _addHandler('pitch', GestureState.changed, _pitchController);
    _addHandler('pitchend', GestureState.ended, _pitchController);
  }

  /// Keyboard input has no cursor position, so it can't reuse [_addHandler]'s
  /// context-building — instead filters `movestart`/`move`/`moveend` (fired
  /// for every camera change) down to `KeyboardEvent` only.
  void _registerKeyboard() {
    _addKeyboardHandler('movestart', GestureState.started);
    _addKeyboardHandler('move', GestureState.changed);
    _addKeyboardHandler('moveend', GestureState.ended);
  }

  void _addKeyboardHandler(String type, GestureState state) {
    _map.on(
      type,
      ((JSMapMoveEvent event) {
        if (!(event.originalEvent?.isA<web.KeyboardEvent>() ?? false)) return;
        _keyboardController.add(
          MapKeyboardGestureContext(
            cameraState: _map.getCameraState(),
            gestureState: state,
          ),
        );
      }).toJS,
    );
  }

  void _addHandler(
    String type,
    GestureState state,
    StreamController<MapContentGestureContext> sink,
  ) {
    _map.on(
      type,
      ((JSGestureEventData event) {
        final ctx = _buildContext(event.originalEvent, state);
        if (ctx != null) sink.add(ctx);
      }).toJS,
    );
  }

  MapContentGestureContext? _buildContext(
    web.Event? original,
    GestureState state,
  ) {
    if (original == null) return null;
    final touch = _cursorPoint(original);
    if (touch == null) return null;
    final lngLat = _map.unproject(JSScreenPoint(touch.x, touch.y));
    return MapContentGestureContext(
      touchPosition: touch,
      point: Point(coordinates: Position(lngLat.lng, lngLat.lat)),
      gestureState: state,
    );
  }

  /// Derives a screen position from the event that drove a gesture. Returns
  /// null for anything without one — notably a `KeyboardEvent`, since GL JS
  /// fires `zoom*`/`rotate*`/`pitch*` for keyboard-driven changes too, but
  /// they have no cursor position to report. Those are silently dropped
  /// from [zoomEvents]/[rotateEvents]/[pitchEvents]; keyboard input is
  /// delivered separately through [keyboardEvents].
  ScreenCoordinate? _cursorPoint(web.Event original) {
    final rect = _map.getContainer().getBoundingClientRect();
    if (original.isA<web.MouseEvent>()) {
      final me = original as web.MouseEvent;
      return ScreenCoordinate(
        x: me.clientX.toDouble() - rect.left,
        y: me.clientY.toDouble() - rect.top,
      );
    }
    if (original.isA<web.TouchEvent>()) {
      final te = original as web.TouchEvent;
      final list = te.touches.length > 0 ? te.touches : te.changedTouches;
      if (list.length == 0) return null;
      final t = list.item(0)!;
      return ScreenCoordinate(
        x: t.clientX.toDouble() - rect.left,
        y: t.clientY.toDouble() - rect.top,
      );
    }
    return null;
  }
}
