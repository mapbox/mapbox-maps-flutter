// This file is generated.
// ignore_for_file: experimental_member_use
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

/// Web stub. Methods that mutate the map throw [UnsupportedError];
/// the interaction streams are empty broadcast streams so listener
/// registration succeeds with a Cancelable that never fires.
class UnsupportedCircleAnnotationManagerWeb
    implements CircleAnnotationManagerPlatformInterface {
  UnsupportedCircleAnnotationManagerWeb(this.id);

  @override
  final String id;

  Never _unsupported(String method) => throw UnsupportedError(
    'CircleAnnotationManager.$method is not supported on web. '
    'Add layers and sources directly instead.',
  );

  @override
  Stream<CircleAnnotationInteractionContext> get tapInteractionStream =>
      Stream<CircleAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<CircleAnnotationInteractionContext> get longPressInteractionStream =>
      Stream<CircleAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<CircleAnnotationInteractionContext> get dragInteractionStream =>
      Stream<CircleAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Future<List<CircleAnnotation>> getAnnotations() =>
      _unsupported('getAnnotations');

  @override
  Future<CircleAnnotation> create(CircleAnnotationOptions annotation) =>
      _unsupported('create');

  @override
  Future<List<CircleAnnotation?>> createMulti(
    List<CircleAnnotationOptions> annotations,
  ) => _unsupported('createMulti');

  @override
  Future<void> update(CircleAnnotation annotation) => _unsupported('update');

  @override
  Future<void> delete(CircleAnnotation annotation) => _unsupported('delete');

  @override
  Future<void> deleteAll() => _unsupported('deleteAll');

  @override
  Future<void> deleteMulti(List<CircleAnnotation> annotations) =>
      _unsupported('deleteMulti');

  @override
  Future<void> setCircleElevationReference(
    CircleElevationReference circleElevationReference,
  ) => _unsupported('setCircleElevationReference');

  @override
  Future<CircleElevationReference?> getCircleElevationReference() =>
      _unsupported('getCircleElevationReference');

  @override
  Future<void> setCircleSortKey(double circleSortKey) =>
      _unsupported('setCircleSortKey');

  @override
  Future<double?> getCircleSortKey() => _unsupported('getCircleSortKey');

  @override
  Future<void> setCircleBlur(double circleBlur) =>
      _unsupported('setCircleBlur');

  @override
  Future<double?> getCircleBlur() => _unsupported('getCircleBlur');

  @override
  Future<void> setCircleColor(int circleColor) =>
      _unsupported('setCircleColor');

  @override
  Future<int?> getCircleColor() => _unsupported('getCircleColor');

  @override
  Future<void> setCircleEmissiveStrength(double circleEmissiveStrength) =>
      _unsupported('setCircleEmissiveStrength');

  @override
  Future<double?> getCircleEmissiveStrength() =>
      _unsupported('getCircleEmissiveStrength');

  @override
  Future<void> setCircleOpacity(double circleOpacity) =>
      _unsupported('setCircleOpacity');

  @override
  Future<double?> getCircleOpacity() => _unsupported('getCircleOpacity');

  @override
  Future<void> setCirclePitchAlignment(
    CirclePitchAlignment circlePitchAlignment,
  ) => _unsupported('setCirclePitchAlignment');

  @override
  Future<CirclePitchAlignment?> getCirclePitchAlignment() =>
      _unsupported('getCirclePitchAlignment');

  @override
  Future<void> setCirclePitchScale(CirclePitchScale circlePitchScale) =>
      _unsupported('setCirclePitchScale');

  @override
  Future<CirclePitchScale?> getCirclePitchScale() =>
      _unsupported('getCirclePitchScale');

  @override
  Future<void> setCircleRadius(double circleRadius) =>
      _unsupported('setCircleRadius');

  @override
  Future<double?> getCircleRadius() => _unsupported('getCircleRadius');

  @override
  Future<void> setCircleStrokeColor(int circleStrokeColor) =>
      _unsupported('setCircleStrokeColor');

  @override
  Future<int?> getCircleStrokeColor() => _unsupported('getCircleStrokeColor');

  @override
  Future<void> setCircleStrokeOpacity(double circleStrokeOpacity) =>
      _unsupported('setCircleStrokeOpacity');

  @override
  Future<double?> getCircleStrokeOpacity() =>
      _unsupported('getCircleStrokeOpacity');

  @override
  Future<void> setCircleStrokeWidth(double circleStrokeWidth) =>
      _unsupported('setCircleStrokeWidth');

  @override
  Future<double?> getCircleStrokeWidth() =>
      _unsupported('getCircleStrokeWidth');

  @override
  Future<void> setCircleTranslate(List<double?> circleTranslate) =>
      _unsupported('setCircleTranslate');

  @override
  Future<List<double?>?> getCircleTranslate() =>
      _unsupported('getCircleTranslate');

  @override
  Future<void> setCircleTranslateAnchor(
    CircleTranslateAnchor circleTranslateAnchor,
  ) => _unsupported('setCircleTranslateAnchor');

  @override
  Future<CircleTranslateAnchor?> getCircleTranslateAnchor() =>
      _unsupported('getCircleTranslateAnchor');

  @override
  Future<void> setCircleColorUseTheme(ColorUseTheme circleColorUseTheme) =>
      _unsupported('setCircleColorUseTheme');

  @override
  Future<ColorUseTheme?> getCircleColorUseTheme() =>
      _unsupported('getCircleColorUseTheme');

  @override
  Future<void> setCircleStrokeColorUseTheme(
    ColorUseTheme circleStrokeColorUseTheme,
  ) => _unsupported('setCircleStrokeColorUseTheme');

  @override
  Future<ColorUseTheme?> getCircleStrokeColorUseTheme() =>
      _unsupported('getCircleStrokeColorUseTheme');
}
// End of generated file.
