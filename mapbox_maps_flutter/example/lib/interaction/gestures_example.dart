// This page lists every gesture setting on all platforms. It catches the
// UnsupportedError of a setting that the platform does not have and shows
// that setting as unsupported.
// ignore_for_file: mapbox_maps_flutter_lints/unsupported_on_android, mapbox_maps_flutter_lints/unsupported_on_ios, mapbox_maps_flutter_lints/unsupported_on_web

import 'dart:developer';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

import '../scene_scaffold.dart';

/// Which controls panel the scene picker shows.
enum _Tab { settings, events }

class GesturesExample extends StatefulWidget {
  const GesturesExample({super.key});

  @override
  State<GesturesExample> createState() => _GesturesExampleState();
}

class _GesturesExampleState extends State<GesturesExample> {
  MapboxMap? _mapboxMap;

  final _cancelables = <Cancelable>[];

  /// The value of each supported setting. A setting that the platform does
  /// not support has no entry.
  final Map<_Setting<Object?>, Object?> _values = {};
  final Set<_Setting<Object?>> _unsupported = {};
  bool _probed = false;

  static const _maxLogEntries = 200;
  final List<String> _eventLog = [];

  /// The most recent gesture. The HUD shows these while the user touches the
  /// map, which a panel on a phone cannot do.
  String? _lastGesture;
  String? _lastState;
  Point? _lastPoint;
  ScreenCoordinate? _lastTouch;
  int _gestureCount = 0;
  var _tab = _Tab.settings;

  /// One knob for each setting on the gesture objects of
  /// [GesturesSettingsManager], grouped by gesture object.
  static final List<_SettingGroup> _groups = [
    _SettingGroup('Pan', [
      _Setting<bool>(
        'Enabled',
        (g) => g.pan.getEnabled(),
        (g, v) => g.pan.setEnabled(v),
      ),
      _Setting<bool>(
        'Deceleration',
        (g) => g.pan.getDecelerationEnabled(),
        (g, v) => g.pan.setDecelerationEnabled(v),
      ),
      _Setting<PanMode>(
        'Mode',
        (g) => g.pan.getMode(),
        (g, v) => g.pan.setMode(v),
      ),
    ]),
    _SettingGroup('Zoom', [
      _Setting<bool>(
        'Pinch',
        (g) => g.zoom.getPinchEnabled(),
        (g, v) => g.zoom.setPinchEnabled(v),
      ),
      _Setting<bool>(
        'Pinch deceleration',
        (g) => g.zoom.getPinchDecelerationEnabled(),
        (g, v) => g.zoom.setPinchDecelerationEnabled(v),
      ),
      _Setting<bool>(
        'Pan while pinching',
        (g) => g.zoom.getSimultaneousPanEnabled(),
        (g, v) => g.zoom.setSimultaneousPanEnabled(v),
      ),
      _Setting<bool>(
        'Increase pinch threshold when rotating',
        (g) => g.zoom.getIncreasePinchThresholdWhenRotating(),
        (g, v) => g.zoom.setIncreasePinchThresholdWhenRotating(v),
      ),
      _Setting<bool>(
        'Double-tap to zoom in',
        (g) => g.zoom.getDoubleTapToZoomInEnabled(),
        (g, v) => g.zoom.setDoubleTapToZoomInEnabled(v),
      ),
      _Setting<bool>(
        'Double-tap to zoom out',
        (g) => g.zoom.getDoubleTapToZoomOutEnabled(),
        (g, v) => g.zoom.setDoubleTapToZoomOutEnabled(v),
      ),
      _Setting<double>(
        'Double-tap zoom amount',
        (g) => g.zoom.getDoubleTapZoomAmount(),
        (g, v) => g.zoom.setDoubleTapZoomAmount(v),
      ),
      _Setting<bool>(
        'Quick zoom',
        (g) => g.zoom.getQuickZoomEnabled(),
        (g, v) => g.zoom.setQuickZoomEnabled(v),
      ),
      _Setting<bool>(
        'Scroll zoom',
        (g) => g.zoom.getScrollZoomEnabled(),
        (g, v) => g.zoom.setScrollZoomEnabled(v),
      ),
      _Setting<bool>(
        'Box zoom',
        (g) => g.zoom.getBoxZoomEnabled(),
        (g, v) => g.zoom.setBoxZoomEnabled(v),
      ),
      _Setting<ScreenCoordinate?>(
        'Focal point at map center',
        (g) => g.zoom.getFocalPoint(),
        (g, v) => g.zoom.setFocalPoint(v),
      ),
    ]),
    _SettingGroup('Rotate', [
      _Setting<bool>(
        'Enabled',
        (g) => g.rotate.getEnabled(),
        (g, v) => g.rotate.setEnabled(v),
      ),
      _Setting<bool>(
        'Deceleration',
        (g) => g.rotate.getDecelerationEnabled(),
        (g, v) => g.rotate.setDecelerationEnabled(v),
      ),
      _Setting<bool>(
        'Rotate and pinch-zoom together',
        (g) => g.rotate.getSimultaneousPinchZoomEnabled(),
        (g, v) => g.rotate.setSimultaneousPinchZoomEnabled(v),
      ),
    ]),
    _SettingGroup('Pitch', [
      _Setting<bool>(
        'Enabled',
        (g) => g.pitch.getEnabled(),
        (g, v) => g.pitch.setEnabled(v),
      ),
      _Setting<bool>(
        'Pitch with rotate',
        (g) => g.pitch.getSimultaneousRotateEnabled(),
        (g, v) => g.pitch.setSimultaneousRotateEnabled(v),
      ),
    ]),
    _SettingGroup('Keyboard', [
      _Setting<bool>(
        'Pan',
        (g) => g.keyboard.getPanEnabled(),
        (g, v) => g.keyboard.setPanEnabled(v),
      ),
      _Setting<bool>(
        'Zoom',
        (g) => g.keyboard.getZoomEnabled(),
        (g, v) => g.keyboard.setZoomEnabled(v),
      ),
      _Setting<bool>(
        'Rotate',
        (g) => g.keyboard.getRotateEnabled(),
        (g, v) => g.keyboard.setRotateEnabled(v),
      ),
      _Setting<bool>(
        'Pitch',
        (g) => g.keyboard.getPitchEnabled(),
        (g, v) => g.keyboard.setPitchEnabled(v),
      ),
    ]),
  ];

  /// Taps go to the debug console rather than the in-app log, which the
  /// gesture streams below own.
  void _logTap(String label, MapContentGestureContext context) {
    log(
      "$label coordinate: {${context.point.coordinates.lng}, ${context.point.coordinates.lat}}"
      " point: {x: ${context.touchPosition.x}, y: ${context.touchPosition.y}}"
      " state: ${context.gestureState}",
    );
  }

  void _onKeyboard(MapKeyboardGestureContext context) {
    final camera = context.cameraState;
    _appendLog(
      'Keyboard: state=${context.gestureState.name} '
      'zoom=${camera.zoom.toStringAsFixed(2)} '
      'bearing=${camera.bearing.toStringAsFixed(1)} '
      'pitch=${camera.pitch.toStringAsFixed(1)}',
    );
  }

  void _logGesture(String label, MapContentGestureContext context) {
    if (mounted) {
      setState(() {
        _lastGesture = label;
        _lastState = context.gestureState.name;
        _lastPoint = context.point;
        _lastTouch = context.touchPosition;
        _gestureCount++;
      });
    }
    _appendLog(
      '$label: state=${context.gestureState.name} '
      'lng=${context.point.coordinates.lng.toStringAsFixed(5)} '
      'lat=${context.point.coordinates.lat.toStringAsFixed(5)} '
      'point=(${context.touchPosition.x.toStringAsFixed(0)}, '
      '${context.touchPosition.y.toStringAsFixed(0)})',
    );
  }

  void _appendLog(String entry) {
    if (!mounted) return;
    setState(() {
      _eventLog.add(entry);
      if (_eventLog.length > _maxLogEntries) {
        _eventLog.removeRange(0, _eventLog.length - _maxLogEntries);
      }
    });
  }

  void _onMapCreated(MapboxMap mapboxMap) async {
    applyCatalogOrnamentDefaults(context, mapboxMap);
    _mapboxMap = mapboxMap;

    mapboxMap.addInteraction(
      TapInteraction.onMap((context) => _logTap('OnTap', context)),
    );
    if (!kIsWeb) {
      mapboxMap.addInteraction(
        LongTapInteraction.onMap((context) => _logTap('OnLongTap', context)),
      );
    }
    final gestures = mapboxMap.gestures;
    _cancelables.addAll([
      gestures.pan.gestureEvents
          .listen((c) => _logGesture('Pan', c))
          .asCancelable(),
      gestures.zoom.gestureEvents
          .listen((c) => _logGesture('Zoom', c))
          .asCancelable(),
      gestures.rotate.gestureEvents
          .listen((c) => _logGesture('Rotate', c))
          .asCancelable(),
      gestures.pitch.gestureEvents
          .listen((c) => _logGesture('Pitch', c))
          .asCancelable(),
      if (kIsWeb)
        gestures.keyboard.gestureEvents.listen(_onKeyboard).asCancelable(),
    ]);

    await _probeSettings(gestures);
  }

  /// Reads each setting once. A setting whose getter throws
  /// [UnsupportedError] gets a disabled knob.
  Future<void> _probeSettings(GesturesSettingsManager gestures) async {
    final values = <_Setting<Object?>, Object?>{};
    final unsupported = <_Setting<Object?>>{};
    for (final setting in _groups.expand((group) => group.settings)) {
      try {
        values[setting] = await setting.get(gestures);
      } on UnsupportedError {
        unsupported.add(setting);
      }
    }
    if (!mounted) return;
    setState(() {
      _values
        ..clear()
        ..addAll(values);
      _unsupported
        ..clear()
        ..addAll(unsupported);
      _probed = true;
    });
  }

  /// Writes [value], then reads the setting back so the knob shows the
  /// value that the map applied.
  Future<void> _write(_Setting<Object?> setting, Object? value) async {
    final gestures = _mapboxMap?.gestures;
    if (gestures == null) return;
    setState(() => _values[setting] = value);
    await setting.write(gestures, value);
    final applied = await setting.get(gestures);
    if (mounted) setState(() => _values[setting] = applied);
  }

  Future<void> _toggleFocalPoint(
    _Setting<Object?> setting,
    bool centered,
  ) async {
    final map = _mapboxMap;
    if (map == null) return;
    ScreenCoordinate? point;
    if (centered) {
      final size = await map.getSize();
      point = ScreenCoordinate(x: size.width / 2, y: size.height / 2);
    }
    await _write(setting, point);
  }

  @override
  void dispose() {
    for (final cancelable in _cancelables) {
      cancelable.cancel();
    }
    super.dispose();
  }

  Widget _settingsPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in _groups)
          ControlRow(
            label: group.title,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [for (final setting in group.settings) _knob(setting)],
            ),
          ),
      ],
    );
  }

  Widget _knob(_Setting<Object?> setting) {
    final enabled = _probed && !_unsupported.contains(setting);
    final value = _values[setting];
    return switch (setting) {
      _Setting<PanMode>() => _disabledUnless(
        enabled,
        ControlRow(
          label: setting.label,
          child: ControlChoices<PanMode>(
            columns: 3,
            options: const {
              PanMode.HORIZONTAL_AND_VERTICAL: 'Both',
              PanMode.HORIZONTAL: 'Horizontal',
              PanMode.VERTICAL: 'Vertical',
            },
            value: value as PanMode? ?? PanMode.HORIZONTAL_AND_VERTICAL,
            onChanged: (mode) => _write(setting, mode),
          ),
        ),
      ),
      _Setting<double>() => _disabledUnless(
        enabled,
        ControlSlider(
          label: setting.label,
          value: value as double? ?? 1,
          min: 0.5,
          max: 3,
          onChanged: (amount) => setState(() => _values[setting] = amount),
          onChangeEnd: (amount) => _write(setting, amount),
        ),
      ),
      _Setting<ScreenCoordinate?>() => ControlSwitch(
        label: setting.label,
        value: value != null,
        onChanged: enabled
            ? (centered) => _toggleFocalPoint(setting, centered)
            : null,
      ),
      _ => ControlSwitch(
        label: setting.label,
        value: value as bool? ?? false,
        onChanged: enabled ? (on) => _write(setting, on) : null,
      ),
    };
  }

  /// Greys out and blocks input on a control that has no disabled state.
  Widget _disabledUnless(bool enabled, Widget child) {
    if (enabled) return child;
    return IgnorePointer(child: Opacity(opacity: 0.4, child: child));
  }

  Widget _eventLogPanel() {
    if (_eventLog.isEmpty) {
      return const Text(
        'No gesture events yet — pan, zoom, rotate or pitch the map.',
        style: TextStyle(
          fontSize: 11,
          height: 1.4,
          color: MapboxGlass.labelFaint,
        ),
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Newest first, so the latest event is always in view.
        for (final entry in _eventLog.reversed.take(40))
          Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(
              entry,
              style: const TextStyle(
                fontSize: 11,
                color: MapboxGlass.labelMuted,
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    // The log scene gets the pinned strip on a narrow viewport, where a sheet
    // would cover the map the events come from. A wide viewport keeps it in
    // the side panel.
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    final showsLogStrip = _tab == _Tab.events && !isWide;
    final point = _lastPoint;
    final touch = _lastTouch;

    return SceneScaffold(
      log: showsLogStrip ? _eventLog : null,
      logTitle: 'Gesture events',
      scenes: const [
        Scene(
          id: 'settings',
          title: 'Gesture settings',
          subtitle: 'Enable and disable each gesture',
          icon: Icons.tune,
        ),
        Scene(
          id: 'events',
          title: 'Gesture events',
          subtitle: 'Live log of what the map reports',
          icon: Icons.list_alt,
        ),
      ],
      selectedSceneId: _tab.name,
      onSceneSelected: (id) => setState(
        () => _tab = _Tab.values.firstWhere((tab) => tab.name == id),
      ),
      controlsTitle: _tab == _Tab.settings ? 'Gestures' : 'Gesture events',
      controlsSheetSize: ControlsSheetSize.large,
      onSheetExtentChanged: SceneScaffold.defaultOnSheetExtentChanged(
        _mapboxMap,
      ),
      map: Stack(
        fit: StackFit.expand,
        children: [
          MapWidget(
            key: const ValueKey('mapWidget'),
            onMapCreated: _onMapCreated,
          ),
          MapHud(
            title: _lastGesture == null ? 'Touch the map' : 'Latest gesture',
            rows: [
              MapHudRow('gesture', _lastGesture ?? '—', emphasized: true),
              MapHudRow('state', _lastState ?? '—'),
              MapHudRow(
                'lng, lat',
                point == null
                    ? '—'
                    : '${point.coordinates.lng.toStringAsFixed(4)}, '
                          '${point.coordinates.lat.toStringAsFixed(4)}',
              ),
              MapHudRow(
                'screen x, y',
                touch == null
                    ? '—'
                    : '${touch.x.toStringAsFixed(0)}, '
                          '${touch.y.toStringAsFixed(0)}',
              ),
              MapHudRow('events', '$_gestureCount'),
            ],
          ),
        ],
      ),
      controlsBuilder: () => [
        if (_tab == _Tab.settings)
          _settingsPanel()
        else if (!showsLogStrip)
          _eventLogPanel(),
      ],
    );
  }
}

/// The settings of one gesture object, under a title.
class _SettingGroup {
  const _SettingGroup(this.title, this.settings);

  final String title;
  final List<_Setting<Object?>> settings;
}

/// A gesture setting with its getter and setter.
class _Setting<T> {
  const _Setting(this.label, this.get, this.set);

  final String label;
  final Future<T> Function(GesturesSettingsManager gestures) get;
  final Future<void> Function(GesturesSettingsManager gestures, T value) set;

  /// Calls [set] with [value] cast to [T]. The list of settings stores
  /// `_Setting<Object?>`, so callers cannot call [set] directly.
  Future<void> write(GesturesSettingsManager gestures, Object? value) =>
      set(gestures, value as T);
}
