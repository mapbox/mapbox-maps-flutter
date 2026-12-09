// ignore_for_file: experimental_member_use

import 'package:flutter/foundation.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

/// Manages gesture configuration and observability for the map.
///
/// Exposes the four pointer/touch gestures common to iOS, Android, and Web
/// — [pan], [zoom], [rotate], [pitch] — each as a typed [MapGesture] that
/// publishes [MapContentGestureContext] events through its
/// `gestureEvents` broadcast stream.
///
/// [keyboard] separately covers keyboard-driven camera changes (arrow keys,
/// `+`/`-`, shift+arrows). Keyboard input has no cursor position, so it
/// publishes [MapKeyboardGestureContext] events (camera
/// state only) instead of [MapContentGestureContext].
final class GesturesSettingsManager {
  final GesturesSettingsPlatformInterface _impl;

  /// The pan (drag) gesture.
  final MapPanGesture pan;

  /// The zoom (pinch / wheel / double-tap) gesture.
  final MapZoomGesture zoom;

  /// The rotate gesture.
  final MapRotateGesture rotate;

  /// The pitch (tilt) gesture.
  final MapPitchGesture pitch;

  /// The keyboard gesture.
  ///
  /// Supported platforms: Web.
  @SupportedOn({
    MapboxPlatform.web,
  }, reason: 'Android and iOS have no keyboard gestures.')
  final MapKeyboardGesture keyboard;

  @internal
  GesturesSettingsManager(this._impl)
    : pan = MapPanGesture._(_impl),
      zoom = MapZoomGesture._(_impl),
      rotate = MapRotateGesture._(_impl),
      pitch = MapPitchGesture._(_impl),
      keyboard = MapKeyboardGesture._(_impl);

  /// Returns the current [GesturesSettings].
  ///
  /// {@template gestures_settings_platform_support}
  /// Supported [GesturesSettings] fields per platform:
  /// * Mobile (iOS / Android): all fields except
  ///   [GesturesSettings.scrollZoomEnabled], [GesturesSettings.boxZoomEnabled],
  ///   and [GesturesSettings.pitchWithRotateEnabled] (web only).
  /// * Web: [GesturesSettings.scrollEnabled],
  ///   [GesturesSettings.pinchToZoomEnabled],
  ///   [GesturesSettings.rotateEnabled], [GesturesSettings.pitchEnabled],
  ///   [GesturesSettings.doubleTapToZoomInEnabled],
  ///   [GesturesSettings.quickZoomEnabled],
  ///   [GesturesSettings.scrollZoomEnabled], [GesturesSettings.boxZoomEnabled],
  ///   [GesturesSettings.pitchWithRotateEnabled].
  ///
  /// See each field's own docs for platform-specific behavior.
  /// {@endtemplate}
  ///
  /// Fields not supported on the current platform return null.
  @Deprecated(
    'Use the get methods on the gesture objects of GesturesSettingsManager, '
    'for example pan.getEnabled().',
  )
  // ignore: deprecated_member_use
  Future<GesturesSettings> getSettings() => _impl.getSettings();

  /// Applies [GesturesSettings] configuration changes.
  ///
  /// {@macro gestures_settings_platform_support}
  ///
  /// Fields not supported on the current platform are ignored.
  @Deprecated(
    'Use the set methods on the gesture objects of GesturesSettingsManager, '
    'for example pan.setEnabled(value).',
  )
  // ignore: deprecated_member_use
  Future<void> updateSettings(GesturesSettings settings) =>
      _impl.updateSettings(settings);
}

/// Deprecated: Use [GesturesSettingsManager] instead.
@Deprecated('Use GesturesSettingsManager instead.')
typedef GesturesSettingsInterface = GesturesSettingsManager;

/// Common base for gesture surfaces — currently [MapPanGesture],
/// [MapZoomGesture], [MapRotateGesture], [MapPitchGesture] — exposing
/// a broadcast `gestureEvents` stream of [MapContentGestureContext]s.
abstract base class MapGesture {
  /// Broadcast stream of gesture events for this surface.
  ///
  /// > **Note:** on Web, this stream covers pointer/touch input only.
  /// > Keyboard-driven camera changes (arrow keys, `+`/`-`, shift+arrows)
  /// > are delivered separately through [GesturesSettingsManager.keyboard].
  final Stream<MapContentGestureContext> gestureEvents;

  MapGesture._({required this.gestureEvents});
}

/// The pan (drag) gesture surface on a [MapboxMap].
final class MapPanGesture extends MapGesture {
  MapPanGesture._(this._impl) : super._(gestureEvents: _impl.panEvents);

  final GesturesSettingsPlatformInterface _impl;

  /// Returns whether the pan gesture is enabled.
  Future<bool> getEnabled() => _impl.getPanEnabled();

  /// Sets whether the pan gesture is enabled.
  Future<void> setEnabled(bool value) => _impl.setPanEnabled(value);

  /// Returns whether deceleration after a pan gesture ends is enabled.
  Future<bool> getDecelerationEnabled() => _impl.getPanDecelerationEnabled();

  /// Sets whether deceleration after a pan gesture ends is enabled.
  Future<void> setDecelerationEnabled(bool value) =>
      _impl.setPanDecelerationEnabled(value);

  /// Returns the directions in which the pan gesture can move the map.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<PanMode> getMode() => _impl.getPanMode();

  /// Sets the directions in which the pan gesture can move the map.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<void> setMode(PanMode value) => _impl.setPanMode(value);
}

/// The zoom gesture surface on a [MapboxMap].
final class MapZoomGesture extends MapGesture {
  MapZoomGesture._(this._impl) : super._(gestureEvents: _impl.zoomEvents);

  final GesturesSettingsPlatformInterface _impl;

  /// Returns whether the pinch-to-zoom gesture is enabled.
  Future<bool> getPinchEnabled() => _impl.getZoomPinchEnabled();

  /// Sets whether the pinch-to-zoom gesture is enabled.
  Future<void> setPinchEnabled(bool value) => _impl.setZoomPinchEnabled(value);

  /// Returns whether zoom in on a double tap is enabled.
  Future<bool> getDoubleTapToZoomInEnabled() =>
      _impl.getZoomDoubleTapToZoomInEnabled();

  /// Sets whether zoom in on a double tap is enabled.
  Future<void> setDoubleTapToZoomInEnabled(bool value) =>
      _impl.setZoomDoubleTapToZoomInEnabled(value);

  /// Returns whether the quick zoom gesture (double tap, then drag) is enabled.
  Future<bool> getQuickZoomEnabled() => _impl.getZoomQuickZoomEnabled();

  /// Sets whether the quick zoom gesture (double tap, then drag) is enabled.
  Future<void> setQuickZoomEnabled(bool value) =>
      _impl.setZoomQuickZoomEnabled(value);

  /// Returns whether zoom out on a two-finger single tap is enabled.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<bool> getDoubleTapToZoomOutEnabled() =>
      _impl.getZoomDoubleTapToZoomOutEnabled();

  /// Sets whether zoom out on a two-finger single tap is enabled.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<void> setDoubleTapToZoomOutEnabled(bool value) =>
      _impl.setZoomDoubleTapToZoomOutEnabled(value);

  /// Returns whether zoom with the mouse wheel or trackpad scroll is enabled.
  ///
  /// Supported platforms: Web.
  @SupportedOn({
    MapboxPlatform.web,
  }, reason: 'Android and iOS have no matching gesture setting.')
  Future<bool> getScrollZoomEnabled() => _impl.getZoomScrollZoomEnabled();

  /// Sets whether zoom with the mouse wheel or trackpad scroll is enabled.
  ///
  /// Supported platforms: Web.
  @SupportedOn({
    MapboxPlatform.web,
  }, reason: 'Android and iOS have no matching gesture setting.')
  Future<void> setScrollZoomEnabled(bool value) =>
      _impl.setZoomScrollZoomEnabled(value);

  /// Returns whether zoom to a box drawn with shift and drag is enabled.
  ///
  /// Supported platforms: Web.
  @SupportedOn({
    MapboxPlatform.web,
  }, reason: 'Android and iOS have no matching gesture setting.')
  Future<bool> getBoxZoomEnabled() => _impl.getZoomBoxZoomEnabled();

  /// Sets whether zoom to a box drawn with shift and drag is enabled.
  ///
  /// Supported platforms: Web.
  @SupportedOn({
    MapboxPlatform.web,
  }, reason: 'Android and iOS have no matching gesture setting.')
  Future<void> setBoxZoomEnabled(bool value) =>
      _impl.setZoomBoxZoomEnabled(value);

  /// Returns whether deceleration after a pinch-to-zoom gesture ends is enabled.
  ///
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<bool> getPinchDecelerationEnabled() =>
      _impl.getZoomPinchDecelerationEnabled();

  /// Sets whether deceleration after a pinch-to-zoom gesture ends is enabled.
  ///
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<void> setPinchDecelerationEnabled(bool value) =>
      _impl.setZoomPinchDecelerationEnabled(value);

  /// Returns the zoom level change for each double tap.
  ///
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<double> getDoubleTapZoomAmount() => _impl.getZoomDoubleTapZoomAmount();

  /// Sets the zoom level change for each double tap.
  ///
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<void> setDoubleTapZoomAmount(double value) =>
      _impl.setZoomDoubleTapZoomAmount(value);

  /// Returns the fixed point for zoom and rotate gestures. A null value uses the gesture center.
  ///
  /// Also applies to the [MapRotateGesture].
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<ScreenCoordinate?> getFocalPoint() => _impl.getZoomFocalPoint();

  /// Sets the fixed point for zoom and rotate gestures. A null value uses the gesture center.
  ///
  /// Also applies to the [MapRotateGesture].
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<void> setFocalPoint(ScreenCoordinate? value) =>
      _impl.setZoomFocalPoint(value);

  /// Returns whether pan during a pinch-to-zoom gesture is enabled.
  ///
  /// Pairs this gesture with the [MapPanGesture].
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<bool> getSimultaneousPanEnabled() =>
      _impl.getZoomSimultaneousPanEnabled();

  /// Sets whether pan during a pinch-to-zoom gesture is enabled.
  ///
  /// Pairs this gesture with the [MapPanGesture].
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<void> setSimultaneousPanEnabled(bool value) =>
      _impl.setZoomSimultaneousPanEnabled(value);

  /// Returns whether a higher pinch-to-zoom threshold while a rotate gesture is in progress is enabled.
  ///
  /// Pairs this gesture with the [MapRotateGesture].
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<bool> getIncreasePinchThresholdWhenRotating() =>
      _impl.getZoomIncreasePinchThresholdWhenRotating();

  /// Sets whether a higher pinch-to-zoom threshold while a rotate gesture is in progress is enabled.
  ///
  /// Pairs this gesture with the [MapRotateGesture].
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<void> setIncreasePinchThresholdWhenRotating(bool value) =>
      _impl.setZoomIncreasePinchThresholdWhenRotating(value);
}

/// The rotate gesture surface on a [MapboxMap].
final class MapRotateGesture extends MapGesture {
  MapRotateGesture._(this._impl) : super._(gestureEvents: _impl.rotateEvents);

  final GesturesSettingsPlatformInterface _impl;

  /// Returns whether the rotate gesture is enabled.
  Future<bool> getEnabled() => _impl.getRotateEnabled();

  /// Sets whether the rotate gesture is enabled.
  Future<void> setEnabled(bool value) => _impl.setRotateEnabled(value);

  /// Returns whether deceleration after a rotate gesture ends is enabled.
  ///
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<bool> getDecelerationEnabled() => _impl.getRotateDecelerationEnabled();

  /// Sets whether deceleration after a rotate gesture ends is enabled.
  ///
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no matching gesture setting.')
  Future<void> setDecelerationEnabled(bool value) =>
      _impl.setRotateDecelerationEnabled(value);

  /// Returns whether rotate and pinch-to-zoom at the same time is enabled.
  ///
  /// Pairs this gesture with the [MapZoomGesture].
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<bool> getSimultaneousPinchZoomEnabled() =>
      _impl.getRotateSimultaneousPinchZoomEnabled();

  /// Sets whether rotate and pinch-to-zoom at the same time is enabled.
  ///
  /// Pairs this gesture with the [MapZoomGesture].
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web has no matching gesture setting.')
  Future<void> setSimultaneousPinchZoomEnabled(bool value) =>
      _impl.setRotateSimultaneousPinchZoomEnabled(value);
}

/// The pitch (tilt) gesture surface on a [MapboxMap].
final class MapPitchGesture extends MapGesture {
  MapPitchGesture._(this._impl) : super._(gestureEvents: _impl.pitchEvents);

  final GesturesSettingsPlatformInterface _impl;

  /// Returns whether the pitch gesture is enabled.
  Future<bool> getEnabled() => _impl.getPitchEnabled();

  /// Sets whether the pitch gesture is enabled.
  ///
  /// On web, this setting controls touch pitch only. To control pitch with a
  /// right-button or ctrl drag, use [setSimultaneousRotateEnabled].
  Future<void> setEnabled(bool value) => _impl.setPitchEnabled(value);

  /// Returns whether pitch during a right-button or ctrl drag rotate is enabled.
  ///
  /// Pairs this gesture with the [MapRotateGesture].
  /// Supported platforms: Web.
  @SupportedOn({
    MapboxPlatform.web,
  }, reason: 'Android and iOS have no matching gesture setting.')
  Future<bool> getSimultaneousRotateEnabled() =>
      _impl.getPitchSimultaneousRotateEnabled();

  /// Sets whether pitch during a right-button or ctrl drag rotate is enabled.
  ///
  /// Pairs this gesture with the [MapRotateGesture].
  /// Supported platforms: Web.
  @SupportedOn({
    MapboxPlatform.web,
  }, reason: 'Android and iOS have no matching gesture setting.')
  Future<void> setSimultaneousRotateEnabled(bool value) =>
      _impl.setPitchSimultaneousRotateEnabled(value);
}

/// The keyboard gesture surface on a [MapboxMap].
///
/// Unlike [MapPanGesture], [MapZoomGesture], [MapRotateGesture], and
/// [MapPitchGesture], keyboard input has no cursor/touch position, so
/// events carry the resulting [MapKeyboardGestureContext] (camera +
/// gesture state) instead of a [MapContentGestureContext].
///
/// Supported platforms: Web.
@SupportedOn({
  MapboxPlatform.web,
}, reason: 'Android and iOS have no keyboard gestures.')
final class MapKeyboardGesture {
  MapKeyboardGesture._(this._impl) : gestureEvents = _impl.keyboardEvents;

  final GesturesSettingsPlatformInterface _impl;

  /// Broadcast stream of keyboard-driven gesture events.
  final Stream<MapKeyboardGestureContext> gestureEvents;

  /// Returns whether pan with the arrow keys is enabled.
  Future<bool> getPanEnabled() => _impl.getKeyboardPanEnabled();

  /// Sets whether pan with the arrow keys is enabled.
  Future<void> setPanEnabled(bool value) => _impl.setKeyboardPanEnabled(value);

  /// Returns whether zoom with the + and - keys is enabled.
  Future<bool> getZoomEnabled() => _impl.getKeyboardZoomEnabled();

  /// Sets whether zoom with the + and - keys is enabled.
  Future<void> setZoomEnabled(bool value) =>
      _impl.setKeyboardZoomEnabled(value);

  /// Returns whether rotate with shift and the left and right arrow keys is enabled.
  Future<bool> getRotateEnabled() => _impl.getKeyboardRotateEnabled();

  /// Sets whether rotate with shift and the left and right arrow keys is enabled.
  Future<void> setRotateEnabled(bool value) =>
      _impl.setKeyboardRotateEnabled(value);

  /// Returns whether pitch with shift and the up and down arrow keys is enabled.
  Future<bool> getPitchEnabled() => _impl.getKeyboardPitchEnabled();

  /// Sets whether pitch with shift and the up and down arrow keys is enabled.
  Future<void> setPitchEnabled(bool value) =>
      _impl.setKeyboardPitchEnabled(value);
}
