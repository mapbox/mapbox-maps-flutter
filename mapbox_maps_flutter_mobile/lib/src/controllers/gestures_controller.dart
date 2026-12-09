// The settings bag implementation uses the deprecated GesturesSettings.
// ignore_for_file: deprecated_member_use
part of 'package:mapbox_maps_flutter_mobile/mapbox_maps_flutter_mobile.dart';

/// Pairs the per-setting pigeon host API with the four gesture-event
/// broadcast streams produced by the `MapEventChannel` event channels.
class GesturesController implements GesturesSettingsPlatformInterface {
  GesturesController({
    BinaryMessenger? binaryMessenger,
    String messageChannelSuffix = '',
  }) : _channelSuffix = messageChannelSuffix,
       _settings = _GesturesSettingsMessenger(
         binaryMessenger: binaryMessenger,
         messageChannelSuffix: messageChannelSuffix,
       );

  final String _channelSuffix;
  final _GesturesSettingsMessenger _settings;

  /// The error code the native side returns for a setting it does not have.
  static const _unsupportedCode = 'unsupported_gesture_setting';

  /// Runs [call] and converts the native unsupported-setting error to
  /// [UnsupportedError]. Other errors pass through unchanged.
  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on PlatformException catch (e) {
      if (e.code == _unsupportedCode) {
        throw UnsupportedError(e.message ?? e.code);
      }
      rethrow;
    }
  }

  static Future<T> _webOnly<T>(String name) =>
      Future.error(UnsupportedError('$name is supported on web only.'));

  @override
  Stream<MapContentGestureContext> get panEvents =>
      _panEvents(instanceName: _channelSuffix);

  @override
  Stream<MapContentGestureContext> get zoomEvents =>
      _zoomEvents(instanceName: _channelSuffix);

  @override
  Stream<MapContentGestureContext> get rotateEvents =>
      _rotateEvents(instanceName: _channelSuffix);

  @override
  Stream<MapContentGestureContext> get pitchEvents =>
      _pitchEvents(instanceName: _channelSuffix);

  // Physical keyboards aren't a native mobile gesture source, so this
  // stream never emits. A broadcast controller (not `Stream.empty()`) keeps
  // it consistent with the interface's "streams are broadcast" contract —
  // `Stream.empty()` is single-subscription and completes immediately,
  // which would throw on a second listener.
  final _keyboardEventsController =
      StreamController<MapKeyboardGestureContext>.broadcast();

  @override
  Stream<MapKeyboardGestureContext> get keyboardEvents =>
      _keyboardEventsController.stream;

  /// Reads each field with its own call. A field that the platform does
  /// not have gets `false`, `0` or null, as the native settings bag did.
  @override
  Future<GesturesSettings> getSettings() async {
    Future<T?> read<T>(Future<T> Function() getter, T? fallback) => getter()
        .then<T?>((value) => value)
        .catchError(
          (Object _) => fallback,
          test: (error) => error is UnsupportedError,
        );

    final rotateEnabled = read(getRotateEnabled, false);
    // The iOS settings bag reports this value from `rotateEnabled`.
    final simultaneousRotateAndPinchToZoomEnabled =
        defaultTargetPlatform == TargetPlatform.iOS
        ? rotateEnabled
        : read(getRotateSimultaneousPinchZoomEnabled, false);
    final pinchToZoomEnabled = read(getZoomPinchEnabled, false);
    final scrollEnabled = read(getPanEnabled, false);
    final pitchEnabled = read(getPitchEnabled, false);
    final scrollMode = read(getPanMode, null);
    final doubleTapToZoomInEnabled = read(
      getZoomDoubleTapToZoomInEnabled,
      false,
    );
    final doubleTouchToZoomOutEnabled = read(
      getZoomDoubleTapToZoomOutEnabled,
      false,
    );
    final quickZoomEnabled = read(getZoomQuickZoomEnabled, false);
    final focalPoint = read(getZoomFocalPoint, null);
    final pinchToZoomDecelerationEnabled = read(
      getZoomPinchDecelerationEnabled,
      false,
    );
    final rotateDecelerationEnabled = read(getRotateDecelerationEnabled, false);
    final scrollDecelerationEnabled = read(getPanDecelerationEnabled, false);
    final increaseRotateThresholdWhenPinchingToZoom = read(
      _getIncreaseRotateThresholdWhenPinchingToZoom,
      false,
    );
    final increasePinchToZoomThresholdWhenRotating = read(
      getZoomIncreasePinchThresholdWhenRotating,
      false,
    );
    final zoomAnimationAmount = read(getZoomDoubleTapZoomAmount, 0.0);
    final pinchPanEnabled = read(getZoomSimultaneousPanEnabled, false);

    // Wait on all reads together, so a failed read does not leave the
    // other futures with an unhandled error.
    await Future.wait<Object?>([
      rotateEnabled,
      simultaneousRotateAndPinchToZoomEnabled,
      pinchToZoomEnabled,
      scrollEnabled,
      pitchEnabled,
      scrollMode,
      doubleTapToZoomInEnabled,
      doubleTouchToZoomOutEnabled,
      quickZoomEnabled,
      focalPoint,
      pinchToZoomDecelerationEnabled,
      rotateDecelerationEnabled,
      scrollDecelerationEnabled,
      increaseRotateThresholdWhenPinchingToZoom,
      increasePinchToZoomThresholdWhenRotating,
      zoomAnimationAmount,
      pinchPanEnabled,
    ]);

    return GesturesSettings(
      rotateEnabled: await rotateEnabled,
      pinchToZoomEnabled: await pinchToZoomEnabled,
      scrollEnabled: await scrollEnabled,
      simultaneousRotateAndPinchToZoomEnabled:
          await simultaneousRotateAndPinchToZoomEnabled,
      pitchEnabled: await pitchEnabled,
      scrollMode: await scrollMode,
      doubleTapToZoomInEnabled: await doubleTapToZoomInEnabled,
      doubleTouchToZoomOutEnabled: await doubleTouchToZoomOutEnabled,
      quickZoomEnabled: await quickZoomEnabled,
      focalPoint: await focalPoint,
      pinchToZoomDecelerationEnabled: await pinchToZoomDecelerationEnabled,
      rotateDecelerationEnabled: await rotateDecelerationEnabled,
      scrollDecelerationEnabled: await scrollDecelerationEnabled,
      increaseRotateThresholdWhenPinchingToZoom:
          await increaseRotateThresholdWhenPinchingToZoom,
      increasePinchToZoomThresholdWhenRotating:
          await increasePinchToZoomThresholdWhenRotating,
      zoomAnimationAmount: await zoomAnimationAmount,
      pinchPanEnabled: await pinchPanEnabled,
    );
  }

  /// Writes each non-null field with its own call. The platform ignores a
  /// field that it does not have, and web-only fields are ignored.
  @override
  Future<void> updateSettings(GesturesSettings settings) async {
    final writes = <Future<void>>[];
    void write<T extends Object>(T? value, Future<void> Function(T) setter) {
      if (value == null) return;
      writes.add(
        setter(
          value,
        ).catchError((Object _) {}, test: (error) => error is UnsupportedError),
      );
    }

    write(settings.rotateEnabled, setRotateEnabled);
    write(settings.pinchToZoomEnabled, setZoomPinchEnabled);
    write(settings.scrollEnabled, setPanEnabled);
    write(
      settings.simultaneousRotateAndPinchToZoomEnabled,
      setRotateSimultaneousPinchZoomEnabled,
    );
    write(settings.pitchEnabled, setPitchEnabled);
    write(settings.scrollMode, setPanMode);
    write(settings.doubleTapToZoomInEnabled, setZoomDoubleTapToZoomInEnabled);
    write(
      settings.doubleTouchToZoomOutEnabled,
      setZoomDoubleTapToZoomOutEnabled,
    );
    write(settings.quickZoomEnabled, setZoomQuickZoomEnabled);
    write(settings.focalPoint, setZoomFocalPoint);
    write(
      settings.pinchToZoomDecelerationEnabled,
      setZoomPinchDecelerationEnabled,
    );
    write(settings.rotateDecelerationEnabled, setRotateDecelerationEnabled);
    write(settings.scrollDecelerationEnabled, setPanDecelerationEnabled);
    write(
      settings.increaseRotateThresholdWhenPinchingToZoom,
      _setIncreaseRotateThresholdWhenPinchingToZoom,
    );
    write(
      settings.increasePinchToZoomThresholdWhenRotating,
      setZoomIncreasePinchThresholdWhenRotating,
    );
    write(settings.zoomAnimationAmount, setZoomDoubleTapZoomAmount);
    write(settings.pinchPanEnabled, setZoomSimultaneousPanEnabled);

    await Future.wait(writes);
  }

  @override
  Future<bool> getPanEnabled() => _guard(_settings.getPanEnabled);

  @override
  Future<void> setPanEnabled(bool value) =>
      _guard(() => _settings.setPanEnabled(value));

  @override
  Future<bool> getPanDecelerationEnabled() =>
      _guard(_settings.getPanDecelerationEnabled);

  @override
  Future<void> setPanDecelerationEnabled(bool value) =>
      _guard(() => _settings.setPanDecelerationEnabled(value));

  @override
  Future<PanMode> getPanMode() => _guard(_settings.getPanMode);

  @override
  Future<void> setPanMode(PanMode value) =>
      _guard(() => _settings.setPanMode(value));

  @override
  Future<bool> getZoomPinchEnabled() => _guard(_settings.getPinchToZoomEnabled);

  @override
  Future<void> setZoomPinchEnabled(bool value) =>
      _guard(() => _settings.setPinchToZoomEnabled(value));

  @override
  Future<bool> getZoomDoubleTapToZoomInEnabled() =>
      _guard(_settings.getDoubleTapToZoomInEnabled);

  @override
  Future<void> setZoomDoubleTapToZoomInEnabled(bool value) =>
      _guard(() => _settings.setDoubleTapToZoomInEnabled(value));

  @override
  Future<bool> getZoomQuickZoomEnabled() =>
      _guard(_settings.getQuickZoomEnabled);

  @override
  Future<void> setZoomQuickZoomEnabled(bool value) =>
      _guard(() => _settings.setQuickZoomEnabled(value));

  @override
  Future<bool> getZoomDoubleTapToZoomOutEnabled() =>
      _guard(_settings.getDoubleTouchToZoomOutEnabled);

  @override
  Future<void> setZoomDoubleTapToZoomOutEnabled(bool value) =>
      _guard(() => _settings.setDoubleTouchToZoomOutEnabled(value));

  @override
  Future<bool> getZoomScrollZoomEnabled() =>
      _webOnly('getZoomScrollZoomEnabled');

  @override
  Future<void> setZoomScrollZoomEnabled(bool value) =>
      _webOnly('setZoomScrollZoomEnabled');

  @override
  Future<bool> getZoomBoxZoomEnabled() => _webOnly('getZoomBoxZoomEnabled');

  @override
  Future<void> setZoomBoxZoomEnabled(bool value) =>
      _webOnly('setZoomBoxZoomEnabled');

  @override
  Future<bool> getZoomPinchDecelerationEnabled() =>
      _guard(_settings.getPinchToZoomDecelerationEnabled);

  @override
  Future<void> setZoomPinchDecelerationEnabled(bool value) =>
      _guard(() => _settings.setPinchToZoomDecelerationEnabled(value));

  @override
  Future<double> getZoomDoubleTapZoomAmount() =>
      _guard(_settings.getZoomAnimationAmount);

  @override
  Future<void> setZoomDoubleTapZoomAmount(double value) =>
      _guard(() => _settings.setZoomAnimationAmount(value));

  @override
  Future<bool> getRotateEnabled() => _guard(_settings.getRotateEnabled);

  @override
  Future<void> setRotateEnabled(bool value) =>
      _guard(() => _settings.setRotateEnabled(value));

  @override
  Future<bool> getRotateDecelerationEnabled() =>
      _guard(_settings.getRotateDecelerationEnabled);

  @override
  Future<void> setRotateDecelerationEnabled(bool value) =>
      _guard(() => _settings.setRotateDecelerationEnabled(value));

  @override
  Future<bool> getPitchEnabled() => _guard(_settings.getPitchEnabled);

  @override
  Future<void> setPitchEnabled(bool value) =>
      _guard(() => _settings.setPitchEnabled(value));

  @override
  Future<bool> getKeyboardPanEnabled() => _webOnly('getKeyboardPanEnabled');

  @override
  Future<void> setKeyboardPanEnabled(bool value) =>
      _webOnly('setKeyboardPanEnabled');

  @override
  Future<bool> getKeyboardZoomEnabled() => _webOnly('getKeyboardZoomEnabled');

  @override
  Future<void> setKeyboardZoomEnabled(bool value) =>
      _webOnly('setKeyboardZoomEnabled');

  @override
  Future<bool> getKeyboardRotateEnabled() =>
      _webOnly('getKeyboardRotateEnabled');

  @override
  Future<void> setKeyboardRotateEnabled(bool value) =>
      _webOnly('setKeyboardRotateEnabled');

  @override
  Future<bool> getKeyboardPitchEnabled() => _webOnly('getKeyboardPitchEnabled');

  @override
  Future<void> setKeyboardPitchEnabled(bool value) =>
      _webOnly('setKeyboardPitchEnabled');

  @override
  Future<ScreenCoordinate?> getZoomFocalPoint() =>
      _guard(_settings.getFocalPoint);

  @override
  Future<void> setZoomFocalPoint(ScreenCoordinate? value) =>
      _guard(() => _settings.setFocalPoint(value));

  @override
  Future<bool> getRotateSimultaneousPinchZoomEnabled() =>
      _guard(_settings.getSimultaneousRotateAndPinchZoomEnabled);

  @override
  Future<void> setRotateSimultaneousPinchZoomEnabled(bool value) =>
      _guard(() => _settings.setSimultaneousRotateAndPinchZoomEnabled(value));

  @override
  Future<bool> getZoomSimultaneousPanEnabled() =>
      _guard(_settings.getPinchPanEnabled);

  @override
  Future<void> setZoomSimultaneousPanEnabled(bool value) =>
      _guard(() => _settings.setPinchPanEnabled(value));

  @override
  Future<bool> getPitchSimultaneousRotateEnabled() =>
      _webOnly('getPitchSimultaneousRotateEnabled');

  @override
  Future<void> setPitchSimultaneousRotateEnabled(bool value) =>
      _webOnly('setPitchSimultaneousRotateEnabled');

  @override
  Future<bool> getZoomIncreasePinchThresholdWhenRotating() =>
      _guard(_settings.getIncreasePinchToZoomThresholdWhenRotating);

  @override
  Future<void> setZoomIncreasePinchThresholdWhenRotating(bool value) => _guard(
    () => _settings.setIncreasePinchToZoomThresholdWhenRotating(value),
  );

  /// Reads the native rotate threshold option. The settings bag uses it.
  Future<bool> _getIncreaseRotateThresholdWhenPinchingToZoom() =>
      _guard(_settings.getIncreaseRotateThresholdWhenPinchingToZoom);

  /// Writes the native rotate threshold option. The settings bag uses it.
  Future<void> _setIncreaseRotateThresholdWhenPinchingToZoom(bool value) =>
      _guard(
        () => _settings.setIncreaseRotateThresholdWhenPinchingToZoom(value),
      );
}
