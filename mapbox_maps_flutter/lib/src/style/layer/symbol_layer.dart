// This file is generated.
// ignore_for_file: unused_import, experimental_member_use
import 'dart:convert';

import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';
import 'package:meta/meta.dart';

import '../style_internal.dart';
import '../style_types.dart';
import 'layer.dart';

/// An icon or a text label.
final class SymbolLayer extends Layer {
  SymbolLayer({
    required super.id,
    super.visibility,
    super.visibilityExpression,
    super.filter,
    super.minZoom,
    super.maxZoom,
    super.slot,
    required this.sourceId,
    this.sourceLayer,

    this.iconAllowOverlap,
    this.iconAllowOverlapExpression,
    this.iconAnchor,
    this.iconAnchorExpression,
    this.iconIgnorePlacement,
    this.iconIgnorePlacementExpression,
    this.iconImage,
    this.iconImageExpression,
    this.iconKeepUpright,
    this.iconKeepUprightExpression,
    this.iconOffset,
    this.iconOffsetExpression,
    this.iconOptional,
    this.iconOptionalExpression,
    this.iconPadding,
    this.iconPaddingExpression,
    this.iconPitchAlignment,
    this.iconPitchAlignmentExpression,
    this.iconRotate,
    this.iconRotateExpression,
    this.iconRotationAlignment,
    this.iconRotationAlignmentExpression,
    this.iconSize,
    this.iconSizeExpression,
    this.iconSizeScaleRange,
    this.iconSizeScaleRangeExpression,
    this.iconTextFit,
    this.iconTextFitExpression,
    this.iconTextFitPadding,
    this.iconTextFitPaddingExpression,
    this.symbolAvoidEdges,
    this.symbolAvoidEdgesExpression,
    this.symbolElevationReference,
    this.symbolElevationReferenceExpression,
    this.symbolPlacement,
    this.symbolPlacementExpression,
    this.symbolSortKey,
    this.symbolSortKeyExpression,
    this.symbolSpacing,
    this.symbolSpacingExpression,
    this.symbolZElevate,
    this.symbolZElevateExpression,
    this.symbolZOrder,
    this.symbolZOrderExpression,
    this.textAllowOverlap,
    this.textAllowOverlapExpression,
    this.textAnchor,
    this.textAnchorExpression,
    this.textField,
    this.textFieldExpression,
    this.textFont,
    this.textFontExpression,
    this.textIgnorePlacement,
    this.textIgnorePlacementExpression,
    this.textJustify,
    this.textJustifyExpression,
    this.textKeepUpright,
    this.textKeepUprightExpression,
    this.textLetterSpacing,
    this.textLetterSpacingExpression,
    this.textLineHeight,
    this.textLineHeightExpression,
    this.textMaxAngle,
    this.textMaxAngleExpression,
    this.textMaxWidth,
    this.textMaxWidthExpression,
    this.textOffset,
    this.textOffsetExpression,
    this.textOptional,
    this.textOptionalExpression,
    this.textPadding,
    this.textPaddingExpression,
    this.textPitchAlignment,
    this.textPitchAlignmentExpression,
    this.textRadialOffset,
    this.textRadialOffsetExpression,
    this.textRotate,
    this.textRotateExpression,
    this.textRotationAlignment,
    this.textRotationAlignmentExpression,
    this.textSize,
    this.textSizeExpression,
    this.textSizeScaleRange,
    this.textSizeScaleRangeExpression,
    this.textTransform,
    this.textTransformExpression,
    this.textVariableAnchor,
    this.textVariableAnchorExpression,
    this.textWritingMode,
    this.textWritingModeExpression,
    this.iconColor,
    this.iconColorExpression,
    this.iconColorUseTheme,
    this.iconColorUseThemeExpression,
    this.iconColorBrightnessMax,
    this.iconColorBrightnessMaxExpression,
    this.iconColorBrightnessMin,
    this.iconColorBrightnessMinExpression,
    this.iconColorContrast,
    this.iconColorContrastExpression,
    this.iconColorSaturation,
    this.iconColorSaturationExpression,
    this.iconEmissiveStrength,
    this.iconEmissiveStrengthExpression,
    this.iconHaloBlur,
    this.iconHaloBlurExpression,
    this.iconHaloColor,
    this.iconHaloColorExpression,
    this.iconHaloColorUseTheme,
    this.iconHaloColorUseThemeExpression,
    this.iconHaloWidth,
    this.iconHaloWidthExpression,
    this.iconImageCrossFade,
    this.iconImageCrossFadeExpression,
    this.iconOcclusionOpacity,
    this.iconOcclusionOpacityExpression,
    this.iconOpacity,
    this.iconOpacityExpression,
    this.iconTranslate,
    this.iconTranslateExpression,
    this.iconTranslateAnchor,
    this.iconTranslateAnchorExpression,
    this.occlusionOpacityMode,
    this.occlusionOpacityModeExpression,
    this.symbolZOffset,
    this.symbolZOffsetExpression,
    this.textColor,
    this.textColorExpression,
    this.textColorUseTheme,
    this.textColorUseThemeExpression,
    this.textEmissiveStrength,
    this.textEmissiveStrengthExpression,
    this.textHaloBlur,
    this.textHaloBlurExpression,
    this.textHaloColor,
    this.textHaloColorExpression,
    this.textHaloColorUseTheme,
    this.textHaloColorUseThemeExpression,
    this.textHaloWidth,
    this.textHaloWidthExpression,
    this.textOcclusionOpacity,
    this.textOcclusionOpacityExpression,
    this.textOpacity,
    this.textOpacityExpression,
    this.textTranslate,
    this.textTranslateExpression,
    this.textTranslateAnchor,
    this.textTranslateAnchorExpression,
  });

  @override
  String getType() => "symbol";

  /// The id of the source.
  String sourceId;

  /// A source layer is an individual layer of data within a vector source. A vector source can have multiple source layers.
  String? sourceLayer;

  /// If true, the icon will be visible even if it collides with other previously drawn symbols.
  /// Default value: false.
  bool? iconAllowOverlap;

  /// If true, the icon will be visible even if it collides with other previously drawn symbols.
  /// Default value: false.
  List<Object>? iconAllowOverlapExpression;

  /// Part of the icon placed closest to the anchor.
  /// Default value: "center".
  IconAnchor? iconAnchor;

  /// Part of the icon placed closest to the anchor.
  /// Default value: "center".
  List<Object>? iconAnchorExpression;

  /// If true, other symbols can be visible even if they collide with the icon.
  /// Default value: false.
  bool? iconIgnorePlacement;

  /// If true, other symbols can be visible even if they collide with the icon.
  /// Default value: false.
  List<Object>? iconIgnorePlacementExpression;

  /// Name of image in sprite to use for drawing an image background.
  String? iconImage;

  /// Name of image in sprite to use for drawing an image background.
  List<Object>? iconImageExpression;

  /// If true, the icon may be flipped to prevent it from being rendered upside-down.
  /// Default value: false.
  bool? iconKeepUpright;

  /// If true, the icon may be flipped to prevent it from being rendered upside-down.
  /// Default value: false.
  List<Object>? iconKeepUprightExpression;

  /// Offset distance of icon from its anchor. Positive values indicate right and down, while negative values indicate left and up. Each component is multiplied by the value of `icon-size` to obtain the final offset in pixels. When combined with `icon-rotate` the offset will be as if the rotated direction was up.
  /// Default value: [0,0].
  List<double?>? iconOffset;

  /// Offset distance of icon from its anchor. Positive values indicate right and down, while negative values indicate left and up. Each component is multiplied by the value of `icon-size` to obtain the final offset in pixels. When combined with `icon-rotate` the offset will be as if the rotated direction was up.
  /// Default value: [0,0].
  List<Object>? iconOffsetExpression;

  /// If true, text will display without their corresponding icons when the icon collides with other symbols and the text does not.
  /// Default value: false.
  bool? iconOptional;

  /// If true, text will display without their corresponding icons when the icon collides with other symbols and the text does not.
  /// Default value: false.
  List<Object>? iconOptionalExpression;

  /// Size of the additional area around the icon bounding box used for detecting symbol collisions.
  /// Default value: 2. Minimum value: 0. The unit of iconPadding is in pixels.
  double? iconPadding;

  /// Size of the additional area around the icon bounding box used for detecting symbol collisions.
  /// Default value: 2. Minimum value: 0. The unit of iconPadding is in pixels.
  List<Object>? iconPaddingExpression;

  /// Orientation of icon when map is pitched.
  /// Default value: "auto".
  IconPitchAlignment? iconPitchAlignment;

  /// Orientation of icon when map is pitched.
  /// Default value: "auto".
  List<Object>? iconPitchAlignmentExpression;

  /// Rotates the icon clockwise.
  /// Default value: 0. The unit of iconRotate is in degrees.
  double? iconRotate;

  /// Rotates the icon clockwise.
  /// Default value: 0. The unit of iconRotate is in degrees.
  List<Object>? iconRotateExpression;

  /// In combination with `symbol-placement`, determines the rotation behavior of icons.
  /// Default value: "auto".
  IconRotationAlignment? iconRotationAlignment;

  /// In combination with `symbol-placement`, determines the rotation behavior of icons.
  /// Default value: "auto".
  List<Object>? iconRotationAlignmentExpression;

  /// Scales the original size of the icon by the provided factor. The new pixel size of the image will be the original pixel size multiplied by `icon-size`. 1 is the original size; 3 triples the size of the image.
  /// Default value: 1. Minimum value: 0. The unit of iconSize is in factor of the original icon size.
  double? iconSize;

  /// Scales the original size of the icon by the provided factor. The new pixel size of the image will be the original pixel size multiplied by `icon-size`. 1 is the original size; 3 triples the size of the image.
  /// Default value: 1. Minimum value: 0. The unit of iconSize is in factor of the original icon size.
  List<Object>? iconSizeExpression;

  /// Limits the possible scaling range for `icon-size`, `icon-halo-width`, `icon-halo-blur` properties to be within [min-scale, max-scale]
  /// Default value: [0.8,2]. Minimum value: [0.1,0.1]. Maximum value: [10,10].
  @experimental
  List<double?>? iconSizeScaleRange;

  /// Limits the possible scaling range for `icon-size`, `icon-halo-width`, `icon-halo-blur` properties to be within [min-scale, max-scale]
  /// Default value: [0.8,2]. Minimum value: [0.1,0.1]. Maximum value: [10,10].
  @experimental
  List<Object>? iconSizeScaleRangeExpression;

  /// Scales the icon to fit around the associated text.
  /// Default value: "none".
  IconTextFit? iconTextFit;

  /// Scales the icon to fit around the associated text.
  /// Default value: "none".
  List<Object>? iconTextFitExpression;

  /// Size of the additional area added to dimensions determined by `icon-text-fit`, in clockwise order: top, right, bottom, left.
  /// Default value: [0,0,0,0]. The unit of iconTextFitPadding is in pixels.
  List<double?>? iconTextFitPadding;

  /// Size of the additional area added to dimensions determined by `icon-text-fit`, in clockwise order: top, right, bottom, left.
  /// Default value: [0,0,0,0]. The unit of iconTextFitPadding is in pixels.
  List<Object>? iconTextFitPaddingExpression;

  /// If true, the symbols will not cross tile edges to avoid mutual collisions. Recommended in layers that don't have enough padding in the vector tile to prevent collisions, or if it is a point symbol layer placed after a line symbol layer. When using a client that supports global collision detection, like Mapbox GL JS version 0.42.0 or greater, enabling this property is not needed to prevent clipped labels at tile boundaries.
  /// Default value: false.
  bool? symbolAvoidEdges;

  /// If true, the symbols will not cross tile edges to avoid mutual collisions. Recommended in layers that don't have enough padding in the vector tile to prevent collisions, or if it is a point symbol layer placed after a line symbol layer. When using a client that supports global collision detection, like Mapbox GL JS version 0.42.0 or greater, enabling this property is not needed to prevent clipped labels at tile boundaries.
  /// Default value: false.
  List<Object>? symbolAvoidEdgesExpression;

  /// Selects the base of symbol-elevation.
  /// Default value: "ground".
  @experimental
  SymbolElevationReference? symbolElevationReference;

  /// Selects the base of symbol-elevation.
  /// Default value: "ground".
  @experimental
  List<Object>? symbolElevationReferenceExpression;

  /// Label placement relative to its geometry.
  /// Default value: "point".
  SymbolPlacement? symbolPlacement;

  /// Label placement relative to its geometry.
  /// Default value: "point".
  List<Object>? symbolPlacementExpression;

  /// Sorts features in ascending order based on this value. Features with lower sort keys are drawn and placed first. When `icon-allow-overlap` or `text-allow-overlap` is `false`, features with a lower sort key will have priority during placement. When `icon-allow-overlap` or `text-allow-overlap` is set to `true`, features with a higher sort key will overlap over features with a lower sort key.
  double? symbolSortKey;

  /// Sorts features in ascending order based on this value. Features with lower sort keys are drawn and placed first. When `icon-allow-overlap` or `text-allow-overlap` is `false`, features with a lower sort key will have priority during placement. When `icon-allow-overlap` or `text-allow-overlap` is set to `true`, features with a higher sort key will overlap over features with a lower sort key.
  List<Object>? symbolSortKeyExpression;

  /// Distance between two symbol anchors.
  /// Default value: 250. Minimum value: 1. The unit of symbolSpacing is in pixels.
  double? symbolSpacing;

  /// Distance between two symbol anchors.
  /// Default value: 250. Minimum value: 1. The unit of symbolSpacing is in pixels.
  List<Object>? symbolSpacingExpression;

  /// Position symbol on buildings (both fill extrusions and models) rooftops. In order to have minimal impact on performance, this is supported only when `fill-extrusion-height` is not zoom-dependent and remains unchanged. For fading in buildings when zooming in, fill-extrusion-vertical-scale should be used and symbols would raise with building rooftops. Symbols are sorted by elevation, except in cases when `viewport-y` sorting or `symbol-sort-key` are applied.
  /// Default value: false.
  bool? symbolZElevate;

  /// Position symbol on buildings (both fill extrusions and models) rooftops. In order to have minimal impact on performance, this is supported only when `fill-extrusion-height` is not zoom-dependent and remains unchanged. For fading in buildings when zooming in, fill-extrusion-vertical-scale should be used and symbols would raise with building rooftops. Symbols are sorted by elevation, except in cases when `viewport-y` sorting or `symbol-sort-key` are applied.
  /// Default value: false.
  List<Object>? symbolZElevateExpression;

  /// Determines whether overlapping symbols in the same layer are rendered in the order that they appear in the data source or by their y-position relative to the viewport. To control the order and prioritization of symbols otherwise, use `symbol-sort-key`.
  /// Default value: "auto".
  SymbolZOrder? symbolZOrder;

  /// Determines whether overlapping symbols in the same layer are rendered in the order that they appear in the data source or by their y-position relative to the viewport. To control the order and prioritization of symbols otherwise, use `symbol-sort-key`.
  /// Default value: "auto".
  List<Object>? symbolZOrderExpression;

  /// If true, the text will be visible even if it collides with other previously drawn symbols.
  /// Default value: false.
  bool? textAllowOverlap;

  /// If true, the text will be visible even if it collides with other previously drawn symbols.
  /// Default value: false.
  List<Object>? textAllowOverlapExpression;

  /// Part of the text placed closest to the anchor.
  /// Default value: "center".
  TextAnchor? textAnchor;

  /// Part of the text placed closest to the anchor.
  /// Default value: "center".
  List<Object>? textAnchorExpression;

  /// Value to use for a text label. If a plain `string` is provided, it will be treated as a `formatted` with default/inherited formatting options. SDF images are not supported in formatted text and will be ignored.
  /// Default value: "".
  String? textField;

  /// Value to use for a text label. If a plain `string` is provided, it will be treated as a `formatted` with default/inherited formatting options. SDF images are not supported in formatted text and will be ignored.
  /// Default value: "".
  List<Object>? textFieldExpression;

  /// Font stack to use for displaying text.
  List<String?>? textFont;

  /// Font stack to use for displaying text.
  List<Object>? textFontExpression;

  /// If true, other symbols can be visible even if they collide with the text.
  /// Default value: false.
  bool? textIgnorePlacement;

  /// If true, other symbols can be visible even if they collide with the text.
  /// Default value: false.
  List<Object>? textIgnorePlacementExpression;

  /// Text justification options.
  /// Default value: "center".
  TextJustify? textJustify;

  /// Text justification options.
  /// Default value: "center".
  List<Object>? textJustifyExpression;

  /// If true, the text may be flipped vertically to prevent it from being rendered upside-down.
  /// Default value: true.
  bool? textKeepUpright;

  /// If true, the text may be flipped vertically to prevent it from being rendered upside-down.
  /// Default value: true.
  List<Object>? textKeepUprightExpression;

  /// Text tracking amount.
  /// Default value: 0. The unit of textLetterSpacing is in ems.
  double? textLetterSpacing;

  /// Text tracking amount.
  /// Default value: 0. The unit of textLetterSpacing is in ems.
  List<Object>? textLetterSpacingExpression;

  /// Text leading value for multi-line text.
  /// Default value: 1.2. The unit of textLineHeight is in ems.
  double? textLineHeight;

  /// Text leading value for multi-line text.
  /// Default value: 1.2. The unit of textLineHeight is in ems.
  List<Object>? textLineHeightExpression;

  /// Maximum angle change between adjacent characters.
  /// Default value: 45. The unit of textMaxAngle is in degrees.
  double? textMaxAngle;

  /// Maximum angle change between adjacent characters.
  /// Default value: 45. The unit of textMaxAngle is in degrees.
  List<Object>? textMaxAngleExpression;

  /// The maximum line width for text wrapping.
  /// Default value: 10. Minimum value: 0. The unit of textMaxWidth is in ems.
  double? textMaxWidth;

  /// The maximum line width for text wrapping.
  /// Default value: 10. Minimum value: 0. The unit of textMaxWidth is in ems.
  List<Object>? textMaxWidthExpression;

  /// Offset distance of text from its anchor. Positive values indicate right and down, while negative values indicate left and up. If used with text-variable-anchor, input values will be taken as absolute values. Offsets along the x- and y-axis will be applied automatically based on the anchor position.
  /// Default value: [0,0]. The unit of textOffset is in ems.
  List<double?>? textOffset;

  /// Offset distance of text from its anchor. Positive values indicate right and down, while negative values indicate left and up. If used with text-variable-anchor, input values will be taken as absolute values. Offsets along the x- and y-axis will be applied automatically based on the anchor position.
  /// Default value: [0,0]. The unit of textOffset is in ems.
  List<Object>? textOffsetExpression;

  /// If true, icons will display without their corresponding text when the text collides with other symbols and the icon does not.
  /// Default value: false.
  bool? textOptional;

  /// If true, icons will display without their corresponding text when the text collides with other symbols and the icon does not.
  /// Default value: false.
  List<Object>? textOptionalExpression;

  /// Size of the additional area around the text bounding box used for detecting symbol collisions.
  /// Default value: 2. Minimum value: 0. The unit of textPadding is in pixels.
  double? textPadding;

  /// Size of the additional area around the text bounding box used for detecting symbol collisions.
  /// Default value: 2. Minimum value: 0. The unit of textPadding is in pixels.
  List<Object>? textPaddingExpression;

  /// Orientation of text when map is pitched.
  /// Default value: "auto".
  TextPitchAlignment? textPitchAlignment;

  /// Orientation of text when map is pitched.
  /// Default value: "auto".
  List<Object>? textPitchAlignmentExpression;

  /// Radial offset of text, in the direction of the symbol's anchor. Useful in combination with `text-variable-anchor`, which defaults to using the two-dimensional `text-offset` if present.
  /// Default value: 0. The unit of textRadialOffset is in ems.
  double? textRadialOffset;

  /// Radial offset of text, in the direction of the symbol's anchor. Useful in combination with `text-variable-anchor`, which defaults to using the two-dimensional `text-offset` if present.
  /// Default value: 0. The unit of textRadialOffset is in ems.
  List<Object>? textRadialOffsetExpression;

  /// Rotates the text clockwise.
  /// Default value: 0. The unit of textRotate is in degrees.
  double? textRotate;

  /// Rotates the text clockwise.
  /// Default value: 0. The unit of textRotate is in degrees.
  List<Object>? textRotateExpression;

  /// In combination with `symbol-placement`, determines the rotation behavior of the individual glyphs forming the text.
  /// Default value: "auto".
  TextRotationAlignment? textRotationAlignment;

  /// In combination with `symbol-placement`, determines the rotation behavior of the individual glyphs forming the text.
  /// Default value: "auto".
  List<Object>? textRotationAlignmentExpression;

  /// Font size.
  /// Default value: 16. Minimum value: 0. The unit of textSize is in pixels.
  double? textSize;

  /// Font size.
  /// Default value: 16. Minimum value: 0. The unit of textSize is in pixels.
  List<Object>? textSizeExpression;

  /// Limits the possible scaling range for `text-size`, `text-halo-width`, `text-halo-blur` properties to be within [min-scale, max-scale]
  /// Default value: [0.8,2]. Minimum value: [0.1,0.1]. Maximum value: [10,10].
  @experimental
  List<double?>? textSizeScaleRange;

  /// Limits the possible scaling range for `text-size`, `text-halo-width`, `text-halo-blur` properties to be within [min-scale, max-scale]
  /// Default value: [0.8,2]. Minimum value: [0.1,0.1]. Maximum value: [10,10].
  @experimental
  List<Object>? textSizeScaleRangeExpression;

  /// Specifies how to capitalize text, similar to the CSS `text-transform` property.
  /// Default value: "none".
  TextTransform? textTransform;

  /// Specifies how to capitalize text, similar to the CSS `text-transform` property.
  /// Default value: "none".
  List<Object>? textTransformExpression;

  /// To increase the chance of placing high-priority labels on the map, you can provide an array of `text-anchor` locations: the renderer will attempt to place the label at each location, in order, before moving onto the next label. Use `text-justify: auto` to choose justification based on anchor position. To apply an offset, use the `text-radial-offset` or the two-dimensional `text-offset`. Known issue: at the moment having both `appearances` and `text-variable-anchor` in the same layer doesn't work correctly.
  List<String?>? textVariableAnchor;

  /// To increase the chance of placing high-priority labels on the map, you can provide an array of `text-anchor` locations: the renderer will attempt to place the label at each location, in order, before moving onto the next label. Use `text-justify: auto` to choose justification based on anchor position. To apply an offset, use the `text-radial-offset` or the two-dimensional `text-offset`. Known issue: at the moment having both `appearances` and `text-variable-anchor` in the same layer doesn't work correctly.
  List<Object>? textVariableAnchorExpression;

  /// The property allows control over a symbol's orientation. Note that the property values act as a hint, so that a symbol whose language doesn’t support the provided orientation will be laid out in its natural orientation. Example: English point symbol will be rendered horizontally even if array value contains single 'vertical' enum value. For symbol with point placement, the order of elements in an array define priority order for the placement of an orientation variant. For symbol with line placement, the default text writing mode is either ['horizontal', 'vertical'] or ['vertical', 'horizontal'], the order doesn't affect the placement.
  List<String?>? textWritingMode;

  /// The property allows control over a symbol's orientation. Note that the property values act as a hint, so that a symbol whose language doesn’t support the provided orientation will be laid out in its natural orientation. Example: English point symbol will be rendered horizontally even if array value contains single 'vertical' enum value. For symbol with point placement, the order of elements in an array define priority order for the placement of an orientation variant. For symbol with line placement, the default text writing mode is either ['horizontal', 'vertical'] or ['vertical', 'horizontal'], the order doesn't affect the placement.
  List<Object>? textWritingModeExpression;

  /// The color of the icon. This can only be used with [SDF icons](/help/troubleshooting/using-recolorable-images-in-mapbox-maps/).
  /// Default value: "#000000".
  int? iconColor;

  /// The color of the icon. This can only be used with [SDF icons](/help/troubleshooting/using-recolorable-images-in-mapbox-maps/).
  /// Default value: "#000000".
  List<Object>? iconColorExpression;

  /// Sets if the color theme of the style changes `iconColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? iconColorUseTheme;

  /// Sets if the color theme of the style changes `iconColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? iconColorUseThemeExpression;

  /// Increase or reduce the brightness of the symbols. The value is the maximum brightness.
  /// Default value: 1. Value range: [0, 1]
  double? iconColorBrightnessMax;

  /// Increase or reduce the brightness of the symbols. The value is the maximum brightness.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? iconColorBrightnessMaxExpression;

  /// Increase or reduce the brightness of the symbols. The value is the minimum brightness.
  /// Default value: 0. Value range: [0, 1]
  double? iconColorBrightnessMin;

  /// Increase or reduce the brightness of the symbols. The value is the minimum brightness.
  /// Default value: 0. Value range: [0, 1]
  List<Object>? iconColorBrightnessMinExpression;

  /// Increase or reduce the contrast of the symbol icon.
  /// Default value: 0. Value range: [-1, 1]
  double? iconColorContrast;

  /// Increase or reduce the contrast of the symbol icon.
  /// Default value: 0. Value range: [-1, 1]
  List<Object>? iconColorContrastExpression;

  /// Increase or reduce the saturation of the symbol icon.
  /// Default value: 0. Value range: [-1, 1]
  double? iconColorSaturation;

  /// Increase or reduce the saturation of the symbol icon.
  /// Default value: 0. Value range: [-1, 1]
  List<Object>? iconColorSaturationExpression;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 1. Minimum value: 0. The unit of iconEmissiveStrength is in intensity.
  double? iconEmissiveStrength;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 1. Minimum value: 0. The unit of iconEmissiveStrength is in intensity.
  List<Object>? iconEmissiveStrengthExpression;

  /// Fade out the halo towards the outside.
  /// Default value: 0. Minimum value: 0. The unit of iconHaloBlur is in pixels.
  double? iconHaloBlur;

  /// Fade out the halo towards the outside.
  /// Default value: 0. Minimum value: 0. The unit of iconHaloBlur is in pixels.
  List<Object>? iconHaloBlurExpression;

  /// The color of the icon's halo. Icon halos can only be used with [SDF icons](/help/troubleshooting/using-recolorable-images-in-mapbox-maps/).
  /// Default value: "rgba(0, 0, 0, 0)".
  int? iconHaloColor;

  /// The color of the icon's halo. Icon halos can only be used with [SDF icons](/help/troubleshooting/using-recolorable-images-in-mapbox-maps/).
  /// Default value: "rgba(0, 0, 0, 0)".
  List<Object>? iconHaloColorExpression;

  /// Sets if the color theme of the style changes `iconHaloColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? iconHaloColorUseTheme;

  /// Sets if the color theme of the style changes `iconHaloColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? iconHaloColorUseThemeExpression;

  /// Distance of halo to the icon outline.
  /// Default value: 0. Minimum value: 0. The unit of iconHaloWidth is in pixels.
  double? iconHaloWidth;

  /// Distance of halo to the icon outline.
  /// Default value: 0. Minimum value: 0. The unit of iconHaloWidth is in pixels.
  List<Object>? iconHaloWidthExpression;

  /// Controls the transition progress between the image variants of icon-image. Zero means the first variant is used, one is the second, and in between they are blended together. . Both images should be the same size and have the same type (either raster or vector).
  /// Default value: 0. Value range: [0, 1]
  double? iconImageCrossFade;

  /// Controls the transition progress between the image variants of icon-image. Zero means the first variant is used, one is the second, and in between they are blended together. . Both images should be the same size and have the same type (either raster or vector).
  /// Default value: 0. Value range: [0, 1]
  List<Object>? iconImageCrossFadeExpression;

  /// The opacity at which the icon will be drawn in case of being depth occluded. Absent value means full occlusion against terrain only.
  /// Default value: 0. Value range: [0, 1]
  double? iconOcclusionOpacity;

  /// The opacity at which the icon will be drawn in case of being depth occluded. Absent value means full occlusion against terrain only.
  /// Default value: 0. Value range: [0, 1]
  List<Object>? iconOcclusionOpacityExpression;

  /// The opacity at which the icon will be drawn.
  /// Default value: 1. Value range: [0, 1]
  double? iconOpacity;

  /// The opacity at which the icon will be drawn.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? iconOpacityExpression;

  /// Distance that the icon's anchor is moved from its original placement. Positive values indicate right and down, while negative values indicate left and up.
  /// Default value: [0,0]. The unit of iconTranslate is in pixels.
  List<double?>? iconTranslate;

  /// Distance that the icon's anchor is moved from its original placement. Positive values indicate right and down, while negative values indicate left and up.
  /// Default value: [0,0]. The unit of iconTranslate is in pixels.
  List<Object>? iconTranslateExpression;

  /// Controls the frame of reference for `icon-translate`.
  /// Default value: "map".
  IconTranslateAnchor? iconTranslateAnchor;

  /// Controls the frame of reference for `icon-translate`.
  /// Default value: "map".
  List<Object>? iconTranslateAnchorExpression;

  /// Specify how opacity in case of being occluded should be applied
  /// Default value: "anchor".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  OcclusionOpacityMode? occlusionOpacityMode;

  /// Specify how opacity in case of being occluded should be applied
  /// Default value: "anchor".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  List<Object>? occlusionOpacityModeExpression;

  /// Specifies an uniform elevation from the ground.
  /// Default value: 0. Minimum value: 0. The unit of symbolZOffset is in meters.
  double? symbolZOffset;

  /// Specifies an uniform elevation from the ground.
  /// Default value: 0. Minimum value: 0. The unit of symbolZOffset is in meters.
  List<Object>? symbolZOffsetExpression;

  /// The color with which the text will be drawn.
  /// Default value: "#000000".
  int? textColor;

  /// The color with which the text will be drawn.
  /// Default value: "#000000".
  List<Object>? textColorExpression;

  /// Sets if the color theme of the style changes `textColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? textColorUseTheme;

  /// Sets if the color theme of the style changes `textColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? textColorUseThemeExpression;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 1. Minimum value: 0. The unit of textEmissiveStrength is in intensity.
  double? textEmissiveStrength;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 1. Minimum value: 0. The unit of textEmissiveStrength is in intensity.
  List<Object>? textEmissiveStrengthExpression;

  /// The halo's fadeout distance towards the outside.
  /// Default value: 0. Minimum value: 0. The unit of textHaloBlur is in pixels.
  double? textHaloBlur;

  /// The halo's fadeout distance towards the outside.
  /// Default value: 0. Minimum value: 0. The unit of textHaloBlur is in pixels.
  List<Object>? textHaloBlurExpression;

  /// The color of the text's halo, which helps it stand out from backgrounds.
  /// Default value: "rgba(0, 0, 0, 0)".
  int? textHaloColor;

  /// The color of the text's halo, which helps it stand out from backgrounds.
  /// Default value: "rgba(0, 0, 0, 0)".
  List<Object>? textHaloColorExpression;

  /// Sets if the color theme of the style changes `textHaloColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? textHaloColorUseTheme;

  /// Sets if the color theme of the style changes `textHaloColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? textHaloColorUseThemeExpression;

  /// Distance of halo to the font outline. Max text halo width is 1/4 of the font-size.
  /// Default value: 0. Minimum value: 0. The unit of textHaloWidth is in pixels.
  double? textHaloWidth;

  /// Distance of halo to the font outline. Max text halo width is 1/4 of the font-size.
  /// Default value: 0. Minimum value: 0. The unit of textHaloWidth is in pixels.
  List<Object>? textHaloWidthExpression;

  /// The opacity at which the text will be drawn in case of being depth occluded. Absent value means full occlusion against terrain only.
  /// Default value: 0. Value range: [0, 1]
  double? textOcclusionOpacity;

  /// The opacity at which the text will be drawn in case of being depth occluded. Absent value means full occlusion against terrain only.
  /// Default value: 0. Value range: [0, 1]
  List<Object>? textOcclusionOpacityExpression;

  /// The opacity at which the text will be drawn.
  /// Default value: 1. Value range: [0, 1]
  double? textOpacity;

  /// The opacity at which the text will be drawn.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? textOpacityExpression;

  /// Distance that the text's anchor is moved from its original placement. Positive values indicate right and down, while negative values indicate left and up.
  /// Default value: [0,0]. The unit of textTranslate is in pixels.
  List<double?>? textTranslate;

  /// Distance that the text's anchor is moved from its original placement. Positive values indicate right and down, while negative values indicate left and up.
  /// Default value: [0,0]. The unit of textTranslate is in pixels.
  List<Object>? textTranslateExpression;

  /// Controls the frame of reference for `text-translate`.
  /// Default value: "map".
  TextTranslateAnchor? textTranslateAnchor;

  /// Controls the frame of reference for `text-translate`.
  /// Default value: "map".
  List<Object>? textTranslateAnchorExpression;

  @override
  @internal
  Future<String> encode() async {
    var layout = {};
    if (visibilityExpression != null) {
      layout["visibility"] = visibilityExpression!;
    }
    if (visibility != null) {
      layout["visibility"] = visibility!.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }

    if (iconAllowOverlapExpression != null) {
      layout["icon-allow-overlap"] = iconAllowOverlapExpression;
    }

    if (iconAllowOverlap != null) {
      layout["icon-allow-overlap"] = iconAllowOverlap;
    }
    if (iconAnchorExpression != null) {
      layout["icon-anchor"] = iconAnchorExpression;
    }

    if (iconAnchor != null) {
      layout["icon-anchor"] = iconAnchor?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }
    if (iconIgnorePlacementExpression != null) {
      layout["icon-ignore-placement"] = iconIgnorePlacementExpression;
    }

    if (iconIgnorePlacement != null) {
      layout["icon-ignore-placement"] = iconIgnorePlacement;
    }
    if (iconImageExpression != null) {
      layout["icon-image"] = iconImageExpression;
    }

    if (iconImage != null) {
      layout["icon-image"] = iconImage;
    }
    if (iconKeepUprightExpression != null) {
      layout["icon-keep-upright"] = iconKeepUprightExpression;
    }

    if (iconKeepUpright != null) {
      layout["icon-keep-upright"] = iconKeepUpright;
    }
    if (iconOffsetExpression != null) {
      layout["icon-offset"] = iconOffsetExpression;
    }

    if (iconOffset != null) {
      layout["icon-offset"] = iconOffset;
    }
    if (iconOptionalExpression != null) {
      layout["icon-optional"] = iconOptionalExpression;
    }

    if (iconOptional != null) {
      layout["icon-optional"] = iconOptional;
    }
    if (iconPaddingExpression != null) {
      layout["icon-padding"] = iconPaddingExpression;
    }

    if (iconPadding != null) {
      layout["icon-padding"] = iconPadding;
    }
    if (iconPitchAlignmentExpression != null) {
      layout["icon-pitch-alignment"] = iconPitchAlignmentExpression;
    }

    if (iconPitchAlignment != null) {
      layout["icon-pitch-alignment"] = iconPitchAlignment?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (iconRotateExpression != null) {
      layout["icon-rotate"] = iconRotateExpression;
    }

    if (iconRotate != null) {
      layout["icon-rotate"] = iconRotate;
    }
    if (iconRotationAlignmentExpression != null) {
      layout["icon-rotation-alignment"] = iconRotationAlignmentExpression;
    }

    if (iconRotationAlignment != null) {
      layout["icon-rotation-alignment"] = iconRotationAlignment?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (iconSizeExpression != null) {
      layout["icon-size"] = iconSizeExpression;
    }

    if (iconSize != null) {
      layout["icon-size"] = iconSize;
    }
    if (iconSizeScaleRangeExpression != null) {
      layout["icon-size-scale-range"] = iconSizeScaleRangeExpression;
    }

    if (iconSizeScaleRange != null) {
      layout["icon-size-scale-range"] = iconSizeScaleRange;
    }
    if (iconTextFitExpression != null) {
      layout["icon-text-fit"] = iconTextFitExpression;
    }

    if (iconTextFit != null) {
      layout["icon-text-fit"] = iconTextFit?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }
    if (iconTextFitPaddingExpression != null) {
      layout["icon-text-fit-padding"] = iconTextFitPaddingExpression;
    }

    if (iconTextFitPadding != null) {
      layout["icon-text-fit-padding"] = iconTextFitPadding;
    }
    if (symbolAvoidEdgesExpression != null) {
      layout["symbol-avoid-edges"] = symbolAvoidEdgesExpression;
    }

    if (symbolAvoidEdges != null) {
      layout["symbol-avoid-edges"] = symbolAvoidEdges;
    }
    if (symbolElevationReferenceExpression != null) {
      layout["symbol-elevation-reference"] = symbolElevationReferenceExpression;
    }

    if (symbolElevationReference != null) {
      layout["symbol-elevation-reference"] = symbolElevationReference?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (symbolPlacementExpression != null) {
      layout["symbol-placement"] = symbolPlacementExpression;
    }

    if (symbolPlacement != null) {
      layout["symbol-placement"] = symbolPlacement?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (symbolSortKeyExpression != null) {
      layout["symbol-sort-key"] = symbolSortKeyExpression;
    }

    if (symbolSortKey != null) {
      layout["symbol-sort-key"] = symbolSortKey;
    }
    if (symbolSpacingExpression != null) {
      layout["symbol-spacing"] = symbolSpacingExpression;
    }

    if (symbolSpacing != null) {
      layout["symbol-spacing"] = symbolSpacing;
    }
    if (symbolZElevateExpression != null) {
      layout["symbol-z-elevate"] = symbolZElevateExpression;
    }

    if (symbolZElevate != null) {
      layout["symbol-z-elevate"] = symbolZElevate;
    }
    if (symbolZOrderExpression != null) {
      layout["symbol-z-order"] = symbolZOrderExpression;
    }

    if (symbolZOrder != null) {
      layout["symbol-z-order"] = symbolZOrder?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }
    if (textAllowOverlapExpression != null) {
      layout["text-allow-overlap"] = textAllowOverlapExpression;
    }

    if (textAllowOverlap != null) {
      layout["text-allow-overlap"] = textAllowOverlap;
    }
    if (textAnchorExpression != null) {
      layout["text-anchor"] = textAnchorExpression;
    }

    if (textAnchor != null) {
      layout["text-anchor"] = textAnchor?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }
    if (textFieldExpression != null) {
      layout["text-field"] = textFieldExpression;
    }

    if (textField != null) {
      layout["text-field"] = textField;
    }
    if (textFontExpression != null) {
      layout["text-font"] = textFontExpression;
    }

    if (textFont != null) {
      layout["text-font"] = textFont;
    }
    if (textIgnorePlacementExpression != null) {
      layout["text-ignore-placement"] = textIgnorePlacementExpression;
    }

    if (textIgnorePlacement != null) {
      layout["text-ignore-placement"] = textIgnorePlacement;
    }
    if (textJustifyExpression != null) {
      layout["text-justify"] = textJustifyExpression;
    }

    if (textJustify != null) {
      layout["text-justify"] = textJustify?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }
    if (textKeepUprightExpression != null) {
      layout["text-keep-upright"] = textKeepUprightExpression;
    }

    if (textKeepUpright != null) {
      layout["text-keep-upright"] = textKeepUpright;
    }
    if (textLetterSpacingExpression != null) {
      layout["text-letter-spacing"] = textLetterSpacingExpression;
    }

    if (textLetterSpacing != null) {
      layout["text-letter-spacing"] = textLetterSpacing;
    }
    if (textLineHeightExpression != null) {
      layout["text-line-height"] = textLineHeightExpression;
    }

    if (textLineHeight != null) {
      layout["text-line-height"] = textLineHeight;
    }
    if (textMaxAngleExpression != null) {
      layout["text-max-angle"] = textMaxAngleExpression;
    }

    if (textMaxAngle != null) {
      layout["text-max-angle"] = textMaxAngle;
    }
    if (textMaxWidthExpression != null) {
      layout["text-max-width"] = textMaxWidthExpression;
    }

    if (textMaxWidth != null) {
      layout["text-max-width"] = textMaxWidth;
    }
    if (textOffsetExpression != null) {
      layout["text-offset"] = textOffsetExpression;
    }

    if (textOffset != null) {
      layout["text-offset"] = textOffset;
    }
    if (textOptionalExpression != null) {
      layout["text-optional"] = textOptionalExpression;
    }

    if (textOptional != null) {
      layout["text-optional"] = textOptional;
    }
    if (textPaddingExpression != null) {
      layout["text-padding"] = textPaddingExpression;
    }

    if (textPadding != null) {
      layout["text-padding"] = textPadding;
    }
    if (textPitchAlignmentExpression != null) {
      layout["text-pitch-alignment"] = textPitchAlignmentExpression;
    }

    if (textPitchAlignment != null) {
      layout["text-pitch-alignment"] = textPitchAlignment?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (textRadialOffsetExpression != null) {
      layout["text-radial-offset"] = textRadialOffsetExpression;
    }

    if (textRadialOffset != null) {
      layout["text-radial-offset"] = textRadialOffset;
    }
    if (textRotateExpression != null) {
      layout["text-rotate"] = textRotateExpression;
    }

    if (textRotate != null) {
      layout["text-rotate"] = textRotate;
    }
    if (textRotationAlignmentExpression != null) {
      layout["text-rotation-alignment"] = textRotationAlignmentExpression;
    }

    if (textRotationAlignment != null) {
      layout["text-rotation-alignment"] = textRotationAlignment?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (textSizeExpression != null) {
      layout["text-size"] = textSizeExpression;
    }

    if (textSize != null) {
      layout["text-size"] = textSize;
    }
    if (textSizeScaleRangeExpression != null) {
      layout["text-size-scale-range"] = textSizeScaleRangeExpression;
    }

    if (textSizeScaleRange != null) {
      layout["text-size-scale-range"] = textSizeScaleRange;
    }
    if (textTransformExpression != null) {
      layout["text-transform"] = textTransformExpression;
    }

    if (textTransform != null) {
      layout["text-transform"] = textTransform?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }
    if (textVariableAnchorExpression != null) {
      layout["text-variable-anchor"] = textVariableAnchorExpression;
    }

    if (textVariableAnchor != null) {
      layout["text-variable-anchor"] = textVariableAnchor;
    }
    if (textWritingModeExpression != null) {
      layout["text-writing-mode"] = textWritingModeExpression;
    }

    if (textWritingMode != null) {
      layout["text-writing-mode"] = textWritingMode;
    }
    var paint = {};
    if (iconColorExpression != null) {
      paint["icon-color"] = iconColorExpression;
    } else if (iconColor != null) {
      paint["icon-color"] = iconColor?.toRGBA();
    }

    if (iconColorUseThemeExpression != null) {
      paint["icon-color-use-theme"] = iconColorUseThemeExpression;
    } else if (iconColorUseTheme != null) {
      paint["icon-color-use-theme"] = iconColorUseTheme?.value;
    }

    if (iconColorBrightnessMaxExpression != null) {
      paint["icon-color-brightness-max"] = iconColorBrightnessMaxExpression;
    } else if (iconColorBrightnessMax != null) {
      paint["icon-color-brightness-max"] = iconColorBrightnessMax;
    }

    if (iconColorBrightnessMinExpression != null) {
      paint["icon-color-brightness-min"] = iconColorBrightnessMinExpression;
    } else if (iconColorBrightnessMin != null) {
      paint["icon-color-brightness-min"] = iconColorBrightnessMin;
    }

    if (iconColorContrastExpression != null) {
      paint["icon-color-contrast"] = iconColorContrastExpression;
    } else if (iconColorContrast != null) {
      paint["icon-color-contrast"] = iconColorContrast;
    }

    if (iconColorSaturationExpression != null) {
      paint["icon-color-saturation"] = iconColorSaturationExpression;
    } else if (iconColorSaturation != null) {
      paint["icon-color-saturation"] = iconColorSaturation;
    }

    if (iconEmissiveStrengthExpression != null) {
      paint["icon-emissive-strength"] = iconEmissiveStrengthExpression;
    } else if (iconEmissiveStrength != null) {
      paint["icon-emissive-strength"] = iconEmissiveStrength;
    }

    if (iconHaloBlurExpression != null) {
      paint["icon-halo-blur"] = iconHaloBlurExpression;
    } else if (iconHaloBlur != null) {
      paint["icon-halo-blur"] = iconHaloBlur;
    }

    if (iconHaloColorExpression != null) {
      paint["icon-halo-color"] = iconHaloColorExpression;
    } else if (iconHaloColor != null) {
      paint["icon-halo-color"] = iconHaloColor?.toRGBA();
    }

    if (iconHaloColorUseThemeExpression != null) {
      paint["icon-halo-color-use-theme"] = iconHaloColorUseThemeExpression;
    } else if (iconHaloColorUseTheme != null) {
      paint["icon-halo-color-use-theme"] = iconHaloColorUseTheme?.value;
    }

    if (iconHaloWidthExpression != null) {
      paint["icon-halo-width"] = iconHaloWidthExpression;
    } else if (iconHaloWidth != null) {
      paint["icon-halo-width"] = iconHaloWidth;
    }

    if (iconImageCrossFadeExpression != null) {
      paint["icon-image-cross-fade"] = iconImageCrossFadeExpression;
    } else if (iconImageCrossFade != null) {
      paint["icon-image-cross-fade"] = iconImageCrossFade;
    }

    if (iconOcclusionOpacityExpression != null) {
      paint["icon-occlusion-opacity"] = iconOcclusionOpacityExpression;
    } else if (iconOcclusionOpacity != null) {
      paint["icon-occlusion-opacity"] = iconOcclusionOpacity;
    }

    if (iconOpacityExpression != null) {
      paint["icon-opacity"] = iconOpacityExpression;
    } else if (iconOpacity != null) {
      paint["icon-opacity"] = iconOpacity;
    }

    if (iconTranslateExpression != null) {
      paint["icon-translate"] = iconTranslateExpression;
    } else if (iconTranslate != null) {
      paint["icon-translate"] = iconTranslate;
    }

    if (iconTranslateAnchorExpression != null) {
      paint["icon-translate-anchor"] = iconTranslateAnchorExpression;
    } else if (iconTranslateAnchor != null) {
      paint["icon-translate-anchor"] = iconTranslateAnchor?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }

    if (occlusionOpacityModeExpression != null) {
      paint["occlusion-opacity-mode"] = occlusionOpacityModeExpression;
    } else if (occlusionOpacityMode != null) {
      paint["occlusion-opacity-mode"] = occlusionOpacityMode?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }

    if (symbolZOffsetExpression != null) {
      paint["symbol-z-offset"] = symbolZOffsetExpression;
    } else if (symbolZOffset != null) {
      paint["symbol-z-offset"] = symbolZOffset;
    }

    if (textColorExpression != null) {
      paint["text-color"] = textColorExpression;
    } else if (textColor != null) {
      paint["text-color"] = textColor?.toRGBA();
    }

    if (textColorUseThemeExpression != null) {
      paint["text-color-use-theme"] = textColorUseThemeExpression;
    } else if (textColorUseTheme != null) {
      paint["text-color-use-theme"] = textColorUseTheme?.value;
    }

    if (textEmissiveStrengthExpression != null) {
      paint["text-emissive-strength"] = textEmissiveStrengthExpression;
    } else if (textEmissiveStrength != null) {
      paint["text-emissive-strength"] = textEmissiveStrength;
    }

    if (textHaloBlurExpression != null) {
      paint["text-halo-blur"] = textHaloBlurExpression;
    } else if (textHaloBlur != null) {
      paint["text-halo-blur"] = textHaloBlur;
    }

    if (textHaloColorExpression != null) {
      paint["text-halo-color"] = textHaloColorExpression;
    } else if (textHaloColor != null) {
      paint["text-halo-color"] = textHaloColor?.toRGBA();
    }

    if (textHaloColorUseThemeExpression != null) {
      paint["text-halo-color-use-theme"] = textHaloColorUseThemeExpression;
    } else if (textHaloColorUseTheme != null) {
      paint["text-halo-color-use-theme"] = textHaloColorUseTheme?.value;
    }

    if (textHaloWidthExpression != null) {
      paint["text-halo-width"] = textHaloWidthExpression;
    } else if (textHaloWidth != null) {
      paint["text-halo-width"] = textHaloWidth;
    }

    if (textOcclusionOpacityExpression != null) {
      paint["text-occlusion-opacity"] = textOcclusionOpacityExpression;
    } else if (textOcclusionOpacity != null) {
      paint["text-occlusion-opacity"] = textOcclusionOpacity;
    }

    if (textOpacityExpression != null) {
      paint["text-opacity"] = textOpacityExpression;
    } else if (textOpacity != null) {
      paint["text-opacity"] = textOpacity;
    }

    if (textTranslateExpression != null) {
      paint["text-translate"] = textTranslateExpression;
    } else if (textTranslate != null) {
      paint["text-translate"] = textTranslate;
    }

    if (textTranslateAnchorExpression != null) {
      paint["text-translate-anchor"] = textTranslateAnchorExpression;
    } else if (textTranslateAnchor != null) {
      paint["text-translate-anchor"] = textTranslateAnchor?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }

    var properties = {
      "id": id,
      "source": sourceId,
      "type": getType(),
      "layout": layout,
      "paint": paint,
    };
    if (sourceLayer != null) {
      properties["source-layer"] = sourceLayer!;
    }
    if (minZoom != null) {
      properties["minzoom"] = minZoom!;
    }
    if (maxZoom != null) {
      properties["maxzoom"] = maxZoom!;
    }
    if (slot != null) {
      properties["slot"] = slot!;
    }
    if (filter != null) {
      properties["filter"] = filter!;
    }

    return json.encode(properties);
  }

  static SymbolLayer decode(String properties) {
    var map = json.decode(properties);
    if (map["layout"] == null) {
      map["layout"] = {};
    }
    if (map["paint"] == null) {
      map["paint"] = {};
    }
    return SymbolLayer(
      id: map["id"],
      sourceId: map["source"],
      sourceLayer: map["source-layer"],
      minZoom: map["minzoom"]?.toDouble(),
      maxZoom: map["maxzoom"]?.toDouble(),
      slot: map["slot"],
      visibility: map["layout"]["visibility"] == null
          ? Visibility.VISIBLE
          : Visibility.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["visibility"]),
            ),
      visibilityExpression: styleOptionalCastList(map["layout"]["visibility"]),
      filter: styleOptionalCastList(map["filter"]),
      iconAllowOverlap: styleOptionalCast(map["layout"]["icon-allow-overlap"]),
      iconAllowOverlapExpression: styleOptionalCastList(
        map["layout"]["icon-allow-overlap"],
      ),
      iconAnchor: map["layout"]["icon-anchor"] == null
          ? null
          : IconAnchor.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["icon-anchor"]),
            ),
      iconAnchorExpression: styleOptionalCastList(map["layout"]["icon-anchor"]),
      iconIgnorePlacement: styleOptionalCast(
        map["layout"]["icon-ignore-placement"],
      ),
      iconIgnorePlacementExpression: styleOptionalCastList(
        map["layout"]["icon-ignore-placement"],
      ),
      iconImage: styleOptionalCast(map["layout"]["icon-image"]),
      iconImageExpression: styleOptionalCastList(map["layout"]["icon-image"]),
      iconKeepUpright: styleOptionalCast(map["layout"]["icon-keep-upright"]),
      iconKeepUprightExpression: styleOptionalCastList(
        map["layout"]["icon-keep-upright"],
      ),
      iconOffset: (map["layout"]["icon-offset"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      iconOffsetExpression: styleOptionalCastList(map["layout"]["icon-offset"]),
      iconOptional: styleOptionalCast(map["layout"]["icon-optional"]),
      iconOptionalExpression: styleOptionalCastList(
        map["layout"]["icon-optional"],
      ),
      iconPadding: styleOptionalCast(map["layout"]["icon-padding"]),
      iconPaddingExpression: styleOptionalCastList(
        map["layout"]["icon-padding"],
      ),
      iconPitchAlignment: map["layout"]["icon-pitch-alignment"] == null
          ? null
          : IconPitchAlignment.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["icon-pitch-alignment"]),
            ),
      iconPitchAlignmentExpression: styleOptionalCastList(
        map["layout"]["icon-pitch-alignment"],
      ),
      iconRotate: styleOptionalCast(map["layout"]["icon-rotate"]),
      iconRotateExpression: styleOptionalCastList(map["layout"]["icon-rotate"]),
      iconRotationAlignment: map["layout"]["icon-rotation-alignment"] == null
          ? null
          : IconRotationAlignment.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["icon-rotation-alignment"]),
            ),
      iconRotationAlignmentExpression: styleOptionalCastList(
        map["layout"]["icon-rotation-alignment"],
      ),
      iconSize: styleOptionalCast(map["layout"]["icon-size"]),
      iconSizeExpression: styleOptionalCastList(map["layout"]["icon-size"]),
      iconSizeScaleRange: (map["layout"]["icon-size-scale-range"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      iconSizeScaleRangeExpression: styleOptionalCastList(
        map["layout"]["icon-size-scale-range"],
      ),
      iconTextFit: map["layout"]["icon-text-fit"] == null
          ? null
          : IconTextFit.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["icon-text-fit"]),
            ),
      iconTextFitExpression: styleOptionalCastList(
        map["layout"]["icon-text-fit"],
      ),
      iconTextFitPadding: (map["layout"]["icon-text-fit-padding"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      iconTextFitPaddingExpression: styleOptionalCastList(
        map["layout"]["icon-text-fit-padding"],
      ),
      symbolAvoidEdges: styleOptionalCast(map["layout"]["symbol-avoid-edges"]),
      symbolAvoidEdgesExpression: styleOptionalCastList(
        map["layout"]["symbol-avoid-edges"],
      ),
      symbolElevationReference:
          map["layout"]["symbol-elevation-reference"] == null
          ? null
          : SymbolElevationReference.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["symbol-elevation-reference"]),
            ),
      symbolElevationReferenceExpression: styleOptionalCastList(
        map["layout"]["symbol-elevation-reference"],
      ),
      symbolPlacement: map["layout"]["symbol-placement"] == null
          ? null
          : SymbolPlacement.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["symbol-placement"]),
            ),
      symbolPlacementExpression: styleOptionalCastList(
        map["layout"]["symbol-placement"],
      ),
      symbolSortKey: styleOptionalCast(map["layout"]["symbol-sort-key"]),
      symbolSortKeyExpression: styleOptionalCastList(
        map["layout"]["symbol-sort-key"],
      ),
      symbolSpacing: styleOptionalCast(map["layout"]["symbol-spacing"]),
      symbolSpacingExpression: styleOptionalCastList(
        map["layout"]["symbol-spacing"],
      ),
      symbolZElevate: styleOptionalCast(map["layout"]["symbol-z-elevate"]),
      symbolZElevateExpression: styleOptionalCastList(
        map["layout"]["symbol-z-elevate"],
      ),
      symbolZOrder: map["layout"]["symbol-z-order"] == null
          ? null
          : SymbolZOrder.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["symbol-z-order"]),
            ),
      symbolZOrderExpression: styleOptionalCastList(
        map["layout"]["symbol-z-order"],
      ),
      textAllowOverlap: styleOptionalCast(map["layout"]["text-allow-overlap"]),
      textAllowOverlapExpression: styleOptionalCastList(
        map["layout"]["text-allow-overlap"],
      ),
      textAnchor: map["layout"]["text-anchor"] == null
          ? null
          : TextAnchor.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["text-anchor"]),
            ),
      textAnchorExpression: styleOptionalCastList(map["layout"]["text-anchor"]),
      textField: styleOptionalCast(map["layout"]["text-field"]),
      textFieldExpression: styleOptionalCastList(map["layout"]["text-field"]),
      textFont: (map["layout"]["text-font"] as List?)
          ?.map<String?>((e) => e.toString())
          .toList(),
      textFontExpression: styleOptionalCastList(map["layout"]["text-font"]),
      textIgnorePlacement: styleOptionalCast(
        map["layout"]["text-ignore-placement"],
      ),
      textIgnorePlacementExpression: styleOptionalCastList(
        map["layout"]["text-ignore-placement"],
      ),
      textJustify: map["layout"]["text-justify"] == null
          ? null
          : TextJustify.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["text-justify"]),
            ),
      textJustifyExpression: styleOptionalCastList(
        map["layout"]["text-justify"],
      ),
      textKeepUpright: styleOptionalCast(map["layout"]["text-keep-upright"]),
      textKeepUprightExpression: styleOptionalCastList(
        map["layout"]["text-keep-upright"],
      ),
      textLetterSpacing: styleOptionalCast(
        map["layout"]["text-letter-spacing"],
      ),
      textLetterSpacingExpression: styleOptionalCastList(
        map["layout"]["text-letter-spacing"],
      ),
      textLineHeight: styleOptionalCast(map["layout"]["text-line-height"]),
      textLineHeightExpression: styleOptionalCastList(
        map["layout"]["text-line-height"],
      ),
      textMaxAngle: styleOptionalCast(map["layout"]["text-max-angle"]),
      textMaxAngleExpression: styleOptionalCastList(
        map["layout"]["text-max-angle"],
      ),
      textMaxWidth: styleOptionalCast(map["layout"]["text-max-width"]),
      textMaxWidthExpression: styleOptionalCastList(
        map["layout"]["text-max-width"],
      ),
      textOffset: (map["layout"]["text-offset"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      textOffsetExpression: styleOptionalCastList(map["layout"]["text-offset"]),
      textOptional: styleOptionalCast(map["layout"]["text-optional"]),
      textOptionalExpression: styleOptionalCastList(
        map["layout"]["text-optional"],
      ),
      textPadding: styleOptionalCast(map["layout"]["text-padding"]),
      textPaddingExpression: styleOptionalCastList(
        map["layout"]["text-padding"],
      ),
      textPitchAlignment: map["layout"]["text-pitch-alignment"] == null
          ? null
          : TextPitchAlignment.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["text-pitch-alignment"]),
            ),
      textPitchAlignmentExpression: styleOptionalCastList(
        map["layout"]["text-pitch-alignment"],
      ),
      textRadialOffset: styleOptionalCast(map["layout"]["text-radial-offset"]),
      textRadialOffsetExpression: styleOptionalCastList(
        map["layout"]["text-radial-offset"],
      ),
      textRotate: styleOptionalCast(map["layout"]["text-rotate"]),
      textRotateExpression: styleOptionalCastList(map["layout"]["text-rotate"]),
      textRotationAlignment: map["layout"]["text-rotation-alignment"] == null
          ? null
          : TextRotationAlignment.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["text-rotation-alignment"]),
            ),
      textRotationAlignmentExpression: styleOptionalCastList(
        map["layout"]["text-rotation-alignment"],
      ),
      textSize: styleOptionalCast(map["layout"]["text-size"]),
      textSizeExpression: styleOptionalCastList(map["layout"]["text-size"]),
      textSizeScaleRange: (map["layout"]["text-size-scale-range"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      textSizeScaleRangeExpression: styleOptionalCastList(
        map["layout"]["text-size-scale-range"],
      ),
      textTransform: map["layout"]["text-transform"] == null
          ? null
          : TextTransform.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["text-transform"]),
            ),
      textTransformExpression: styleOptionalCastList(
        map["layout"]["text-transform"],
      ),
      textVariableAnchor: (map["layout"]["text-variable-anchor"] as List?)
          ?.map<String?>((e) => e.toString())
          .toList(),
      textVariableAnchorExpression: styleOptionalCastList(
        map["layout"]["text-variable-anchor"],
      ),
      textWritingMode: (map["layout"]["text-writing-mode"] as List?)
          ?.map<String?>((e) => e.toString())
          .toList(),
      textWritingModeExpression: styleOptionalCastList(
        map["layout"]["text-writing-mode"],
      ),
      iconColor: styleColorFromJson(map["paint"]["icon-color"]),
      iconColorExpression: styleOptionalCastList(map["paint"]["icon-color"]),
      iconColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["icon-color-use-theme"],
      ),
      iconColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["icon-color-use-theme"],
      ),
      iconColorBrightnessMax: styleOptionalCast(
        map["paint"]["icon-color-brightness-max"],
      ),
      iconColorBrightnessMaxExpression: styleOptionalCastList(
        map["paint"]["icon-color-brightness-max"],
      ),
      iconColorBrightnessMin: styleOptionalCast(
        map["paint"]["icon-color-brightness-min"],
      ),
      iconColorBrightnessMinExpression: styleOptionalCastList(
        map["paint"]["icon-color-brightness-min"],
      ),
      iconColorContrast: styleOptionalCast(map["paint"]["icon-color-contrast"]),
      iconColorContrastExpression: styleOptionalCastList(
        map["paint"]["icon-color-contrast"],
      ),
      iconColorSaturation: styleOptionalCast(
        map["paint"]["icon-color-saturation"],
      ),
      iconColorSaturationExpression: styleOptionalCastList(
        map["paint"]["icon-color-saturation"],
      ),
      iconEmissiveStrength: styleOptionalCast(
        map["paint"]["icon-emissive-strength"],
      ),
      iconEmissiveStrengthExpression: styleOptionalCastList(
        map["paint"]["icon-emissive-strength"],
      ),
      iconHaloBlur: styleOptionalCast(map["paint"]["icon-halo-blur"]),
      iconHaloBlurExpression: styleOptionalCastList(
        map["paint"]["icon-halo-blur"],
      ),
      iconHaloColor: styleColorFromJson(map["paint"]["icon-halo-color"]),
      iconHaloColorExpression: styleOptionalCastList(
        map["paint"]["icon-halo-color"],
      ),
      iconHaloColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["icon-halo-color-use-theme"],
      ),
      iconHaloColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["icon-halo-color-use-theme"],
      ),
      iconHaloWidth: styleOptionalCast(map["paint"]["icon-halo-width"]),
      iconHaloWidthExpression: styleOptionalCastList(
        map["paint"]["icon-halo-width"],
      ),
      iconImageCrossFade: styleOptionalCast(
        map["paint"]["icon-image-cross-fade"],
      ),
      iconImageCrossFadeExpression: styleOptionalCastList(
        map["paint"]["icon-image-cross-fade"],
      ),
      iconOcclusionOpacity: styleOptionalCast(
        map["paint"]["icon-occlusion-opacity"],
      ),
      iconOcclusionOpacityExpression: styleOptionalCastList(
        map["paint"]["icon-occlusion-opacity"],
      ),
      iconOpacity: styleOptionalCast(map["paint"]["icon-opacity"]),
      iconOpacityExpression: styleOptionalCastList(
        map["paint"]["icon-opacity"],
      ),
      iconTranslate: (map["paint"]["icon-translate"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      iconTranslateExpression: styleOptionalCastList(
        map["paint"]["icon-translate"],
      ),
      iconTranslateAnchor: map["paint"]["icon-translate-anchor"] == null
          ? null
          : IconTranslateAnchor.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["icon-translate-anchor"]),
            ),
      iconTranslateAnchorExpression: styleOptionalCastList(
        map["paint"]["icon-translate-anchor"],
      ),
      occlusionOpacityMode: map["paint"]["occlusion-opacity-mode"] == null
          ? null
          : OcclusionOpacityMode.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["occlusion-opacity-mode"]),
            ),
      occlusionOpacityModeExpression: styleOptionalCastList(
        map["paint"]["occlusion-opacity-mode"],
      ),
      symbolZOffset: styleOptionalCast(map["paint"]["symbol-z-offset"]),
      symbolZOffsetExpression: styleOptionalCastList(
        map["paint"]["symbol-z-offset"],
      ),
      textColor: styleColorFromJson(map["paint"]["text-color"]),
      textColorExpression: styleOptionalCastList(map["paint"]["text-color"]),
      textColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["text-color-use-theme"],
      ),
      textColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["text-color-use-theme"],
      ),
      textEmissiveStrength: styleOptionalCast(
        map["paint"]["text-emissive-strength"],
      ),
      textEmissiveStrengthExpression: styleOptionalCastList(
        map["paint"]["text-emissive-strength"],
      ),
      textHaloBlur: styleOptionalCast(map["paint"]["text-halo-blur"]),
      textHaloBlurExpression: styleOptionalCastList(
        map["paint"]["text-halo-blur"],
      ),
      textHaloColor: styleColorFromJson(map["paint"]["text-halo-color"]),
      textHaloColorExpression: styleOptionalCastList(
        map["paint"]["text-halo-color"],
      ),
      textHaloColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["text-halo-color-use-theme"],
      ),
      textHaloColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["text-halo-color-use-theme"],
      ),
      textHaloWidth: styleOptionalCast(map["paint"]["text-halo-width"]),
      textHaloWidthExpression: styleOptionalCastList(
        map["paint"]["text-halo-width"],
      ),
      textOcclusionOpacity: styleOptionalCast(
        map["paint"]["text-occlusion-opacity"],
      ),
      textOcclusionOpacityExpression: styleOptionalCastList(
        map["paint"]["text-occlusion-opacity"],
      ),
      textOpacity: styleOptionalCast(map["paint"]["text-opacity"]),
      textOpacityExpression: styleOptionalCastList(
        map["paint"]["text-opacity"],
      ),
      textTranslate: (map["paint"]["text-translate"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      textTranslateExpression: styleOptionalCastList(
        map["paint"]["text-translate"],
      ),
      textTranslateAnchor: map["paint"]["text-translate-anchor"] == null
          ? null
          : TextTranslateAnchor.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["text-translate-anchor"]),
            ),
      textTranslateAnchorExpression: styleOptionalCastList(
        map["paint"]["text-translate-anchor"],
      ),
    );
  }
}

// End of generated file.
