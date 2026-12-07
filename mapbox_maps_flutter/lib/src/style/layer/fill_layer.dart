// This file is generated.
// ignore_for_file: unused_import, experimental_member_use
import 'dart:convert';

import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';
import 'package:meta/meta.dart';

import '../style_internal.dart';
import '../style_types.dart';
import 'layer.dart';

/// A filled polygon with an optional stroked border.
final class FillLayer extends Layer {
  FillLayer({
    required super.id,
    super.visibility,
    super.visibilityExpression,
    super.filter,
    super.minZoom,
    super.maxZoom,
    super.slot,
    required this.sourceId,
    this.sourceLayer,

    this.fillConstructBridgeGuardRail,
    this.fillConstructBridgeGuardRailExpression,
    this.fillElevationReference,
    this.fillElevationReferenceExpression,
    this.fillSortKey,
    this.fillSortKeyExpression,
    this.fillAntialias,
    this.fillAntialiasExpression,
    this.fillBridgeGuardRailColor,
    this.fillBridgeGuardRailColorExpression,
    this.fillBridgeGuardRailColorUseTheme,
    this.fillBridgeGuardRailColorUseThemeExpression,
    this.fillColor,
    this.fillColorExpression,
    this.fillColorUseTheme,
    this.fillColorUseThemeExpression,
    this.fillEmissiveStrength,
    this.fillEmissiveStrengthExpression,
    this.fillOpacity,
    this.fillOpacityExpression,
    this.fillOutlineColor,
    this.fillOutlineColorExpression,
    this.fillOutlineColorUseTheme,
    this.fillOutlineColorUseThemeExpression,
    this.fillPattern,
    this.fillPatternExpression,
    this.fillPatternCrossFade,
    this.fillPatternCrossFadeExpression,
    this.fillTranslate,
    this.fillTranslateExpression,
    this.fillTranslateAnchor,
    this.fillTranslateAnchorExpression,
    this.fillTunnelStructureColor,
    this.fillTunnelStructureColorExpression,
    this.fillTunnelStructureColorUseTheme,
    this.fillTunnelStructureColorUseThemeExpression,
    this.fillZOffset,
    this.fillZOffsetExpression,
  });

  @override
  String getType() => "fill";

  /// The id of the source.
  String sourceId;

  /// A source layer is an individual layer of data within a vector source. A vector source can have multiple source layers.
  String? sourceLayer;

  /// Determines whether bridge guard rails are added for elevated roads.
  /// Default value: "true".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  bool? fillConstructBridgeGuardRail;

  /// Determines whether bridge guard rails are added for elevated roads.
  /// Default value: "true".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? fillConstructBridgeGuardRailExpression;

  /// Selects the base of fill-elevation. Some modes might require precomputed elevation data in the tileset.
  /// Default value: "none".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  FillElevationReference? fillElevationReference;

  /// Selects the base of fill-elevation. Some modes might require precomputed elevation data in the tileset.
  /// Default value: "none".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? fillElevationReferenceExpression;

  /// Sorts features in ascending order based on this value. Features with a higher sort key will appear above features with a lower sort key.
  double? fillSortKey;

  /// Sorts features in ascending order based on this value. Features with a higher sort key will appear above features with a lower sort key.
  List<Object>? fillSortKeyExpression;

  /// Whether or not the fill should be antialiased.
  /// Default value: true.
  bool? fillAntialias;

  /// Whether or not the fill should be antialiased.
  /// Default value: true.
  List<Object>? fillAntialiasExpression;

  /// The color of bridge guard rail.
  /// Default value: "rgba(241, 236, 225, 255)".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  int? fillBridgeGuardRailColor;

  /// The color of bridge guard rail.
  /// Default value: "rgba(241, 236, 225, 255)".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? fillBridgeGuardRailColorExpression;

  /// Sets if the color theme of the style changes `fillBridgeGuardRailColor`. If you do not set this property, the color theme changes the color.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  ColorUseTheme? fillBridgeGuardRailColorUseTheme;

  /// Sets if the color theme of the style changes `fillBridgeGuardRailColor`. If you do not set this property, the color theme changes the color.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? fillBridgeGuardRailColorUseThemeExpression;

  /// The color of the filled part of this layer. This color can be specified as `rgba` with an alpha component and the color's opacity will not affect the opacity of the 1px stroke, if it is used.
  /// Default value: "#000000".
  int? fillColor;

  /// The color of the filled part of this layer. This color can be specified as `rgba` with an alpha component and the color's opacity will not affect the opacity of the 1px stroke, if it is used.
  /// Default value: "#000000".
  List<Object>? fillColorExpression;

  /// Sets if the color theme of the style changes `fillColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? fillColorUseTheme;

  /// Sets if the color theme of the style changes `fillColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? fillColorUseThemeExpression;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 0. Minimum value: 0. The unit of fillEmissiveStrength is in intensity.
  double? fillEmissiveStrength;

  /// Controls the intensity of light emitted on the source features.
  /// Default value: 0. Minimum value: 0. The unit of fillEmissiveStrength is in intensity.
  List<Object>? fillEmissiveStrengthExpression;

  /// The opacity of the entire fill layer. In contrast to the `fill-color`, this value will also affect the 1px stroke around the fill, if the stroke is used.
  /// Default value: 1. Value range: [0, 1]
  double? fillOpacity;

  /// The opacity of the entire fill layer. In contrast to the `fill-color`, this value will also affect the 1px stroke around the fill, if the stroke is used.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? fillOpacityExpression;

  /// The outline color of the fill. Matches the value of `fill-color` if unspecified.
  int? fillOutlineColor;

  /// The outline color of the fill. Matches the value of `fill-color` if unspecified.
  List<Object>? fillOutlineColorExpression;

  /// Sets if the color theme of the style changes `fillOutlineColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? fillOutlineColorUseTheme;

  /// Sets if the color theme of the style changes `fillOutlineColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? fillOutlineColorUseThemeExpression;

  /// Name of image in sprite to use for drawing image fills. For seamless patterns, image width and height must be a factor of two (2, 4, 8, ..., 512). Note that zoom-dependent expressions will be evaluated only at integer zoom levels.
  String? fillPattern;

  /// Name of image in sprite to use for drawing image fills. For seamless patterns, image width and height must be a factor of two (2, 4, 8, ..., 512). Note that zoom-dependent expressions will be evaluated only at integer zoom levels.
  List<Object>? fillPatternExpression;

  /// Controls the transition progress between the image variants of fill-pattern. Zero means the first variant is used, one is the second, and in between they are blended together. Both images should be the same size and have the same type (either raster or vector).
  /// Default value: 0. Value range: [0, 1]
  double? fillPatternCrossFade;

  /// Controls the transition progress between the image variants of fill-pattern. Zero means the first variant is used, one is the second, and in between they are blended together. Both images should be the same size and have the same type (either raster or vector).
  /// Default value: 0. Value range: [0, 1]
  List<Object>? fillPatternCrossFadeExpression;

  /// The geometry's offset. Values are [x, y] where negatives indicate left and up, respectively.
  /// Default value: [0,0]. The unit of fillTranslate is in pixels.
  List<double?>? fillTranslate;

  /// The geometry's offset. Values are [x, y] where negatives indicate left and up, respectively.
  /// Default value: [0,0]. The unit of fillTranslate is in pixels.
  List<Object>? fillTranslateExpression;

  /// Controls the frame of reference for `fill-translate`.
  /// Default value: "map".
  FillTranslateAnchor? fillTranslateAnchor;

  /// Controls the frame of reference for `fill-translate`.
  /// Default value: "map".
  List<Object>? fillTranslateAnchorExpression;

  /// The color of tunnel structures (tunnel entrance and tunnel walls).
  /// Default value: "rgba(241, 236, 225, 255)".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  int? fillTunnelStructureColor;

  /// The color of tunnel structures (tunnel entrance and tunnel walls).
  /// Default value: "rgba(241, 236, 225, 255)".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? fillTunnelStructureColorExpression;

  /// Sets if the color theme of the style changes `fillTunnelStructureColor`. If you do not set this property, the color theme changes the color.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  ColorUseTheme? fillTunnelStructureColorUseTheme;

  /// Sets if the color theme of the style changes `fillTunnelStructureColor`. If you do not set this property, the color theme changes the color.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  @experimental
  List<Object>? fillTunnelStructureColorUseThemeExpression;

  /// Specifies an uniform elevation. Note: If the value is zero, the layer will be rendered on the ground. Non-zero values will elevate the layer from the sea level, which can cause it to be rendered below the terrain.
  /// Default value: 0. Minimum value: 0. The unit of fillZOffset is in meters.
  @experimental
  double? fillZOffset;

  /// Specifies an uniform elevation. Note: If the value is zero, the layer will be rendered on the ground. Non-zero values will elevate the layer from the sea level, which can cause it to be rendered below the terrain.
  /// Default value: 0. Minimum value: 0. The unit of fillZOffset is in meters.
  @experimental
  List<Object>? fillZOffsetExpression;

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

    if (fillConstructBridgeGuardRailExpression != null) {
      layout["fill-construct-bridge-guard-rail"] =
          fillConstructBridgeGuardRailExpression;
    }

    if (fillConstructBridgeGuardRail != null) {
      layout["fill-construct-bridge-guard-rail"] = fillConstructBridgeGuardRail;
    }
    if (fillElevationReferenceExpression != null) {
      layout["fill-elevation-reference"] = fillElevationReferenceExpression;
    }

    if (fillElevationReference != null) {
      layout["fill-elevation-reference"] = fillElevationReference?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }
    if (fillSortKeyExpression != null) {
      layout["fill-sort-key"] = fillSortKeyExpression;
    }

    if (fillSortKey != null) {
      layout["fill-sort-key"] = fillSortKey;
    }
    var paint = {};
    if (fillAntialiasExpression != null) {
      paint["fill-antialias"] = fillAntialiasExpression;
    } else if (fillAntialias != null) {
      paint["fill-antialias"] = fillAntialias;
    }

    if (fillBridgeGuardRailColorExpression != null) {
      paint["fill-bridge-guard-rail-color"] =
          fillBridgeGuardRailColorExpression;
    } else if (fillBridgeGuardRailColor != null) {
      paint["fill-bridge-guard-rail-color"] = fillBridgeGuardRailColor
          ?.toRGBA();
    }

    if (fillBridgeGuardRailColorUseThemeExpression != null) {
      paint["fill-bridge-guard-rail-color-use-theme"] =
          fillBridgeGuardRailColorUseThemeExpression;
    } else if (fillBridgeGuardRailColorUseTheme != null) {
      paint["fill-bridge-guard-rail-color-use-theme"] =
          fillBridgeGuardRailColorUseTheme?.value;
    }

    if (fillColorExpression != null) {
      paint["fill-color"] = fillColorExpression;
    } else if (fillColor != null) {
      paint["fill-color"] = fillColor?.toRGBA();
    }

    if (fillColorUseThemeExpression != null) {
      paint["fill-color-use-theme"] = fillColorUseThemeExpression;
    } else if (fillColorUseTheme != null) {
      paint["fill-color-use-theme"] = fillColorUseTheme?.value;
    }

    if (fillEmissiveStrengthExpression != null) {
      paint["fill-emissive-strength"] = fillEmissiveStrengthExpression;
    } else if (fillEmissiveStrength != null) {
      paint["fill-emissive-strength"] = fillEmissiveStrength;
    }

    if (fillOpacityExpression != null) {
      paint["fill-opacity"] = fillOpacityExpression;
    } else if (fillOpacity != null) {
      paint["fill-opacity"] = fillOpacity;
    }

    if (fillOutlineColorExpression != null) {
      paint["fill-outline-color"] = fillOutlineColorExpression;
    } else if (fillOutlineColor != null) {
      paint["fill-outline-color"] = fillOutlineColor?.toRGBA();
    }

    if (fillOutlineColorUseThemeExpression != null) {
      paint["fill-outline-color-use-theme"] =
          fillOutlineColorUseThemeExpression;
    } else if (fillOutlineColorUseTheme != null) {
      paint["fill-outline-color-use-theme"] = fillOutlineColorUseTheme?.value;
    }

    if (fillPatternExpression != null) {
      paint["fill-pattern"] = fillPatternExpression;
    } else if (fillPattern != null) {
      paint["fill-pattern"] = fillPattern;
    }

    if (fillPatternCrossFadeExpression != null) {
      paint["fill-pattern-cross-fade"] = fillPatternCrossFadeExpression;
    } else if (fillPatternCrossFade != null) {
      paint["fill-pattern-cross-fade"] = fillPatternCrossFade;
    }

    if (fillTranslateExpression != null) {
      paint["fill-translate"] = fillTranslateExpression;
    } else if (fillTranslate != null) {
      paint["fill-translate"] = fillTranslate;
    }

    if (fillTranslateAnchorExpression != null) {
      paint["fill-translate-anchor"] = fillTranslateAnchorExpression;
    } else if (fillTranslateAnchor != null) {
      paint["fill-translate-anchor"] = fillTranslateAnchor?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }

    if (fillTunnelStructureColorExpression != null) {
      paint["fill-tunnel-structure-color"] = fillTunnelStructureColorExpression;
    } else if (fillTunnelStructureColor != null) {
      paint["fill-tunnel-structure-color"] = fillTunnelStructureColor?.toRGBA();
    }

    if (fillTunnelStructureColorUseThemeExpression != null) {
      paint["fill-tunnel-structure-color-use-theme"] =
          fillTunnelStructureColorUseThemeExpression;
    } else if (fillTunnelStructureColorUseTheme != null) {
      paint["fill-tunnel-structure-color-use-theme"] =
          fillTunnelStructureColorUseTheme?.value;
    }

    if (fillZOffsetExpression != null) {
      paint["fill-z-offset"] = fillZOffsetExpression;
    } else if (fillZOffset != null) {
      paint["fill-z-offset"] = fillZOffset;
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

  static FillLayer decode(String properties) {
    var map = json.decode(properties);
    if (map["layout"] == null) {
      map["layout"] = {};
    }
    if (map["paint"] == null) {
      map["paint"] = {};
    }
    return FillLayer(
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
      fillConstructBridgeGuardRail: styleOptionalCast(
        map["layout"]["fill-construct-bridge-guard-rail"],
      ),
      fillConstructBridgeGuardRailExpression: styleOptionalCastList(
        map["layout"]["fill-construct-bridge-guard-rail"],
      ),
      fillElevationReference: map["layout"]["fill-elevation-reference"] == null
          ? null
          : FillElevationReference.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["layout"]["fill-elevation-reference"]),
            ),
      fillElevationReferenceExpression: styleOptionalCastList(
        map["layout"]["fill-elevation-reference"],
      ),
      fillSortKey: styleOptionalCast(map["layout"]["fill-sort-key"]),
      fillSortKeyExpression: styleOptionalCastList(
        map["layout"]["fill-sort-key"],
      ),
      fillAntialias: styleOptionalCast(map["paint"]["fill-antialias"]),
      fillAntialiasExpression: styleOptionalCastList(
        map["paint"]["fill-antialias"],
      ),
      fillBridgeGuardRailColor: styleColorFromJson(
        map["paint"]["fill-bridge-guard-rail-color"],
      ),
      fillBridgeGuardRailColorExpression: styleOptionalCastList(
        map["paint"]["fill-bridge-guard-rail-color"],
      ),
      fillBridgeGuardRailColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["fill-bridge-guard-rail-color-use-theme"],
      ),
      fillBridgeGuardRailColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["fill-bridge-guard-rail-color-use-theme"],
      ),
      fillColor: styleColorFromJson(map["paint"]["fill-color"]),
      fillColorExpression: styleOptionalCastList(map["paint"]["fill-color"]),
      fillColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["fill-color-use-theme"],
      ),
      fillColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["fill-color-use-theme"],
      ),
      fillEmissiveStrength: styleOptionalCast(
        map["paint"]["fill-emissive-strength"],
      ),
      fillEmissiveStrengthExpression: styleOptionalCastList(
        map["paint"]["fill-emissive-strength"],
      ),
      fillOpacity: styleOptionalCast(map["paint"]["fill-opacity"]),
      fillOpacityExpression: styleOptionalCastList(
        map["paint"]["fill-opacity"],
      ),
      fillOutlineColor: styleColorFromJson(map["paint"]["fill-outline-color"]),
      fillOutlineColorExpression: styleOptionalCastList(
        map["paint"]["fill-outline-color"],
      ),
      fillOutlineColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["fill-outline-color-use-theme"],
      ),
      fillOutlineColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["fill-outline-color-use-theme"],
      ),
      fillPattern: styleOptionalCast(map["paint"]["fill-pattern"]),
      fillPatternExpression: styleOptionalCastList(
        map["paint"]["fill-pattern"],
      ),
      fillPatternCrossFade: styleOptionalCast(
        map["paint"]["fill-pattern-cross-fade"],
      ),
      fillPatternCrossFadeExpression: styleOptionalCastList(
        map["paint"]["fill-pattern-cross-fade"],
      ),
      fillTranslate: (map["paint"]["fill-translate"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      fillTranslateExpression: styleOptionalCastList(
        map["paint"]["fill-translate"],
      ),
      fillTranslateAnchor: map["paint"]["fill-translate-anchor"] == null
          ? null
          : FillTranslateAnchor.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["fill-translate-anchor"]),
            ),
      fillTranslateAnchorExpression: styleOptionalCastList(
        map["paint"]["fill-translate-anchor"],
      ),
      fillTunnelStructureColor: styleColorFromJson(
        map["paint"]["fill-tunnel-structure-color"],
      ),
      fillTunnelStructureColorExpression: styleOptionalCastList(
        map["paint"]["fill-tunnel-structure-color"],
      ),
      fillTunnelStructureColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["fill-tunnel-structure-color-use-theme"],
      ),
      fillTunnelStructureColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["fill-tunnel-structure-color-use-theme"],
      ),
      fillZOffset: styleOptionalCast(map["paint"]["fill-z-offset"]),
      fillZOffsetExpression: styleOptionalCastList(
        map["paint"]["fill-z-offset"],
      ),
    );
  }
}

// End of generated file.
