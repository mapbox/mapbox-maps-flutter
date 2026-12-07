// This file is generated.
// ignore_for_file: unused_import, experimental_member_use
import 'dart:convert';

import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';
import 'package:meta/meta.dart';

import '../style_internal.dart';
import '../style_types.dart';
import 'layer.dart';

/// A stroked line.
final class LineLayer extends Layer {
  LineLayer({
    required super.id,
    super.visibility,
    super.visibilityExpression,
    super.filter,
    super.minZoom,
    super.maxZoom,
    super.slot,
    required this.sourceId,
    this.sourceLayer,

    this.lineCap,
    this.lineCapExpression,
    this.lineCrossSlope,
    this.lineCrossSlopeExpression,
    this.lineElevationGroundScale,
    this.lineElevationGroundScaleExpression,
    this.lineElevationReference,
    this.lineElevationReferenceExpression,
    this.lineJoin,
    this.lineJoinExpression,
    this.lineMiterLimit,
    this.lineMiterLimitExpression,
    this.lineRoundLimit,
    this.lineRoundLimitExpression,
    this.lineSortKey,
    this.lineSortKeyExpression,
    this.lineWidthUnit,
    this.lineWidthUnitExpression,
    this.lineZOffset,
    this.lineZOffsetExpression,
    this.lineBlur,
    this.lineBlurExpression,
    this.lineBorderColor,
    this.lineBorderColorExpression,
    this.lineBorderColorUseTheme,
    this.lineBorderColorUseThemeExpression,
    this.lineBorderGradient,
    this.lineBorderGradientExpression,
    this.lineBorderGradientUseTheme,
    this.lineBorderGradientUseThemeExpression,
    this.lineBorderWidth,
    this.lineBorderWidthExpression,
    this.lineColor,
    this.lineColorExpression,
    this.lineColorUseTheme,
    this.lineColorUseThemeExpression,
    this.lineCutoutFadeWidth,
    this.lineCutoutFadeWidthExpression,
    this.lineCutoutOpacity,
    this.lineCutoutOpacityExpression,
    this.lineDasharray,
    this.lineDasharrayExpression,
    this.lineDepthOcclusionFactor,
    this.lineDepthOcclusionFactorExpression,
    this.lineEmissiveStrength,
    this.lineEmissiveStrengthExpression,
    this.lineGapWidth,
    this.lineGapWidthExpression,
    this.lineGradient,
    this.lineGradientExpression,
    this.lineGradientUseTheme,
    this.lineGradientUseThemeExpression,
    this.lineOcclusionOpacity,
    this.lineOcclusionOpacityExpression,
    this.lineOffset,
    this.lineOffsetExpression,
    this.lineOpacity,
    this.lineOpacityExpression,
    this.linePattern,
    this.linePatternExpression,
    this.linePatternCrossFade,
    this.linePatternCrossFadeExpression,
    this.lineTranslate,
    this.lineTranslateExpression,
    this.lineTranslateAnchor,
    this.lineTranslateAnchorExpression,
    this.lineTrimColor,
    this.lineTrimColorExpression,
    this.lineTrimColorUseTheme,
    this.lineTrimColorUseThemeExpression,
    this.lineTrimFadeRange,
    this.lineTrimFadeRangeExpression,
    this.lineTrimOffset,
    this.lineTrimOffsetExpression,
    this.lineWidth,
    this.lineWidthExpression,
  });

  @override
  String getType() => "line";

  /// The id of the source.
  String sourceId;

  /// A source layer is an individual layer of data within a vector source. A vector source can have multiple source layers.
  String? sourceLayer;

  /// The display of line endings.
  /// Default value: "butt".
  LineCap? lineCap;

  /// The display of line endings.
  /// Default value: "butt".
  List<Object>? lineCapExpression;

  /// Defines the slope of an elevated line. A value of 0 creates a horizontal line. A value of 1 creates a vertical line. Other values are currently not supported. If undefined, the line follows the terrain slope. This is an experimental property with some known issues:
  ///  - Vertical lines don't support line caps
  ///  - `line-join: round` is not supported with this property
  @experimental
  double? lineCrossSlope;

  /// Defines the slope of an elevated line. A value of 0 creates a horizontal line. A value of 1 creates a vertical line. Other values are currently not supported. If undefined, the line follows the terrain slope. This is an experimental property with some known issues:
  ///  - Vertical lines don't support line caps
  ///  - `line-join: round` is not supported with this property
  @experimental
  List<Object>? lineCrossSlopeExpression;

  /// Controls how much the elevation of lines with `line-elevation-reference` set to `sea` scales with terrain exaggeration. A value of 0 keeps the line at a fixed altitude above sea level. A value of 1 scales the elevation proportionally with terrain exaggeration.
  /// Default value: 0. Value range: [0, 1]
  double? lineElevationGroundScale;

  /// Controls how much the elevation of lines with `line-elevation-reference` set to `sea` scales with terrain exaggeration. A value of 0 keeps the line at a fixed altitude above sea level. A value of 1 scales the elevation proportionally with terrain exaggeration.
  /// Default value: 0. Value range: [0, 1]
  List<Object>? lineElevationGroundScaleExpression;

  /// Selects the base of line-elevation. Some modes might require precomputed elevation data in the tileset.
  /// Default value: "none".
  LineElevationReference? lineElevationReference;

  /// Selects the base of line-elevation. Some modes might require precomputed elevation data in the tileset.
  /// Default value: "none".
  List<Object>? lineElevationReferenceExpression;

  /// The display of lines when joining.
  /// Default value: "miter".
  LineJoin? lineJoin;

  /// The display of lines when joining.
  /// Default value: "miter".
  List<Object>? lineJoinExpression;

  /// Used to automatically convert miter joins to bevel joins for sharp angles.
  /// Default value: 2.
  double? lineMiterLimit;

  /// Used to automatically convert miter joins to bevel joins for sharp angles.
  /// Default value: 2.
  List<Object>? lineMiterLimitExpression;

  /// Used to automatically convert round joins to miter joins for shallow angles.
  /// Default value: 1.05.
  double? lineRoundLimit;

  /// Used to automatically convert round joins to miter joins for shallow angles.
  /// Default value: 1.05.
  List<Object>? lineRoundLimitExpression;

  /// Sorts features in ascending order based on this value. Features with a higher sort key will appear above features with a lower sort key.
  double? lineSortKey;

  /// Sorts features in ascending order based on this value. Features with a higher sort key will appear above features with a lower sort key.
  List<Object>? lineSortKeyExpression;

  /// Selects the unit of line-width. The same unit is automatically used for line-blur and line-offset. Note: This is an experimental property and might be removed in a future release.
  /// Default value: "pixels".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  LineWidthUnit? lineWidthUnit;

  /// Selects the unit of line-width. The same unit is automatically used for line-blur and line-offset. Note: This is an experimental property and might be removed in a future release.
  /// Default value: "pixels".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? lineWidthUnitExpression;

  /// Vertical offset from ground. Not supported for globe projection at the moment.
  /// Default value: 0. The unit of lineZOffset is in meters.
  double? lineZOffset;

  /// Vertical offset from ground. Not supported for globe projection at the moment.
  /// Default value: 0. The unit of lineZOffset is in meters.
  List<Object>? lineZOffsetExpression;

  /// Blur applied to the line.
  /// Default value: 0. Minimum value: 0. The unit of lineBlur is in pixels.
  double? lineBlur;

  /// Blur applied to the line.
  /// Default value: 0. Minimum value: 0. The unit of lineBlur is in pixels.
  List<Object>? lineBlurExpression;

  /// The color of the line border. If line-border-width is greater than zero and the alpha value of this color is 0 (default), the color for the border will be selected automatically based on the line color.
  /// Default value: "rgba(0, 0, 0, 0)".
  int? lineBorderColor;

  /// The color of the line border. If line-border-width is greater than zero and the alpha value of this color is 0 (default), the color for the border will be selected automatically based on the line color.
  /// Default value: "rgba(0, 0, 0, 0)".
  List<Object>? lineBorderColorExpression;

  /// Sets if the color theme of the style changes `lineBorderColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? lineBorderColorUseTheme;

  /// Sets if the color theme of the style changes `lineBorderColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? lineBorderColorUseThemeExpression;

  /// A gradient used to color the border of a line feature at various distances along its length. Defined using a `step` or `interpolate` expression which outputs a color for each corresponding `line-progress` input value. `line-progress` is a percentage of the line feature's total length as measured on the webmercator projected coordinate plane (a `number` between `0` and `1`). Takes precedence over `line-border-color`. Has no effect unless `line-border-width` is greater than zero. Can only be used with GeoJSON sources that specify `"lineMetrics": true`.
  @experimental
  int? lineBorderGradient;

  /// A gradient used to color the border of a line feature at various distances along its length. Defined using a `step` or `interpolate` expression which outputs a color for each corresponding `line-progress` input value. `line-progress` is a percentage of the line feature's total length as measured on the webmercator projected coordinate plane (a `number` between `0` and `1`). Takes precedence over `line-border-color`. Has no effect unless `line-border-width` is greater than zero. Can only be used with GeoJSON sources that specify `"lineMetrics": true`.
  @experimental
  List<Object>? lineBorderGradientExpression;

  /// Sets if the color theme of the style changes `lineBorderGradient`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? lineBorderGradientUseTheme;

  /// Sets if the color theme of the style changes `lineBorderGradient`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? lineBorderGradientUseThemeExpression;

  /// The width of the line border. A value of zero means no border.
  /// Default value: 0. Minimum value: 0. The unit of lineBorderWidth is in pixels.
  double? lineBorderWidth;

  /// The width of the line border. A value of zero means no border.
  /// Default value: 0. Minimum value: 0. The unit of lineBorderWidth is in pixels.
  List<Object>? lineBorderWidthExpression;

  /// The color with which the line will be drawn.
  /// Default value: "#000000".
  int? lineColor;

  /// The color with which the line will be drawn.
  /// Default value: "#000000".
  List<Object>? lineColorExpression;

  /// Sets if the color theme of the style changes `lineColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? lineColorUseTheme;

  /// Sets if the color theme of the style changes `lineColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? lineColorUseThemeExpression;

  /// The width of the cutout fade effect as a proportion of the cutout width.
  /// Default value: 0.4. Value range: [0, 1]
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  double? lineCutoutFadeWidth;

  /// The width of the cutout fade effect as a proportion of the cutout width.
  /// Default value: 0.4. Value range: [0, 1]
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? lineCutoutFadeWidthExpression;

  /// The opacity of the aboveground objects affected by the line cutout. It can only be used with GeoJSON sources that specify `"lineMetrics": true`. Cutout for tunnels isn't affected by this property. If set to 0, the cutout is fully transparent. Cutout opacity should have the same value for all layers that specify it. If all layers don't have the same value, it is not specified which value is used.
  /// Default value: 1. Value range: [0, 1]
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  double? lineCutoutOpacity;

  /// The opacity of the aboveground objects affected by the line cutout. It can only be used with GeoJSON sources that specify `"lineMetrics": true`. Cutout for tunnels isn't affected by this property. If set to 0, the cutout is fully transparent. Cutout opacity should have the same value for all layers that specify it. If all layers don't have the same value, it is not specified which value is used.
  /// Default value: 1. Value range: [0, 1]
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? lineCutoutOpacityExpression;

  /// Specifies the lengths of the alternating dashes and gaps that form the dash pattern. The lengths are later scaled by the line width. To convert a dash length to pixels, multiply the length by the current line width. Note that GeoJSON sources with `lineMetrics: true` specified won't render dashed lines to the expected scale. Also note that zoom-dependent expressions will be evaluated only at integer zoom levels.
  /// Minimum value: 0. The unit of lineDasharray is in line widths.
  List<double?>? lineDasharray;

  /// Specifies the lengths of the alternating dashes and gaps that form the dash pattern. The lengths are later scaled by the line width. To convert a dash length to pixels, multiply the length by the current line width. Note that GeoJSON sources with `lineMetrics: true` specified won't render dashed lines to the expected scale. Also note that zoom-dependent expressions will be evaluated only at integer zoom levels.
  /// Minimum value: 0. The unit of lineDasharray is in line widths.
  List<Object>? lineDasharrayExpression;

  /// This property is deprecated and replaced by line-occlusion-opacity. Value 0 disables occlusion, value 1 means fully occluded. Note: line-occlusion-opacity has the opposite effect - value 1 disables occlusion, value 0 means fully occluded.
  /// Default value: 1. Value range: [0, 1]
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  double? lineDepthOcclusionFactor;

  /// This property is deprecated and replaced by line-occlusion-opacity. Value 0 disables occlusion, value 1 means fully occluded. Note: line-occlusion-opacity has the opposite effect - value 1 disables occlusion, value 0 means fully occluded.
  /// Default value: 1. Value range: [0, 1]
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  List<Object>? lineDepthOcclusionFactorExpression;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 0. Minimum value: 0. The unit of lineEmissiveStrength is in intensity.
  double? lineEmissiveStrength;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 0. Minimum value: 0. The unit of lineEmissiveStrength is in intensity.
  List<Object>? lineEmissiveStrengthExpression;

  /// Draws a line casing outside of a line's actual path. Value indicates the width of the inner gap.
  /// Default value: 0. Minimum value: 0. The unit of lineGapWidth is in pixels.
  double? lineGapWidth;

  /// Draws a line casing outside of a line's actual path. Value indicates the width of the inner gap.
  /// Default value: 0. Minimum value: 0. The unit of lineGapWidth is in pixels.
  List<Object>? lineGapWidthExpression;

  /// A gradient used to color a line feature at various distances along its length. Defined using a `step` or `interpolate` expression which outputs a color for each corresponding `line-progress` input value. `line-progress` is a percentage of the line feature's total length as measured on the webmercator projected coordinate plane (a `number` between `0` and `1`). Can only be used with GeoJSON sources that specify `"lineMetrics": true`.
  int? lineGradient;

  /// A gradient used to color a line feature at various distances along its length. Defined using a `step` or `interpolate` expression which outputs a color for each corresponding `line-progress` input value. `line-progress` is a percentage of the line feature's total length as measured on the webmercator projected coordinate plane (a `number` between `0` and `1`). Can only be used with GeoJSON sources that specify `"lineMetrics": true`.
  List<Object>? lineGradientExpression;

  /// Sets if the color theme of the style changes `lineGradient`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? lineGradientUseTheme;

  /// Sets if the color theme of the style changes `lineGradient`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? lineGradientUseThemeExpression;

  /// Opacity multiplier (multiplies line-opacity value) of the line part that is occluded by 3D objects. Value 0 hides occluded part, value 1 means the same opacity as non-occluded part. The property is not supported when `line-opacity` has data-driven styling.
  /// Default value: 0. Value range: [0, 1]
  double? lineOcclusionOpacity;

  /// Opacity multiplier (multiplies line-opacity value) of the line part that is occluded by 3D objects. Value 0 hides occluded part, value 1 means the same opacity as non-occluded part. The property is not supported when `line-opacity` has data-driven styling.
  /// Default value: 0. Value range: [0, 1]
  List<Object>? lineOcclusionOpacityExpression;

  /// The line's offset. For linear features, a positive value offsets the line to the right, relative to the direction of the line, and a negative value to the left. For polygon features, a positive value results in an inset, and a negative value results in an outset.
  /// Default value: 0. The unit of lineOffset is in pixels.
  double? lineOffset;

  /// The line's offset. For linear features, a positive value offsets the line to the right, relative to the direction of the line, and a negative value to the left. For polygon features, a positive value results in an inset, and a negative value results in an outset.
  /// Default value: 0. The unit of lineOffset is in pixels.
  List<Object>? lineOffsetExpression;

  /// The opacity at which the line will be drawn.
  /// Default value: 1. Value range: [0, 1]
  double? lineOpacity;

  /// The opacity at which the line will be drawn.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? lineOpacityExpression;

  /// Name of image in sprite to use for drawing image lines. For seamless patterns, image width must be a factor of two (2, 4, 8, ..., 512). Note that zoom-dependent expressions will be evaluated only at integer zoom levels.
  String? linePattern;

  /// Name of image in sprite to use for drawing image lines. For seamless patterns, image width must be a factor of two (2, 4, 8, ..., 512). Note that zoom-dependent expressions will be evaluated only at integer zoom levels.
  List<Object>? linePatternExpression;

  /// Controls the transition progress between the image variants of line-pattern. Zero means the first variant is used, one is the second, and in between they are blended together. Both images should be the same size and have the same type (either raster or vector).
  /// Default value: 0. Value range: [0, 1]
  double? linePatternCrossFade;

  /// Controls the transition progress between the image variants of line-pattern. Zero means the first variant is used, one is the second, and in between they are blended together. Both images should be the same size and have the same type (either raster or vector).
  /// Default value: 0. Value range: [0, 1]
  List<Object>? linePatternCrossFadeExpression;

  /// The geometry's offset. Values are [x, y] where negatives indicate left and up, respectively.
  /// Default value: [0,0]. The unit of lineTranslate is in pixels.
  List<double?>? lineTranslate;

  /// The geometry's offset. Values are [x, y] where negatives indicate left and up, respectively.
  /// Default value: [0,0]. The unit of lineTranslate is in pixels.
  List<Object>? lineTranslateExpression;

  /// Controls the frame of reference for `line-translate`.
  /// Default value: "map".
  LineTranslateAnchor? lineTranslateAnchor;

  /// Controls the frame of reference for `line-translate`.
  /// Default value: "map".
  List<Object>? lineTranslateAnchorExpression;

  /// The color to be used for rendering the trimmed line section that is defined by the `line-trim-offset` property.
  /// Default value: "transparent".
  @experimental
  int? lineTrimColor;

  /// The color to be used for rendering the trimmed line section that is defined by the `line-trim-offset` property.
  /// Default value: "transparent".
  @experimental
  List<Object>? lineTrimColorExpression;

  /// Sets if the color theme of the style changes `lineTrimColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? lineTrimColorUseTheme;

  /// Sets if the color theme of the style changes `lineTrimColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? lineTrimColorUseThemeExpression;

  /// The fade range for the trim-start and trim-end points is defined by the `line-trim-offset` property. The first element of the array represents the fade range from the trim-start point toward the end of the line, while the second element defines the fade range from the trim-end point toward the beginning of the line. The fade result is achieved by interpolating between `line-trim-color` and the color specified by the `line-color` or the `line-gradient` property.
  /// Default value: [0,0]. Minimum value: [0,0]. Maximum value: [1,1].
  @experimental
  List<double?>? lineTrimFadeRange;

  /// The fade range for the trim-start and trim-end points is defined by the `line-trim-offset` property. The first element of the array represents the fade range from the trim-start point toward the end of the line, while the second element defines the fade range from the trim-end point toward the beginning of the line. The fade result is achieved by interpolating between `line-trim-color` and the color specified by the `line-color` or the `line-gradient` property.
  /// Default value: [0,0]. Minimum value: [0,0]. Maximum value: [1,1].
  @experimental
  List<Object>? lineTrimFadeRangeExpression;

  /// The line part between [trim-start, trim-end] will be painted using `line-trim-color,` which is transparent by default to produce a route vanishing effect. The line trim-off offset is based on the whole line range [0.0, 1.0].
  /// Default value: [0,0]. Minimum value: [0,0]. Maximum value: [1,1].
  List<double?>? lineTrimOffset;

  /// The line part between [trim-start, trim-end] will be painted using `line-trim-color,` which is transparent by default to produce a route vanishing effect. The line trim-off offset is based on the whole line range [0.0, 1.0].
  /// Default value: [0,0]. Minimum value: [0,0]. Maximum value: [1,1].
  List<Object>? lineTrimOffsetExpression;

  /// Stroke thickness.
  /// Default value: 1. Minimum value: 0. The unit of lineWidth is in pixels.
  double? lineWidth;

  /// Stroke thickness.
  /// Default value: 1. Minimum value: 0. The unit of lineWidth is in pixels.
  List<Object>? lineWidthExpression;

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

    if (lineCapExpression != null) {
      layout["line-cap"] = lineCapExpression;
    }

    if (lineCap != null) {
      layout["line-cap"] = lineCap?.name.toLowerCase().replaceAll("_", "-");
    }
    if (lineCrossSlopeExpression != null) {
      layout["line-cross-slope"] = lineCrossSlopeExpression;
    }

    if (lineCrossSlope != null) {
      layout["line-cross-slope"] = lineCrossSlope;
    }
    if (lineElevationGroundScaleExpression != null) {
      layout["line-elevation-ground-scale"] =
          lineElevationGroundScaleExpression;
    }

    if (lineElevationGroundScale != null) {
      layout["line-elevation-ground-scale"] = lineElevationGroundScale;
    }
    if (lineElevationReferenceExpression != null) {
      layout["line-elevation-reference"] = lineElevationReferenceExpression;
    }

    if (lineElevationReference != null) {
      layout["line-elevation-reference"] = lineElevationReference?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (lineJoinExpression != null) {
      layout["line-join"] = lineJoinExpression;
    }

    if (lineJoin != null) {
      layout["line-join"] = lineJoin?.name.toLowerCase().replaceAll("_", "-");
    }
    if (lineMiterLimitExpression != null) {
      layout["line-miter-limit"] = lineMiterLimitExpression;
    }

    if (lineMiterLimit != null) {
      layout["line-miter-limit"] = lineMiterLimit;
    }
    if (lineRoundLimitExpression != null) {
      layout["line-round-limit"] = lineRoundLimitExpression;
    }

    if (lineRoundLimit != null) {
      layout["line-round-limit"] = lineRoundLimit;
    }
    if (lineSortKeyExpression != null) {
      layout["line-sort-key"] = lineSortKeyExpression;
    }

    if (lineSortKey != null) {
      layout["line-sort-key"] = lineSortKey;
    }
    if (lineWidthUnitExpression != null) {
      layout["line-width-unit"] = lineWidthUnitExpression;
    }

    if (lineWidthUnit != null) {
      layout["line-width-unit"] = lineWidthUnit?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }
    if (lineZOffsetExpression != null) {
      layout["line-z-offset"] = lineZOffsetExpression;
    }

    if (lineZOffset != null) {
      layout["line-z-offset"] = lineZOffset;
    }
    var paint = {};
    if (lineBlurExpression != null) {
      paint["line-blur"] = lineBlurExpression;
    } else if (lineBlur != null) {
      paint["line-blur"] = lineBlur;
    }

    if (lineBorderColorExpression != null) {
      paint["line-border-color"] = lineBorderColorExpression;
    } else if (lineBorderColor != null) {
      paint["line-border-color"] = lineBorderColor?.toRGBA();
    }

    if (lineBorderColorUseThemeExpression != null) {
      paint["line-border-color-use-theme"] = lineBorderColorUseThemeExpression;
    } else if (lineBorderColorUseTheme != null) {
      paint["line-border-color-use-theme"] = lineBorderColorUseTheme?.value;
    }

    if (lineBorderGradientExpression != null) {
      paint["line-border-gradient"] = lineBorderGradientExpression;
    } else if (lineBorderGradient != null) {
      paint["line-border-gradient"] = lineBorderGradient?.toRGBA();
    }

    if (lineBorderGradientUseThemeExpression != null) {
      paint["line-border-gradient-use-theme"] =
          lineBorderGradientUseThemeExpression;
    } else if (lineBorderGradientUseTheme != null) {
      paint["line-border-gradient-use-theme"] =
          lineBorderGradientUseTheme?.value;
    }

    if (lineBorderWidthExpression != null) {
      paint["line-border-width"] = lineBorderWidthExpression;
    } else if (lineBorderWidth != null) {
      paint["line-border-width"] = lineBorderWidth;
    }

    if (lineColorExpression != null) {
      paint["line-color"] = lineColorExpression;
    } else if (lineColor != null) {
      paint["line-color"] = lineColor?.toRGBA();
    }

    if (lineColorUseThemeExpression != null) {
      paint["line-color-use-theme"] = lineColorUseThemeExpression;
    } else if (lineColorUseTheme != null) {
      paint["line-color-use-theme"] = lineColorUseTheme?.value;
    }

    if (lineCutoutFadeWidthExpression != null) {
      paint["line-cutout-fade-width"] = lineCutoutFadeWidthExpression;
    } else if (lineCutoutFadeWidth != null) {
      paint["line-cutout-fade-width"] = lineCutoutFadeWidth;
    }

    if (lineCutoutOpacityExpression != null) {
      paint["line-cutout-opacity"] = lineCutoutOpacityExpression;
    } else if (lineCutoutOpacity != null) {
      paint["line-cutout-opacity"] = lineCutoutOpacity;
    }

    if (lineDasharrayExpression != null) {
      paint["line-dasharray"] = lineDasharrayExpression;
    } else if (lineDasharray != null) {
      paint["line-dasharray"] = lineDasharray;
    }

    if (lineDepthOcclusionFactorExpression != null) {
      paint["line-depth-occlusion-factor"] = lineDepthOcclusionFactorExpression;
    } else if (lineDepthOcclusionFactor != null) {
      paint["line-depth-occlusion-factor"] = lineDepthOcclusionFactor;
    }

    if (lineEmissiveStrengthExpression != null) {
      paint["line-emissive-strength"] = lineEmissiveStrengthExpression;
    } else if (lineEmissiveStrength != null) {
      paint["line-emissive-strength"] = lineEmissiveStrength;
    }

    if (lineGapWidthExpression != null) {
      paint["line-gap-width"] = lineGapWidthExpression;
    } else if (lineGapWidth != null) {
      paint["line-gap-width"] = lineGapWidth;
    }

    if (lineGradientExpression != null) {
      paint["line-gradient"] = lineGradientExpression;
    } else if (lineGradient != null) {
      paint["line-gradient"] = lineGradient?.toRGBA();
    }

    if (lineGradientUseThemeExpression != null) {
      paint["line-gradient-use-theme"] = lineGradientUseThemeExpression;
    } else if (lineGradientUseTheme != null) {
      paint["line-gradient-use-theme"] = lineGradientUseTheme?.value;
    }

    if (lineOcclusionOpacityExpression != null) {
      paint["line-occlusion-opacity"] = lineOcclusionOpacityExpression;
    } else if (lineOcclusionOpacity != null) {
      paint["line-occlusion-opacity"] = lineOcclusionOpacity;
    }

    if (lineOffsetExpression != null) {
      paint["line-offset"] = lineOffsetExpression;
    } else if (lineOffset != null) {
      paint["line-offset"] = lineOffset;
    }

    if (lineOpacityExpression != null) {
      paint["line-opacity"] = lineOpacityExpression;
    } else if (lineOpacity != null) {
      paint["line-opacity"] = lineOpacity;
    }

    if (linePatternExpression != null) {
      paint["line-pattern"] = linePatternExpression;
    } else if (linePattern != null) {
      paint["line-pattern"] = linePattern;
    }

    if (linePatternCrossFadeExpression != null) {
      paint["line-pattern-cross-fade"] = linePatternCrossFadeExpression;
    } else if (linePatternCrossFade != null) {
      paint["line-pattern-cross-fade"] = linePatternCrossFade;
    }

    if (lineTranslateExpression != null) {
      paint["line-translate"] = lineTranslateExpression;
    } else if (lineTranslate != null) {
      paint["line-translate"] = lineTranslate;
    }

    if (lineTranslateAnchorExpression != null) {
      paint["line-translate-anchor"] = lineTranslateAnchorExpression;
    } else if (lineTranslateAnchor != null) {
      paint["line-translate-anchor"] = lineTranslateAnchor?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }

    if (lineTrimColorExpression != null) {
      paint["line-trim-color"] = lineTrimColorExpression;
    } else if (lineTrimColor != null) {
      paint["line-trim-color"] = lineTrimColor?.toRGBA();
    }

    if (lineTrimColorUseThemeExpression != null) {
      paint["line-trim-color-use-theme"] = lineTrimColorUseThemeExpression;
    } else if (lineTrimColorUseTheme != null) {
      paint["line-trim-color-use-theme"] = lineTrimColorUseTheme?.value;
    }

    if (lineTrimFadeRangeExpression != null) {
      paint["line-trim-fade-range"] = lineTrimFadeRangeExpression;
    } else if (lineTrimFadeRange != null) {
      paint["line-trim-fade-range"] = lineTrimFadeRange;
    }

    if (lineTrimOffsetExpression != null) {
      paint["line-trim-offset"] = lineTrimOffsetExpression;
    } else if (lineTrimOffset != null) {
      paint["line-trim-offset"] = lineTrimOffset;
    }

    if (lineWidthExpression != null) {
      paint["line-width"] = lineWidthExpression;
    } else if (lineWidth != null) {
      paint["line-width"] = lineWidth;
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

  static LineLayer decode(String properties) {
    var map = json.decode(properties);
    if (map["layout"] == null) {
      map["layout"] = {};
    }
    if (map["paint"] == null) {
      map["paint"] = {};
    }
    return LineLayer(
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
      lineCap: map["layout"]["line-cap"] == null
          ? null
          : LineCap.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["line-cap"]),
            ),
      lineCapExpression: styleOptionalCastList(map["layout"]["line-cap"]),
      lineCrossSlope: styleOptionalCast(map["layout"]["line-cross-slope"]),
      lineCrossSlopeExpression: styleOptionalCastList(
        map["layout"]["line-cross-slope"],
      ),
      lineElevationGroundScale: styleOptionalCast(
        map["layout"]["line-elevation-ground-scale"],
      ),
      lineElevationGroundScaleExpression: styleOptionalCastList(
        map["layout"]["line-elevation-ground-scale"],
      ),
      lineElevationReference: map["layout"]["line-elevation-reference"] == null
          ? null
          : LineElevationReference.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["line-elevation-reference"]),
            ),
      lineElevationReferenceExpression: styleOptionalCastList(
        map["layout"]["line-elevation-reference"],
      ),
      lineJoin: map["layout"]["line-join"] == null
          ? null
          : LineJoin.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["line-join"]),
            ),
      lineJoinExpression: styleOptionalCastList(map["layout"]["line-join"]),
      lineMiterLimit: styleOptionalCast(map["layout"]["line-miter-limit"]),
      lineMiterLimitExpression: styleOptionalCastList(
        map["layout"]["line-miter-limit"],
      ),
      lineRoundLimit: styleOptionalCast(map["layout"]["line-round-limit"]),
      lineRoundLimitExpression: styleOptionalCastList(
        map["layout"]["line-round-limit"],
      ),
      lineSortKey: styleOptionalCast(map["layout"]["line-sort-key"]),
      lineSortKeyExpression: styleOptionalCastList(
        map["layout"]["line-sort-key"],
      ),
      lineWidthUnit: map["layout"]["line-width-unit"] == null
          ? null
          : LineWidthUnit.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["line-width-unit"]),
            ),
      lineWidthUnitExpression: styleOptionalCastList(
        map["layout"]["line-width-unit"],
      ),
      lineZOffset: styleOptionalCast(map["layout"]["line-z-offset"]),
      lineZOffsetExpression: styleOptionalCastList(
        map["layout"]["line-z-offset"],
      ),
      lineBlur: styleOptionalCast(map["paint"]["line-blur"]),
      lineBlurExpression: styleOptionalCastList(map["paint"]["line-blur"]),
      lineBorderColor: styleColorFromJson(map["paint"]["line-border-color"]),
      lineBorderColorExpression: styleOptionalCastList(
        map["paint"]["line-border-color"],
      ),
      lineBorderColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["line-border-color-use-theme"],
      ),
      lineBorderColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["line-border-color-use-theme"],
      ),
      lineBorderGradient: styleColorFromJson(
        map["paint"]["line-border-gradient"],
      ),
      lineBorderGradientExpression: styleOptionalCastList(
        map["paint"]["line-border-gradient"],
      ),
      lineBorderGradientUseTheme: ColorUseTheme.fromValue(
        map["paint"]["line-border-gradient-use-theme"],
      ),
      lineBorderGradientUseThemeExpression: styleOptionalCastList(
        map["paint"]["line-border-gradient-use-theme"],
      ),
      lineBorderWidth: styleOptionalCast(map["paint"]["line-border-width"]),
      lineBorderWidthExpression: styleOptionalCastList(
        map["paint"]["line-border-width"],
      ),
      lineColor: styleColorFromJson(map["paint"]["line-color"]),
      lineColorExpression: styleOptionalCastList(map["paint"]["line-color"]),
      lineColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["line-color-use-theme"],
      ),
      lineColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["line-color-use-theme"],
      ),
      lineCutoutFadeWidth: styleOptionalCast(
        map["paint"]["line-cutout-fade-width"],
      ),
      lineCutoutFadeWidthExpression: styleOptionalCastList(
        map["paint"]["line-cutout-fade-width"],
      ),
      lineCutoutOpacity: styleOptionalCast(map["paint"]["line-cutout-opacity"]),
      lineCutoutOpacityExpression: styleOptionalCastList(
        map["paint"]["line-cutout-opacity"],
      ),
      lineDasharray: (map["paint"]["line-dasharray"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      lineDasharrayExpression: styleOptionalCastList(
        map["paint"]["line-dasharray"],
      ),
      lineDepthOcclusionFactor: styleOptionalCast(
        map["paint"]["line-depth-occlusion-factor"],
      ),
      lineDepthOcclusionFactorExpression: styleOptionalCastList(
        map["paint"]["line-depth-occlusion-factor"],
      ),
      lineEmissiveStrength: styleOptionalCast(
        map["paint"]["line-emissive-strength"],
      ),
      lineEmissiveStrengthExpression: styleOptionalCastList(
        map["paint"]["line-emissive-strength"],
      ),
      lineGapWidth: styleOptionalCast(map["paint"]["line-gap-width"]),
      lineGapWidthExpression: styleOptionalCastList(
        map["paint"]["line-gap-width"],
      ),
      lineGradient: styleColorFromJson(map["paint"]["line-gradient"]),
      lineGradientExpression: styleOptionalCastList(
        map["paint"]["line-gradient"],
      ),
      lineGradientUseTheme: ColorUseTheme.fromValue(
        map["paint"]["line-gradient-use-theme"],
      ),
      lineGradientUseThemeExpression: styleOptionalCastList(
        map["paint"]["line-gradient-use-theme"],
      ),
      lineOcclusionOpacity: styleOptionalCast(
        map["paint"]["line-occlusion-opacity"],
      ),
      lineOcclusionOpacityExpression: styleOptionalCastList(
        map["paint"]["line-occlusion-opacity"],
      ),
      lineOffset: styleOptionalCast(map["paint"]["line-offset"]),
      lineOffsetExpression: styleOptionalCastList(map["paint"]["line-offset"]),
      lineOpacity: styleOptionalCast(map["paint"]["line-opacity"]),
      lineOpacityExpression: styleOptionalCastList(
        map["paint"]["line-opacity"],
      ),
      linePattern: styleOptionalCast(map["paint"]["line-pattern"]),
      linePatternExpression: styleOptionalCastList(
        map["paint"]["line-pattern"],
      ),
      linePatternCrossFade: styleOptionalCast(
        map["paint"]["line-pattern-cross-fade"],
      ),
      linePatternCrossFadeExpression: styleOptionalCastList(
        map["paint"]["line-pattern-cross-fade"],
      ),
      lineTranslate: (map["paint"]["line-translate"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      lineTranslateExpression: styleOptionalCastList(
        map["paint"]["line-translate"],
      ),
      lineTranslateAnchor: map["paint"]["line-translate-anchor"] == null
          ? null
          : LineTranslateAnchor.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["line-translate-anchor"]),
            ),
      lineTranslateAnchorExpression: styleOptionalCastList(
        map["paint"]["line-translate-anchor"],
      ),
      lineTrimColor: styleColorFromJson(map["paint"]["line-trim-color"]),
      lineTrimColorExpression: styleOptionalCastList(
        map["paint"]["line-trim-color"],
      ),
      lineTrimColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["line-trim-color-use-theme"],
      ),
      lineTrimColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["line-trim-color-use-theme"],
      ),
      lineTrimFadeRange: (map["paint"]["line-trim-fade-range"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      lineTrimFadeRangeExpression: styleOptionalCastList(
        map["paint"]["line-trim-fade-range"],
      ),
      lineTrimOffset: (map["paint"]["line-trim-offset"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      lineTrimOffsetExpression: styleOptionalCastList(
        map["paint"]["line-trim-offset"],
      ),
      lineWidth: styleOptionalCast(map["paint"]["line-width"]),
      lineWidthExpression: styleOptionalCastList(map["paint"]["line-width"]),
    );
  }
}

// End of generated file.
