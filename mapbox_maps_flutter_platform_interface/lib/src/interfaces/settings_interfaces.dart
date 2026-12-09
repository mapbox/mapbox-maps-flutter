import '../public/map_keyboard_gesture_context.dart';
import '../pigeons/platform_interface_data_types.dart';

/// Generic interface for reading and updating a map settings object of type [T].
abstract interface class SettingsPlatformInterface<T> {
  Future<T> getSettings();
  Future<void> updateSettings(T settings);
}

/// Interface for gesture configuration and observability.
///
/// Gesture-event streams emit a [MapContentGestureContext] each time the
/// corresponding gesture transitions (started / changed / ended). Streams
/// are broadcast — multiple listeners may subscribe.
abstract interface class GesturesSettingsPlatformInterface
    implements SettingsPlatformInterface<GesturesSettings> {
  Stream<MapContentGestureContext> get panEvents;
  Stream<MapContentGestureContext> get zoomEvents;
  Stream<MapContentGestureContext> get rotateEvents;
  Stream<MapContentGestureContext> get pitchEvents;

  /// Keyboard-driven camera changes (arrow keys, +/-, shift+arrows). Unlike
  /// [panEvents]/[zoomEvents]/[rotateEvents]/[pitchEvents], keyboard input
  /// has no cursor position, so events carry the resulting camera state
  /// instead.
  Stream<MapKeyboardGestureContext> get keyboardEvents;

  // The setting members below throw [UnsupportedError] when the platform
  // has no such setting.
  Future<bool> getPanEnabled();
  Future<void> setPanEnabled(bool value);

  Future<bool> getPanDecelerationEnabled();
  Future<void> setPanDecelerationEnabled(bool value);

  Future<PanMode> getPanMode();
  Future<void> setPanMode(PanMode value);

  Future<bool> getZoomPinchEnabled();
  Future<void> setZoomPinchEnabled(bool value);

  Future<bool> getZoomDoubleTapToZoomInEnabled();
  Future<void> setZoomDoubleTapToZoomInEnabled(bool value);

  Future<bool> getZoomQuickZoomEnabled();
  Future<void> setZoomQuickZoomEnabled(bool value);

  Future<bool> getZoomDoubleTapToZoomOutEnabled();
  Future<void> setZoomDoubleTapToZoomOutEnabled(bool value);

  Future<bool> getZoomScrollZoomEnabled();
  Future<void> setZoomScrollZoomEnabled(bool value);

  Future<bool> getZoomBoxZoomEnabled();
  Future<void> setZoomBoxZoomEnabled(bool value);

  Future<bool> getZoomPinchDecelerationEnabled();
  Future<void> setZoomPinchDecelerationEnabled(bool value);

  Future<double> getZoomDoubleTapZoomAmount();
  Future<void> setZoomDoubleTapZoomAmount(double value);

  Future<bool> getRotateEnabled();
  Future<void> setRotateEnabled(bool value);

  Future<bool> getRotateDecelerationEnabled();
  Future<void> setRotateDecelerationEnabled(bool value);

  Future<bool> getPitchEnabled();
  Future<void> setPitchEnabled(bool value);

  Future<bool> getKeyboardPanEnabled();
  Future<void> setKeyboardPanEnabled(bool value);

  Future<bool> getKeyboardZoomEnabled();
  Future<void> setKeyboardZoomEnabled(bool value);

  Future<bool> getKeyboardRotateEnabled();
  Future<void> setKeyboardRotateEnabled(bool value);

  Future<bool> getKeyboardPitchEnabled();
  Future<void> setKeyboardPitchEnabled(bool value);

  Future<ScreenCoordinate?> getZoomFocalPoint();
  Future<void> setZoomFocalPoint(ScreenCoordinate? value);

  Future<bool> getRotateSimultaneousPinchZoomEnabled();
  Future<void> setRotateSimultaneousPinchZoomEnabled(bool value);

  Future<bool> getZoomSimultaneousPanEnabled();
  Future<void> setZoomSimultaneousPanEnabled(bool value);

  Future<bool> getPitchSimultaneousRotateEnabled();
  Future<void> setPitchSimultaneousRotateEnabled(bool value);

  Future<bool> getZoomIncreasePinchThresholdWhenRotating();
  Future<void> setZoomIncreasePinchThresholdWhenRotating(bool value);
}

/// Interface for scale bar ornament settings.
abstract interface class ScaleBarSettingsPlatformInterface
    implements SettingsPlatformInterface<ScaleBarSettings> {}

/// Interface for compass ornament settings.
abstract interface class CompassSettingsPlatformInterface
    implements SettingsPlatformInterface<CompassSettings> {}

/// Interface for attribution ornament settings.
abstract interface class AttributionSettingsPlatformInterface
    implements SettingsPlatformInterface<AttributionSettings> {}

/// Interface for logo ornament settings.
abstract interface class LogoSettingsPlatformInterface
    implements SettingsPlatformInterface<LogoSettings> {}

/// Interface for indoor floor selector settings.
abstract interface class IndoorSelectorSettingsPlatformInterface
    implements SettingsPlatformInterface<IndoorSelectorSettings> {}
