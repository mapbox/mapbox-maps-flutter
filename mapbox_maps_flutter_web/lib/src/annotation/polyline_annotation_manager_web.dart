// This file is generated.
// ignore_for_file: experimental_member_use
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

/// Web stub. Methods that mutate the map throw [UnsupportedError];
/// the interaction streams are empty broadcast streams so listener
/// registration succeeds with a Cancelable that never fires.
class UnsupportedPolylineAnnotationManagerWeb
    implements PolylineAnnotationManagerPlatformInterface {
  UnsupportedPolylineAnnotationManagerWeb(this.id);

  @override
  final String id;

  Never _unsupported(String method) => throw UnsupportedError(
    'PolylineAnnotationManager.$method is not supported on web. '
    'Add layers and sources directly instead.',
  );

  @override
  Stream<PolylineAnnotationInteractionContext> get tapInteractionStream =>
      Stream<PolylineAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<PolylineAnnotationInteractionContext> get longPressInteractionStream =>
      Stream<PolylineAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<PolylineAnnotationInteractionContext> get dragInteractionStream =>
      Stream<PolylineAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Future<List<PolylineAnnotation>> getAnnotations() =>
      _unsupported('getAnnotations');

  @override
  Future<PolylineAnnotation> create(PolylineAnnotationOptions annotation) =>
      _unsupported('create');

  @override
  Future<List<PolylineAnnotation?>> createMulti(
    List<PolylineAnnotationOptions> annotations,
  ) => _unsupported('createMulti');

  @override
  Future<void> update(PolylineAnnotation annotation) => _unsupported('update');

  @override
  Future<void> delete(PolylineAnnotation annotation) => _unsupported('delete');

  @override
  Future<void> deleteAll() => _unsupported('deleteAll');

  @override
  Future<void> deleteMulti(List<PolylineAnnotation> annotations) =>
      _unsupported('deleteMulti');

  @override
  Future<void> setLineCap(LineCap lineCap) => _unsupported('setLineCap');

  @override
  Future<LineCap?> getLineCap() => _unsupported('getLineCap');

  @override
  Future<void> setLineCrossSlope(double lineCrossSlope) =>
      _unsupported('setLineCrossSlope');

  @override
  Future<double?> getLineCrossSlope() => _unsupported('getLineCrossSlope');

  @override
  Future<void> setLineElevationGroundScale(double lineElevationGroundScale) =>
      _unsupported('setLineElevationGroundScale');

  @override
  Future<double?> getLineElevationGroundScale() =>
      _unsupported('getLineElevationGroundScale');

  @override
  Future<void> setLineElevationReference(
    LineElevationReference lineElevationReference,
  ) => _unsupported('setLineElevationReference');

  @override
  Future<LineElevationReference?> getLineElevationReference() =>
      _unsupported('getLineElevationReference');

  @override
  Future<void> setLineJoin(LineJoin lineJoin) => _unsupported('setLineJoin');

  @override
  Future<LineJoin?> getLineJoin() => _unsupported('getLineJoin');

  @override
  Future<void> setLineMiterLimit(double lineMiterLimit) =>
      _unsupported('setLineMiterLimit');

  @override
  Future<double?> getLineMiterLimit() => _unsupported('getLineMiterLimit');

  @override
  Future<void> setLineRoundLimit(double lineRoundLimit) =>
      _unsupported('setLineRoundLimit');

  @override
  Future<double?> getLineRoundLimit() => _unsupported('getLineRoundLimit');

  @override
  Future<void> setLineSortKey(double lineSortKey) =>
      _unsupported('setLineSortKey');

  @override
  Future<double?> getLineSortKey() => _unsupported('getLineSortKey');

  @override
  Future<void> setLineWidthUnit(LineWidthUnit lineWidthUnit) =>
      _unsupported('setLineWidthUnit');

  @override
  Future<LineWidthUnit?> getLineWidthUnit() => _unsupported('getLineWidthUnit');

  @override
  Future<void> setLineZOffset(double lineZOffset) =>
      _unsupported('setLineZOffset');

  @override
  Future<double?> getLineZOffset() => _unsupported('getLineZOffset');

  @override
  Future<void> setLineBlur(double lineBlur) => _unsupported('setLineBlur');

  @override
  Future<double?> getLineBlur() => _unsupported('getLineBlur');

  @override
  Future<void> setLineBorderColor(int lineBorderColor) =>
      _unsupported('setLineBorderColor');

  @override
  Future<int?> getLineBorderColor() => _unsupported('getLineBorderColor');

  @override
  Future<void> setLineBorderWidth(double lineBorderWidth) =>
      _unsupported('setLineBorderWidth');

  @override
  Future<double?> getLineBorderWidth() => _unsupported('getLineBorderWidth');

  @override
  Future<void> setLineColor(int lineColor) => _unsupported('setLineColor');

  @override
  Future<int?> getLineColor() => _unsupported('getLineColor');

  @override
  Future<void> setLineCutoutFadeWidth(double lineCutoutFadeWidth) =>
      _unsupported('setLineCutoutFadeWidth');

  @override
  Future<double?> getLineCutoutFadeWidth() =>
      _unsupported('getLineCutoutFadeWidth');

  @override
  Future<void> setLineCutoutOpacity(double lineCutoutOpacity) =>
      _unsupported('setLineCutoutOpacity');

  @override
  Future<double?> getLineCutoutOpacity() =>
      _unsupported('getLineCutoutOpacity');

  @override
  Future<void> setLineDasharray(List<double?> lineDasharray) =>
      _unsupported('setLineDasharray');

  @override
  Future<List<double?>?> getLineDasharray() => _unsupported('getLineDasharray');

  @override
  Future<void> setLineDepthOcclusionFactor(double lineDepthOcclusionFactor) =>
      _unsupported('setLineDepthOcclusionFactor');

  @override
  Future<double?> getLineDepthOcclusionFactor() =>
      _unsupported('getLineDepthOcclusionFactor');

  @override
  Future<void> setLineEmissiveStrength(double lineEmissiveStrength) =>
      _unsupported('setLineEmissiveStrength');

  @override
  Future<double?> getLineEmissiveStrength() =>
      _unsupported('getLineEmissiveStrength');

  @override
  Future<void> setLineGapWidth(double lineGapWidth) =>
      _unsupported('setLineGapWidth');

  @override
  Future<double?> getLineGapWidth() => _unsupported('getLineGapWidth');

  @override
  Future<void> setLineOcclusionOpacity(double lineOcclusionOpacity) =>
      _unsupported('setLineOcclusionOpacity');

  @override
  Future<double?> getLineOcclusionOpacity() =>
      _unsupported('getLineOcclusionOpacity');

  @override
  Future<void> setLineOffset(double lineOffset) =>
      _unsupported('setLineOffset');

  @override
  Future<double?> getLineOffset() => _unsupported('getLineOffset');

  @override
  Future<void> setLineOpacity(double lineOpacity) =>
      _unsupported('setLineOpacity');

  @override
  Future<double?> getLineOpacity() => _unsupported('getLineOpacity');

  @override
  Future<void> setLinePattern(String linePattern) =>
      _unsupported('setLinePattern');

  @override
  Future<String?> getLinePattern() => _unsupported('getLinePattern');

  @override
  Future<void> setLineTranslate(List<double?> lineTranslate) =>
      _unsupported('setLineTranslate');

  @override
  Future<List<double?>?> getLineTranslate() => _unsupported('getLineTranslate');

  @override
  Future<void> setLineTranslateAnchor(
    LineTranslateAnchor lineTranslateAnchor,
  ) => _unsupported('setLineTranslateAnchor');

  @override
  Future<LineTranslateAnchor?> getLineTranslateAnchor() =>
      _unsupported('getLineTranslateAnchor');

  @override
  Future<void> setLineTrimColor(int lineTrimColor) =>
      _unsupported('setLineTrimColor');

  @override
  Future<int?> getLineTrimColor() => _unsupported('getLineTrimColor');

  @override
  Future<void> setLineTrimFadeRange(List<double?> lineTrimFadeRange) =>
      _unsupported('setLineTrimFadeRange');

  @override
  Future<List<double?>?> getLineTrimFadeRange() =>
      _unsupported('getLineTrimFadeRange');

  @override
  Future<void> setLineTrimOffset(List<double?> lineTrimOffset) =>
      _unsupported('setLineTrimOffset');

  @override
  Future<List<double?>?> getLineTrimOffset() =>
      _unsupported('getLineTrimOffset');

  @override
  Future<void> setLineWidth(double lineWidth) => _unsupported('setLineWidth');

  @override
  Future<double?> getLineWidth() => _unsupported('getLineWidth');

  @override
  Future<void> setLineBorderColorUseTheme(
    ColorUseTheme lineBorderColorUseTheme,
  ) => _unsupported('setLineBorderColorUseTheme');

  @override
  Future<ColorUseTheme?> getLineBorderColorUseTheme() =>
      _unsupported('getLineBorderColorUseTheme');

  @override
  Future<void> setLineColorUseTheme(ColorUseTheme lineColorUseTheme) =>
      _unsupported('setLineColorUseTheme');

  @override
  Future<ColorUseTheme?> getLineColorUseTheme() =>
      _unsupported('getLineColorUseTheme');

  @override
  Future<void> setLineTrimColorUseTheme(ColorUseTheme lineTrimColorUseTheme) =>
      _unsupported('setLineTrimColorUseTheme');

  @override
  Future<ColorUseTheme?> getLineTrimColorUseTheme() =>
      _unsupported('getLineTrimColorUseTheme');
}
// End of generated file.
