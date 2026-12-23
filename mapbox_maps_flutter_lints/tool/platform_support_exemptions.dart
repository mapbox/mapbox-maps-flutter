const _managerObject =
    'The web factory returns a manager object. Each method of the object throws '
    'UnsupportedError.';

const _emptyStream =
    'The web stream is empty, so the registration of a listener does not throw.';

/// The APIs whose web contract finding the platform support check does not
/// report.
///
/// The key is the qualified name of the API, as the `check` command prints it.
/// The value tells what the API does on web. It is the reason that the finding
/// is not an error, and the matrix shows it as the web behavior of the API.
///
/// Add an entry only when the annotation is correct and the rule cannot see
/// it, for example when a web member writes a log message and does not throw.
const platformSupportExemptions = <String, String>{
  'AnnotationManager.createCircleAnnotationManager': _managerObject,
  'AnnotationManager.createPointAnnotationManager': _managerObject,
  'AnnotationManager.createPolygonAnnotationManager': _managerObject,
  'AnnotationManager.createPolylineAnnotationManager': _managerObject,
  'BaseAnnotationManager.id':
      'The web manager object has an id. Each method of the object throws '
      'UnsupportedError.',
  'CircleAnnotationManager.dragEvents': _emptyStream,
  'CircleAnnotationManager.longPressEvents': _emptyStream,
  'CircleAnnotationManager.tapEvents': _emptyStream,
  'PointAnnotationManager.dragEvents': _emptyStream,
  'PointAnnotationManager.longPressEvents': _emptyStream,
  'PointAnnotationManager.tapEvents': _emptyStream,
  'PolygonAnnotationManager.dragEvents': _emptyStream,
  'PolygonAnnotationManager.longPressEvents': _emptyStream,
  'PolygonAnnotationManager.tapEvents': _emptyStream,
  'PolylineAnnotationManager.dragEvents': _emptyStream,
  'PolylineAnnotationManager.longPressEvents': _emptyStream,
  'PolylineAnnotationManager.tapEvents': _emptyStream,
  'MapboxMap.setSnapshotLegacyMode':
      'The web member has no effect, because web has no legacy snapshot mode.',
};

const _iosCameraAnimation =
    'iOS does not have this camera animation. The call throws '
    'PlatformException, not UnsupportedError.';

/// The APIs that the Patrol platform support test does not call.
///
/// The key is the qualified name of an API that Android or iOS does not
/// support. The value is the reason that the test does not call it, for
/// example that the call has no effect and does not throw, or that it throws
/// an error of a different type. The `check` command does not ask for a call
/// table entry for these APIs.
/// The matrix shows the value as the behavior of the API on the mobile
/// platforms that do not support it.
const platformSupportNotCallable = <String, String>{
  'MapboxMap.moveBy': _iosCameraAnimation,
  'MapboxMap.pitchBy': _iosCameraAnimation,
  'MapboxMap.rotateBy': _iosCameraAnimation,
  'MapboxMap.scaleBy': _iosCameraAnimation,
  'MapboxMap.setSnapshotLegacyMode':
      'iOS has no legacy snapshot mode. The call has no effect and does not throw.',
  'MapboxMapsOptions.getAssetPath':
      'Android has no asset path. The call returns an empty string and does not throw.',
  'MapboxMapsOptions.setAssetPath':
      'Android has no asset path. The call has no effect and does not throw.',
};
