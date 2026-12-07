// This file is generated.
// ignore_for_file: experimental_member_use
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

/// Web stub. Methods that mutate the map throw [UnsupportedError];
/// the interaction streams are empty broadcast streams so listener
/// registration succeeds with a Cancelable that never fires.
class UnsupportedPolygonAnnotationManagerWeb
    implements PolygonAnnotationManagerPlatformInterface {
  UnsupportedPolygonAnnotationManagerWeb(this.id);

  @override
  final String id;

  Never _unsupported(String method) => throw UnsupportedError(
    'PolygonAnnotationManager.$method is not supported on web. '
    'Add layers and sources directly instead.',
  );

  @override
  Stream<PolygonAnnotationInteractionContext> get tapInteractionStream =>
      Stream<PolygonAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<PolygonAnnotationInteractionContext> get longPressInteractionStream =>
      Stream<PolygonAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<PolygonAnnotationInteractionContext> get dragInteractionStream =>
      Stream<PolygonAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Future<List<PolygonAnnotation>> getAnnotations() =>
      _unsupported('getAnnotations');

  @override
  Future<PolygonAnnotation> create(PolygonAnnotationOptions annotation) =>
      _unsupported('create');

  @override
  Future<List<PolygonAnnotation?>> createMulti(
    List<PolygonAnnotationOptions> annotations,
  ) => _unsupported('createMulti');

  @override
  Future<void> update(PolygonAnnotation annotation) => _unsupported('update');

  @override
  Future<void> delete(PolygonAnnotation annotation) => _unsupported('delete');

  @override
  Future<void> deleteAll() => _unsupported('deleteAll');

  @override
  Future<void> deleteMulti(List<PolygonAnnotation> annotations) =>
      _unsupported('deleteMulti');

  @override
  Future<void> setFillConstructBridgeGuardRail(
    bool fillConstructBridgeGuardRail,
  ) => _unsupported('setFillConstructBridgeGuardRail');

  @override
  Future<bool?> getFillConstructBridgeGuardRail() =>
      _unsupported('getFillConstructBridgeGuardRail');

  @override
  Future<void> setFillElevationReference(
    FillElevationReference fillElevationReference,
  ) => _unsupported('setFillElevationReference');

  @override
  Future<FillElevationReference?> getFillElevationReference() =>
      _unsupported('getFillElevationReference');

  @override
  Future<void> setFillSortKey(double fillSortKey) =>
      _unsupported('setFillSortKey');

  @override
  Future<double?> getFillSortKey() => _unsupported('getFillSortKey');

  @override
  Future<void> setFillAntialias(bool fillAntialias) =>
      _unsupported('setFillAntialias');

  @override
  Future<bool?> getFillAntialias() => _unsupported('getFillAntialias');

  @override
  Future<void> setFillBridgeGuardRailColor(int fillBridgeGuardRailColor) =>
      _unsupported('setFillBridgeGuardRailColor');

  @override
  Future<int?> getFillBridgeGuardRailColor() =>
      _unsupported('getFillBridgeGuardRailColor');

  @override
  Future<void> setFillColor(int fillColor) => _unsupported('setFillColor');

  @override
  Future<int?> getFillColor() => _unsupported('getFillColor');

  @override
  Future<void> setFillEmissiveStrength(double fillEmissiveStrength) =>
      _unsupported('setFillEmissiveStrength');

  @override
  Future<double?> getFillEmissiveStrength() =>
      _unsupported('getFillEmissiveStrength');

  @override
  Future<void> setFillOpacity(double fillOpacity) =>
      _unsupported('setFillOpacity');

  @override
  Future<double?> getFillOpacity() => _unsupported('getFillOpacity');

  @override
  Future<void> setFillOutlineColor(int fillOutlineColor) =>
      _unsupported('setFillOutlineColor');

  @override
  Future<int?> getFillOutlineColor() => _unsupported('getFillOutlineColor');

  @override
  Future<void> setFillPattern(String fillPattern) =>
      _unsupported('setFillPattern');

  @override
  Future<String?> getFillPattern() => _unsupported('getFillPattern');

  @override
  Future<void> setFillTranslate(List<double?> fillTranslate) =>
      _unsupported('setFillTranslate');

  @override
  Future<List<double?>?> getFillTranslate() => _unsupported('getFillTranslate');

  @override
  Future<void> setFillTranslateAnchor(
    FillTranslateAnchor fillTranslateAnchor,
  ) => _unsupported('setFillTranslateAnchor');

  @override
  Future<FillTranslateAnchor?> getFillTranslateAnchor() =>
      _unsupported('getFillTranslateAnchor');

  @override
  Future<void> setFillTunnelStructureColor(int fillTunnelStructureColor) =>
      _unsupported('setFillTunnelStructureColor');

  @override
  Future<int?> getFillTunnelStructureColor() =>
      _unsupported('getFillTunnelStructureColor');

  @override
  Future<void> setFillZOffset(double fillZOffset) =>
      _unsupported('setFillZOffset');

  @override
  Future<double?> getFillZOffset() => _unsupported('getFillZOffset');

  @override
  Future<void> setFillBridgeGuardRailColorUseTheme(
    ColorUseTheme fillBridgeGuardRailColorUseTheme,
  ) => _unsupported('setFillBridgeGuardRailColorUseTheme');

  @override
  Future<ColorUseTheme?> getFillBridgeGuardRailColorUseTheme() =>
      _unsupported('getFillBridgeGuardRailColorUseTheme');

  @override
  Future<void> setFillColorUseTheme(ColorUseTheme fillColorUseTheme) =>
      _unsupported('setFillColorUseTheme');

  @override
  Future<ColorUseTheme?> getFillColorUseTheme() =>
      _unsupported('getFillColorUseTheme');

  @override
  Future<void> setFillOutlineColorUseTheme(
    ColorUseTheme fillOutlineColorUseTheme,
  ) => _unsupported('setFillOutlineColorUseTheme');

  @override
  Future<ColorUseTheme?> getFillOutlineColorUseTheme() =>
      _unsupported('getFillOutlineColorUseTheme');

  @override
  Future<void> setFillTunnelStructureColorUseTheme(
    ColorUseTheme fillTunnelStructureColorUseTheme,
  ) => _unsupported('setFillTunnelStructureColorUseTheme');

  @override
  Future<ColorUseTheme?> getFillTunnelStructureColorUseTheme() =>
      _unsupported('getFillTunnelStructureColorUseTheme');
}
// End of generated file.
