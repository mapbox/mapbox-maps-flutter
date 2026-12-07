import 'dart:typed_data';

import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';
import 'package:meta/meta.dart';

import 'annotation/circle_annotation_manager_web.dart';
import 'annotation/point_annotation_manager_web.dart';
import 'annotation/polygon_annotation_manager_web.dart';
import 'annotation/polyline_annotation_manager_web.dart';

/// Throwing stubs for every [MapboxMapPlatformInterface] sub-interface that
/// the web implementation does not back with Mapbox GL JS.
///
/// They throw [UnsupportedError]: these APIs are not available on web.
///
/// Gestures, the scale bar, the compass, attribution, the logo and indoor
/// (selector + manager) are implemented in their own controllers.

const _annotationsReason = 'add layers and sources directly instead';

UnsupportedError _unsupported(String method, String reason) =>
    UnsupportedError('$method is not supported on web: $reason');

class UnsupportedAnnotationManagerWeb
    implements AnnotationManagerPlatformInterface {
  @override
  Future<PointAnnotationManagerPlatformInterface> createPointAnnotationManager({
    String? id,
    String? below,
  }) async => UnsupportedPointAnnotationManagerWeb(id ?? '');
  @override
  Future<CircleAnnotationManagerPlatformInterface>
  createCircleAnnotationManager({String? id, String? below}) async =>
      UnsupportedCircleAnnotationManagerWeb(id ?? '');
  @override
  Future<PolylineAnnotationManagerPlatformInterface>
  createPolylineAnnotationManager({String? id, String? below}) async =>
      UnsupportedPolylineAnnotationManagerWeb(id ?? '');
  @override
  Future<PolygonAnnotationManagerPlatformInterface>
  createPolygonAnnotationManager({String? id, String? below}) async =>
      UnsupportedPolygonAnnotationManagerWeb(id ?? '');
  @override
  Future<void> removeAnnotationManager(
    BaseAnnotationManagerPlatformInterface manager,
  ) => throw _unsupported(
    'AnnotationManager.removeAnnotationManager',
    _annotationsReason,
  );
  @override
  Future<void> removeAnnotationManagerById(String id) => throw _unsupported(
    'AnnotationManager.removeAnnotationManagerById',
    _annotationsReason,
  );
}

@experimental
class UnsupportedMapRecorderWeb implements MapRecorderPlatformInterface {
  static const _reason = 'debug/replay tool is native-only';
  @override
  Future<void> startRecording({
    int? timeWindow,
    required bool loggingEnabled,
    required bool compressed,
  }) => throw _unsupported('MapRecorder.startRecording', _reason);
  @override
  Future<Uint8List> stopRecording() =>
      throw _unsupported('MapRecorder.stopRecording', _reason);
  @override
  Future<void> replay(
    Uint8List recordedSequence, {
    required int playbackCount,
    required double playbackSpeedMultiplier,
    required bool avoidPlaybackPauses,
  }) => throw _unsupported('MapRecorder.replay', _reason);
  @override
  Future<void> togglePause() =>
      throw _unsupported('MapRecorder.togglePause', _reason);
  @override
  Future<String> getState() =>
      throw _unsupported('MapRecorder.getState', _reason);
}
