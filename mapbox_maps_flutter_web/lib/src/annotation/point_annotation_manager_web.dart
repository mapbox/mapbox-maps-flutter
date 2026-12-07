// This file is generated.
// ignore_for_file: experimental_member_use
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

/// Web stub. Methods that mutate the map throw [UnsupportedError];
/// the interaction streams are empty broadcast streams so listener
/// registration succeeds with a Cancelable that never fires.
class UnsupportedPointAnnotationManagerWeb
    implements PointAnnotationManagerPlatformInterface {
  UnsupportedPointAnnotationManagerWeb(this.id);

  @override
  final String id;

  Never _unsupported(String method) => throw UnsupportedError(
    'PointAnnotationManager.$method is not supported on web. '
    'Add layers and sources directly instead.',
  );

  @override
  Stream<PointAnnotationInteractionContext> get tapInteractionStream =>
      Stream<PointAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<PointAnnotationInteractionContext> get longPressInteractionStream =>
      Stream<PointAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Stream<PointAnnotationInteractionContext> get dragInteractionStream =>
      Stream<PointAnnotationInteractionContext>.empty().asBroadcastStream();

  @override
  Future<List<PointAnnotation>> getAnnotations() =>
      _unsupported('getAnnotations');

  @override
  Future<PointAnnotation> create(PointAnnotationOptions annotation) =>
      _unsupported('create');

  @override
  Future<List<PointAnnotation?>> createMulti(
    List<PointAnnotationOptions> annotations,
  ) => _unsupported('createMulti');

  @override
  Future<void> update(PointAnnotation annotation) => _unsupported('update');

  @override
  Future<void> delete(PointAnnotation annotation) => _unsupported('delete');

  @override
  Future<void> deleteAll() => _unsupported('deleteAll');

  @override
  Future<void> deleteMulti(List<PointAnnotation> annotations) =>
      _unsupported('deleteMulti');

  @override
  Future<void> setIconAllowOverlap(bool iconAllowOverlap) =>
      _unsupported('setIconAllowOverlap');

  @override
  Future<bool?> getIconAllowOverlap() => _unsupported('getIconAllowOverlap');

  @override
  Future<void> setIconAnchor(IconAnchor iconAnchor) =>
      _unsupported('setIconAnchor');

  @override
  Future<IconAnchor?> getIconAnchor() => _unsupported('getIconAnchor');

  @override
  Future<void> setIconIgnorePlacement(bool iconIgnorePlacement) =>
      _unsupported('setIconIgnorePlacement');

  @override
  Future<bool?> getIconIgnorePlacement() =>
      _unsupported('getIconIgnorePlacement');

  @override
  Future<void> setIconImage(String iconImage) => _unsupported('setIconImage');

  @override
  Future<String?> getIconImage() => _unsupported('getIconImage');

  @override
  Future<void> setIconKeepUpright(bool iconKeepUpright) =>
      _unsupported('setIconKeepUpright');

  @override
  Future<bool?> getIconKeepUpright() => _unsupported('getIconKeepUpright');

  @override
  Future<void> setIconOffset(List<double?> iconOffset) =>
      _unsupported('setIconOffset');

  @override
  Future<List<double?>?> getIconOffset() => _unsupported('getIconOffset');

  @override
  Future<void> setIconOptional(bool iconOptional) =>
      _unsupported('setIconOptional');

  @override
  Future<bool?> getIconOptional() => _unsupported('getIconOptional');

  @override
  Future<void> setIconPadding(double iconPadding) =>
      _unsupported('setIconPadding');

  @override
  Future<double?> getIconPadding() => _unsupported('getIconPadding');

  @override
  Future<void> setIconPitchAlignment(IconPitchAlignment iconPitchAlignment) =>
      _unsupported('setIconPitchAlignment');

  @override
  Future<IconPitchAlignment?> getIconPitchAlignment() =>
      _unsupported('getIconPitchAlignment');

  @override
  Future<void> setIconRotate(double iconRotate) =>
      _unsupported('setIconRotate');

  @override
  Future<double?> getIconRotate() => _unsupported('getIconRotate');

  @override
  Future<void> setIconRotationAlignment(
    IconRotationAlignment iconRotationAlignment,
  ) => _unsupported('setIconRotationAlignment');

  @override
  Future<IconRotationAlignment?> getIconRotationAlignment() =>
      _unsupported('getIconRotationAlignment');

  @override
  Future<void> setIconSize(double iconSize) => _unsupported('setIconSize');

  @override
  Future<double?> getIconSize() => _unsupported('getIconSize');

  @override
  Future<void> setIconSizeScaleRange(List<double?> iconSizeScaleRange) =>
      _unsupported('setIconSizeScaleRange');

  @override
  Future<List<double?>?> getIconSizeScaleRange() =>
      _unsupported('getIconSizeScaleRange');

  @override
  Future<void> setIconTextFit(IconTextFit iconTextFit) =>
      _unsupported('setIconTextFit');

  @override
  Future<IconTextFit?> getIconTextFit() => _unsupported('getIconTextFit');

  @override
  Future<void> setIconTextFitPadding(List<double?> iconTextFitPadding) =>
      _unsupported('setIconTextFitPadding');

  @override
  Future<List<double?>?> getIconTextFitPadding() =>
      _unsupported('getIconTextFitPadding');

  @override
  Future<void> setSymbolAvoidEdges(bool symbolAvoidEdges) =>
      _unsupported('setSymbolAvoidEdges');

  @override
  Future<bool?> getSymbolAvoidEdges() => _unsupported('getSymbolAvoidEdges');

  @override
  Future<void> setSymbolElevationReference(
    SymbolElevationReference symbolElevationReference,
  ) => _unsupported('setSymbolElevationReference');

  @override
  Future<SymbolElevationReference?> getSymbolElevationReference() =>
      _unsupported('getSymbolElevationReference');

  @override
  Future<void> setSymbolPlacement(SymbolPlacement symbolPlacement) =>
      _unsupported('setSymbolPlacement');

  @override
  Future<SymbolPlacement?> getSymbolPlacement() =>
      _unsupported('getSymbolPlacement');

  @override
  Future<void> setSymbolSortKey(double symbolSortKey) =>
      _unsupported('setSymbolSortKey');

  @override
  Future<double?> getSymbolSortKey() => _unsupported('getSymbolSortKey');

  @override
  Future<void> setSymbolSpacing(double symbolSpacing) =>
      _unsupported('setSymbolSpacing');

  @override
  Future<double?> getSymbolSpacing() => _unsupported('getSymbolSpacing');

  @override
  Future<void> setSymbolZElevate(bool symbolZElevate) =>
      _unsupported('setSymbolZElevate');

  @override
  Future<bool?> getSymbolZElevate() => _unsupported('getSymbolZElevate');

  @override
  Future<void> setSymbolZOrder(SymbolZOrder symbolZOrder) =>
      _unsupported('setSymbolZOrder');

  @override
  Future<SymbolZOrder?> getSymbolZOrder() => _unsupported('getSymbolZOrder');

  @override
  Future<void> setTextAllowOverlap(bool textAllowOverlap) =>
      _unsupported('setTextAllowOverlap');

  @override
  Future<bool?> getTextAllowOverlap() => _unsupported('getTextAllowOverlap');

  @override
  Future<void> setTextAnchor(TextAnchor textAnchor) =>
      _unsupported('setTextAnchor');

  @override
  Future<TextAnchor?> getTextAnchor() => _unsupported('getTextAnchor');

  @override
  Future<void> setTextField(String textField) => _unsupported('setTextField');

  @override
  Future<String?> getTextField() => _unsupported('getTextField');

  @override
  Future<void> setTextFont(List<String?> textFont) =>
      _unsupported('setTextFont');

  @override
  Future<List<String?>?> getTextFont() => _unsupported('getTextFont');

  @override
  Future<void> setTextIgnorePlacement(bool textIgnorePlacement) =>
      _unsupported('setTextIgnorePlacement');

  @override
  Future<bool?> getTextIgnorePlacement() =>
      _unsupported('getTextIgnorePlacement');

  @override
  Future<void> setTextJustify(TextJustify textJustify) =>
      _unsupported('setTextJustify');

  @override
  Future<TextJustify?> getTextJustify() => _unsupported('getTextJustify');

  @override
  Future<void> setTextKeepUpright(bool textKeepUpright) =>
      _unsupported('setTextKeepUpright');

  @override
  Future<bool?> getTextKeepUpright() => _unsupported('getTextKeepUpright');

  @override
  Future<void> setTextLetterSpacing(double textLetterSpacing) =>
      _unsupported('setTextLetterSpacing');

  @override
  Future<double?> getTextLetterSpacing() =>
      _unsupported('getTextLetterSpacing');

  @override
  Future<void> setTextLineHeight(double textLineHeight) =>
      _unsupported('setTextLineHeight');

  @override
  Future<double?> getTextLineHeight() => _unsupported('getTextLineHeight');

  @override
  Future<void> setTextMaxAngle(double textMaxAngle) =>
      _unsupported('setTextMaxAngle');

  @override
  Future<double?> getTextMaxAngle() => _unsupported('getTextMaxAngle');

  @override
  Future<void> setTextMaxWidth(double textMaxWidth) =>
      _unsupported('setTextMaxWidth');

  @override
  Future<double?> getTextMaxWidth() => _unsupported('getTextMaxWidth');

  @override
  Future<void> setTextOffset(List<double?> textOffset) =>
      _unsupported('setTextOffset');

  @override
  Future<List<double?>?> getTextOffset() => _unsupported('getTextOffset');

  @override
  Future<void> setTextOptional(bool textOptional) =>
      _unsupported('setTextOptional');

  @override
  Future<bool?> getTextOptional() => _unsupported('getTextOptional');

  @override
  Future<void> setTextPadding(double textPadding) =>
      _unsupported('setTextPadding');

  @override
  Future<double?> getTextPadding() => _unsupported('getTextPadding');

  @override
  Future<void> setTextPitchAlignment(TextPitchAlignment textPitchAlignment) =>
      _unsupported('setTextPitchAlignment');

  @override
  Future<TextPitchAlignment?> getTextPitchAlignment() =>
      _unsupported('getTextPitchAlignment');

  @override
  Future<void> setTextRadialOffset(double textRadialOffset) =>
      _unsupported('setTextRadialOffset');

  @override
  Future<double?> getTextRadialOffset() => _unsupported('getTextRadialOffset');

  @override
  Future<void> setTextRotate(double textRotate) =>
      _unsupported('setTextRotate');

  @override
  Future<double?> getTextRotate() => _unsupported('getTextRotate');

  @override
  Future<void> setTextRotationAlignment(
    TextRotationAlignment textRotationAlignment,
  ) => _unsupported('setTextRotationAlignment');

  @override
  Future<TextRotationAlignment?> getTextRotationAlignment() =>
      _unsupported('getTextRotationAlignment');

  @override
  Future<void> setTextSize(double textSize) => _unsupported('setTextSize');

  @override
  Future<double?> getTextSize() => _unsupported('getTextSize');

  @override
  Future<void> setTextSizeScaleRange(List<double?> textSizeScaleRange) =>
      _unsupported('setTextSizeScaleRange');

  @override
  Future<List<double?>?> getTextSizeScaleRange() =>
      _unsupported('getTextSizeScaleRange');

  @override
  Future<void> setTextTransform(TextTransform textTransform) =>
      _unsupported('setTextTransform');

  @override
  Future<TextTransform?> getTextTransform() => _unsupported('getTextTransform');

  @override
  Future<void> setIconColor(int iconColor) => _unsupported('setIconColor');

  @override
  Future<int?> getIconColor() => _unsupported('getIconColor');

  @override
  Future<void> setIconColorBrightnessMax(double iconColorBrightnessMax) =>
      _unsupported('setIconColorBrightnessMax');

  @override
  Future<double?> getIconColorBrightnessMax() =>
      _unsupported('getIconColorBrightnessMax');

  @override
  Future<void> setIconColorBrightnessMin(double iconColorBrightnessMin) =>
      _unsupported('setIconColorBrightnessMin');

  @override
  Future<double?> getIconColorBrightnessMin() =>
      _unsupported('getIconColorBrightnessMin');

  @override
  Future<void> setIconColorContrast(double iconColorContrast) =>
      _unsupported('setIconColorContrast');

  @override
  Future<double?> getIconColorContrast() =>
      _unsupported('getIconColorContrast');

  @override
  Future<void> setIconColorSaturation(double iconColorSaturation) =>
      _unsupported('setIconColorSaturation');

  @override
  Future<double?> getIconColorSaturation() =>
      _unsupported('getIconColorSaturation');

  @override
  Future<void> setIconEmissiveStrength(double iconEmissiveStrength) =>
      _unsupported('setIconEmissiveStrength');

  @override
  Future<double?> getIconEmissiveStrength() =>
      _unsupported('getIconEmissiveStrength');

  @override
  Future<void> setIconHaloBlur(double iconHaloBlur) =>
      _unsupported('setIconHaloBlur');

  @override
  Future<double?> getIconHaloBlur() => _unsupported('getIconHaloBlur');

  @override
  Future<void> setIconHaloColor(int iconHaloColor) =>
      _unsupported('setIconHaloColor');

  @override
  Future<int?> getIconHaloColor() => _unsupported('getIconHaloColor');

  @override
  Future<void> setIconHaloWidth(double iconHaloWidth) =>
      _unsupported('setIconHaloWidth');

  @override
  Future<double?> getIconHaloWidth() => _unsupported('getIconHaloWidth');

  @override
  Future<void> setIconImageCrossFade(double iconImageCrossFade) =>
      _unsupported('setIconImageCrossFade');

  @override
  Future<double?> getIconImageCrossFade() =>
      _unsupported('getIconImageCrossFade');

  @override
  Future<void> setIconOcclusionOpacity(double iconOcclusionOpacity) =>
      _unsupported('setIconOcclusionOpacity');

  @override
  Future<double?> getIconOcclusionOpacity() =>
      _unsupported('getIconOcclusionOpacity');

  @override
  Future<void> setIconOpacity(double iconOpacity) =>
      _unsupported('setIconOpacity');

  @override
  Future<double?> getIconOpacity() => _unsupported('getIconOpacity');

  @override
  Future<void> setIconTranslate(List<double?> iconTranslate) =>
      _unsupported('setIconTranslate');

  @override
  Future<List<double?>?> getIconTranslate() => _unsupported('getIconTranslate');

  @override
  Future<void> setIconTranslateAnchor(
    IconTranslateAnchor iconTranslateAnchor,
  ) => _unsupported('setIconTranslateAnchor');

  @override
  Future<IconTranslateAnchor?> getIconTranslateAnchor() =>
      _unsupported('getIconTranslateAnchor');

  @override
  Future<void> setOcclusionOpacityMode(
    OcclusionOpacityMode occlusionOpacityMode,
  ) => _unsupported('setOcclusionOpacityMode');

  @override
  Future<OcclusionOpacityMode?> getOcclusionOpacityMode() =>
      _unsupported('getOcclusionOpacityMode');

  @override
  Future<void> setSymbolZOffset(double symbolZOffset) =>
      _unsupported('setSymbolZOffset');

  @override
  Future<double?> getSymbolZOffset() => _unsupported('getSymbolZOffset');

  @override
  Future<void> setTextColor(int textColor) => _unsupported('setTextColor');

  @override
  Future<int?> getTextColor() => _unsupported('getTextColor');

  @override
  Future<void> setTextEmissiveStrength(double textEmissiveStrength) =>
      _unsupported('setTextEmissiveStrength');

  @override
  Future<double?> getTextEmissiveStrength() =>
      _unsupported('getTextEmissiveStrength');

  @override
  Future<void> setTextHaloBlur(double textHaloBlur) =>
      _unsupported('setTextHaloBlur');

  @override
  Future<double?> getTextHaloBlur() => _unsupported('getTextHaloBlur');

  @override
  Future<void> setTextHaloColor(int textHaloColor) =>
      _unsupported('setTextHaloColor');

  @override
  Future<int?> getTextHaloColor() => _unsupported('getTextHaloColor');

  @override
  Future<void> setTextHaloWidth(double textHaloWidth) =>
      _unsupported('setTextHaloWidth');

  @override
  Future<double?> getTextHaloWidth() => _unsupported('getTextHaloWidth');

  @override
  Future<void> setTextOcclusionOpacity(double textOcclusionOpacity) =>
      _unsupported('setTextOcclusionOpacity');

  @override
  Future<double?> getTextOcclusionOpacity() =>
      _unsupported('getTextOcclusionOpacity');

  @override
  Future<void> setTextOpacity(double textOpacity) =>
      _unsupported('setTextOpacity');

  @override
  Future<double?> getTextOpacity() => _unsupported('getTextOpacity');

  @override
  Future<void> setTextTranslate(List<double?> textTranslate) =>
      _unsupported('setTextTranslate');

  @override
  Future<List<double?>?> getTextTranslate() => _unsupported('getTextTranslate');

  @override
  Future<void> setTextTranslateAnchor(
    TextTranslateAnchor textTranslateAnchor,
  ) => _unsupported('setTextTranslateAnchor');

  @override
  Future<TextTranslateAnchor?> getTextTranslateAnchor() =>
      _unsupported('getTextTranslateAnchor');

  @override
  Future<void> setIconColorUseTheme(ColorUseTheme iconColorUseTheme) =>
      _unsupported('setIconColorUseTheme');

  @override
  Future<ColorUseTheme?> getIconColorUseTheme() =>
      _unsupported('getIconColorUseTheme');

  @override
  Future<void> setIconHaloColorUseTheme(ColorUseTheme iconHaloColorUseTheme) =>
      _unsupported('setIconHaloColorUseTheme');

  @override
  Future<ColorUseTheme?> getIconHaloColorUseTheme() =>
      _unsupported('getIconHaloColorUseTheme');

  @override
  Future<void> setTextColorUseTheme(ColorUseTheme textColorUseTheme) =>
      _unsupported('setTextColorUseTheme');

  @override
  Future<ColorUseTheme?> getTextColorUseTheme() =>
      _unsupported('getTextColorUseTheme');

  @override
  Future<void> setTextHaloColorUseTheme(ColorUseTheme textHaloColorUseTheme) =>
      _unsupported('setTextHaloColorUseTheme');

  @override
  Future<ColorUseTheme?> getTextHaloColorUseTheme() =>
      _unsupported('getTextHaloColorUseTheme');
}
// End of generated file.
