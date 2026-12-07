// This file is generated.
// ignore_for_file: unused_import, experimental_member_use
import 'dart:convert';

import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface.dart';
import 'package:meta/meta.dart';

import '../style_internal.dart';
import '../style_types.dart';
import 'layer.dart';

/// A 3D model
final class ModelLayer extends Layer {
  ModelLayer({
    required super.id,
    super.visibility,
    super.visibilityExpression,
    super.filter,
    super.minZoom,
    super.maxZoom,
    super.slot,
    required this.sourceId,
    this.sourceLayer,

    this.modelAllowDensityReduction,
    this.modelAllowDensityReductionExpression,
    this.modelId,
    this.modelIdExpression,
    this.modelAmbientOcclusionIntensity,
    this.modelAmbientOcclusionIntensityExpression,
    this.modelCastShadows,
    this.modelCastShadowsExpression,
    this.modelColor,
    this.modelColorExpression,
    this.modelColorUseTheme,
    this.modelColorUseThemeExpression,
    this.modelColorMixIntensity,
    this.modelColorMixIntensityExpression,
    this.modelCutoffFadeRange,
    this.modelCutoffFadeRangeExpression,
    this.modelElevationReference,
    this.modelElevationReferenceExpression,
    this.modelEmissiveStrength,
    this.modelEmissiveStrengthExpression,
    this.modelHeightBasedEmissiveStrengthMultiplier,
    this.modelHeightBasedEmissiveStrengthMultiplierExpression,
    this.modelOpacity,
    this.modelOpacityExpression,
    this.modelReceiveShadows,
    this.modelReceiveShadowsExpression,
    this.modelRotation,
    this.modelRotationExpression,
    this.modelRoughness,
    this.modelRoughnessExpression,
    this.modelScale,
    this.modelScaleExpression,
    this.modelScaleMode,
    this.modelScaleModeExpression,
    this.modelTranslation,
    this.modelTranslationExpression,
    this.modelType,
    this.modelTypeExpression,
  });

  @override
  String getType() => "model";

  /// The id of the source.
  String sourceId;

  /// A source layer is an individual layer of data within a vector source. A vector source can have multiple source layers.
  String? sourceLayer;

  /// If true, the models will be reduced in density based on the zoom level. This is useful for large datasets that may be slow to render.
  /// Default value: true.
  @experimental
  bool? modelAllowDensityReduction;

  /// If true, the models will be reduced in density based on the zoom level. This is useful for large datasets that may be slow to render.
  /// Default value: true.
  @experimental
  List<Object>? modelAllowDensityReductionExpression;

  /// Model to render. It can be either a string referencing an element to the models root property or an internal or external URL
  /// Default value: "".
  String? modelId;

  /// Model to render. It can be either a string referencing an element to the models root property or an internal or external URL
  /// Default value: "".
  List<Object>? modelIdExpression;

  /// Intensity of the ambient occlusion if present in the 3D model.
  /// Default value: 1. Value range: [0, 1]
  double? modelAmbientOcclusionIntensity;

  /// Intensity of the ambient occlusion if present in the 3D model.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? modelAmbientOcclusionIntensityExpression;

  /// Enable/Disable shadow casting for this layer
  /// Default value: true.
  bool? modelCastShadows;

  /// Enable/Disable shadow casting for this layer
  /// Default value: true.
  List<Object>? modelCastShadowsExpression;

  /// The tint color of the model layer. model-color-mix-intensity (defaults to 0) defines tint(mix) intensity - this means that, this color is not used unless model-color-mix-intensity gets value greater than 0. Expressions that depend on measure-light are not supported when using GeoJSON or vector tile as the model layer source.
  /// Default value: "#ffffff".
  int? modelColor;

  /// The tint color of the model layer. model-color-mix-intensity (defaults to 0) defines tint(mix) intensity - this means that, this color is not used unless model-color-mix-intensity gets value greater than 0. Expressions that depend on measure-light are not supported when using GeoJSON or vector tile as the model layer source.
  /// Default value: "#ffffff".
  List<Object>? modelColorExpression;

  /// Sets if the color theme of the style changes `modelColor`. If you do not set this property, the color theme changes the color.
  @experimental
  ColorUseTheme? modelColorUseTheme;

  /// Sets if the color theme of the style changes `modelColor`. If you do not set this property, the color theme changes the color.
  @experimental
  List<Object>? modelColorUseThemeExpression;

  /// Intensity of model-color (on a scale from 0 to 1) in color mix with original 3D model's colors. Higher number will present a higher model-color contribution in mix. Expressions that depend on measure-light are not supported when using GeoJSON or vector tile as the model layer source.
  /// Default value: 0. Value range: [0, 1]
  double? modelColorMixIntensity;

  /// Intensity of model-color (on a scale from 0 to 1) in color mix with original 3D model's colors. Higher number will present a higher model-color contribution in mix. Expressions that depend on measure-light are not supported when using GeoJSON or vector tile as the model layer source.
  /// Default value: 0. Value range: [0, 1]
  List<Object>? modelColorMixIntensityExpression;

  /// This parameter defines the range for the fade-out effect before an automatic content cutoff on pitched map views. The automatic cutoff range is calculated according to the minimum required zoom level of the source and layer. The fade range is expressed in relation to the height of the map view. A value of 1.0 indicates that the content is faded to the same extent as the map's height in pixels, while a value close to zero represents a sharp cutoff. When the value is set to 0.0, the cutoff is completely disabled. Note: The property has no effect on the map if terrain is enabled.
  /// Default value: 0. Value range: [0, 1]
  double? modelCutoffFadeRange;

  /// This parameter defines the range for the fade-out effect before an automatic content cutoff on pitched map views. The automatic cutoff range is calculated according to the minimum required zoom level of the source and layer. The fade range is expressed in relation to the height of the map view. A value of 1.0 indicates that the content is faded to the same extent as the map's height in pixels, while a value close to zero represents a sharp cutoff. When the value is set to 0.0, the cutoff is completely disabled. Note: The property has no effect on the map if terrain is enabled.
  /// Default value: 0. Value range: [0, 1]
  List<Object>? modelCutoffFadeRangeExpression;

  /// Selects the base of the model. Some modes might require precomputed elevation data in the tileset. When using vector tiled source as the model layer source and hd-road-markup elevation reference, this property acts as layout property and elevation is evaluated only in tile loading time.
  /// Default value: "ground".
  ModelElevationReference? modelElevationReference;

  /// Selects the base of the model. Some modes might require precomputed elevation data in the tileset. When using vector tiled source as the model layer source and hd-road-markup elevation reference, this property acts as layout property and elevation is evaluated only in tile loading time.
  /// Default value: "ground".
  List<Object>? modelElevationReferenceExpression;

  /// Strength of the emission. There is no emission for value 0. For value 1.0, only emissive component (no shading) is displayed and values above 1.0 produce light contribution to surrounding area, for some of the parts (e.g. doors). Expressions that depend on measure-light are only supported as a global layer value (and not for each feature) when using GeoJSON or vector tile as the model layer source.
  /// Default value: 0. Value range: [0, 5]
  double? modelEmissiveStrength;

  /// Strength of the emission. There is no emission for value 0. For value 1.0, only emissive component (no shading) is displayed and values above 1.0 produce light contribution to surrounding area, for some of the parts (e.g. doors). Expressions that depend on measure-light are only supported as a global layer value (and not for each feature) when using GeoJSON or vector tile as the model layer source.
  /// Default value: 0. Value range: [0, 5]
  List<Object>? modelEmissiveStrengthExpression;

  /// Emissive strength multiplier along model height (gradient begin, gradient end, value at begin, value at end, gradient curve power (logarithmic scale, curve power = pow(10, val)).
  /// Default value: [1,1,1,1,0].
  List<double?>? modelHeightBasedEmissiveStrengthMultiplier;

  /// Emissive strength multiplier along model height (gradient begin, gradient end, value at begin, value at end, gradient curve power (logarithmic scale, curve power = pow(10, val)).
  /// Default value: [1,1,1,1,0].
  List<Object>? modelHeightBasedEmissiveStrengthMultiplierExpression;

  /// The opacity of the model layer. Except for zoom, expressions that are data-driven are not supported if using GeoJSON or vector tile as the model layer source.
  /// Default value: 1. Value range: [0, 1]
  double? modelOpacity;

  /// The opacity of the model layer. Except for zoom, expressions that are data-driven are not supported if using GeoJSON or vector tile as the model layer source.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? modelOpacityExpression;

  /// Enable/Disable shadow receiving for this layer
  /// Default value: true.
  bool? modelReceiveShadows;

  /// Enable/Disable shadow receiving for this layer
  /// Default value: true.
  List<Object>? modelReceiveShadowsExpression;

  /// The rotation of the model in euler angles [lon, lat, z].
  /// Default value: [0,0,0]. The unit of modelRotation is in degrees.
  List<double?>? modelRotation;

  /// The rotation of the model in euler angles [lon, lat, z].
  /// Default value: [0,0,0]. The unit of modelRotation is in degrees.
  List<Object>? modelRotationExpression;

  /// Material roughness. Material is fully smooth for value 0, and fully rough for value 1. Affects only layers using batched-model source.
  /// Default value: 1. Value range: [0, 1]
  double? modelRoughness;

  /// Material roughness. Material is fully smooth for value 0, and fully rough for value 1. Affects only layers using batched-model source.
  /// Default value: 1. Value range: [0, 1]
  List<Object>? modelRoughnessExpression;

  /// The scale of the model. Expressions that are zoom-dependent are not supported if using GeoJSON or vector tile as the model layer source.
  /// Default value: [1,1,1].
  List<double?>? modelScale;

  /// The scale of the model. Expressions that are zoom-dependent are not supported if using GeoJSON or vector tile as the model layer source.
  /// Default value: [1,1,1].
  List<Object>? modelScaleExpression;

  /// Defines scaling mode. Only applies to location-indicator type layers.
  /// Default value: "map".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  ModelScaleMode? modelScaleMode;

  /// Defines scaling mode. Only applies to location-indicator type layers.
  /// Default value: "map".
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS does not support this property.')
  List<Object>? modelScaleModeExpression;

  /// The translation of the model in form of [longitudal, latitudal, altitude] offsets.
  /// Default value: [0,0,0]. The unit of modelTranslation is in meters.
  List<double?>? modelTranslation;

  /// The translation of the model in form of [longitudal, latitudal, altitude] offsets.
  /// Default value: [0,0,0]. The unit of modelTranslation is in meters.
  List<Object>? modelTranslationExpression;

  /// Defines rendering behavior of model in respect to other 3D scene objects.
  /// Default value: "common-3d".
  ModelType? modelType;

  /// Defines rendering behavior of model in respect to other 3D scene objects.
  /// Default value: "common-3d".
  List<Object>? modelTypeExpression;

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

    if (modelAllowDensityReductionExpression != null) {
      layout["model-allow-density-reduction"] =
          modelAllowDensityReductionExpression;
    }

    if (modelAllowDensityReduction != null) {
      layout["model-allow-density-reduction"] = modelAllowDensityReduction;
    }
    if (modelIdExpression != null) {
      layout["model-id"] = modelIdExpression;
    }

    if (modelId != null) {
      layout["model-id"] = await resolveFlutterAssetPath(modelId);
    }
    var paint = {};
    if (modelAmbientOcclusionIntensityExpression != null) {
      paint["model-ambient-occlusion-intensity"] =
          modelAmbientOcclusionIntensityExpression;
    } else if (modelAmbientOcclusionIntensity != null) {
      paint["model-ambient-occlusion-intensity"] =
          modelAmbientOcclusionIntensity;
    }

    if (modelCastShadowsExpression != null) {
      paint["model-cast-shadows"] = modelCastShadowsExpression;
    } else if (modelCastShadows != null) {
      paint["model-cast-shadows"] = modelCastShadows;
    }

    if (modelColorExpression != null) {
      paint["model-color"] = modelColorExpression;
    } else if (modelColor != null) {
      paint["model-color"] = modelColor?.toRGBA();
    }

    if (modelColorUseThemeExpression != null) {
      paint["model-color-use-theme"] = modelColorUseThemeExpression;
    } else if (modelColorUseTheme != null) {
      paint["model-color-use-theme"] = modelColorUseTheme?.value;
    }

    if (modelColorMixIntensityExpression != null) {
      paint["model-color-mix-intensity"] = modelColorMixIntensityExpression;
    } else if (modelColorMixIntensity != null) {
      paint["model-color-mix-intensity"] = modelColorMixIntensity;
    }

    if (modelCutoffFadeRangeExpression != null) {
      paint["model-cutoff-fade-range"] = modelCutoffFadeRangeExpression;
    } else if (modelCutoffFadeRange != null) {
      paint["model-cutoff-fade-range"] = modelCutoffFadeRange;
    }

    if (modelElevationReferenceExpression != null) {
      paint["model-elevation-reference"] = modelElevationReferenceExpression;
    } else if (modelElevationReference != null) {
      paint["model-elevation-reference"] = modelElevationReference?.name
          .toLowerCase()
          .replaceAll("_", "-");
    }

    if (modelEmissiveStrengthExpression != null) {
      paint["model-emissive-strength"] = modelEmissiveStrengthExpression;
    } else if (modelEmissiveStrength != null) {
      paint["model-emissive-strength"] = modelEmissiveStrength;
    }

    if (modelHeightBasedEmissiveStrengthMultiplierExpression != null) {
      paint["model-height-based-emissive-strength-multiplier"] =
          modelHeightBasedEmissiveStrengthMultiplierExpression;
    } else if (modelHeightBasedEmissiveStrengthMultiplier != null) {
      paint["model-height-based-emissive-strength-multiplier"] =
          modelHeightBasedEmissiveStrengthMultiplier;
    }

    if (modelOpacityExpression != null) {
      paint["model-opacity"] = modelOpacityExpression;
    } else if (modelOpacity != null) {
      paint["model-opacity"] = modelOpacity;
    }

    if (modelReceiveShadowsExpression != null) {
      paint["model-receive-shadows"] = modelReceiveShadowsExpression;
    } else if (modelReceiveShadows != null) {
      paint["model-receive-shadows"] = modelReceiveShadows;
    }

    if (modelRotationExpression != null) {
      paint["model-rotation"] = modelRotationExpression;
    } else if (modelRotation != null) {
      paint["model-rotation"] = modelRotation;
    }

    if (modelRoughnessExpression != null) {
      paint["model-roughness"] = modelRoughnessExpression;
    } else if (modelRoughness != null) {
      paint["model-roughness"] = modelRoughness;
    }

    if (modelScaleExpression != null) {
      paint["model-scale"] = modelScaleExpression;
    } else if (modelScale != null) {
      paint["model-scale"] = modelScale;
    }

    if (modelScaleModeExpression != null) {
      paint["model-scale-mode"] = modelScaleModeExpression;
    } else if (modelScaleMode != null) {
      paint["model-scale-mode"] = modelScaleMode?.name.toLowerCase().replaceAll(
        "_",
        "-",
      );
    }

    if (modelTranslationExpression != null) {
      paint["model-translation"] = modelTranslationExpression;
    } else if (modelTranslation != null) {
      paint["model-translation"] = modelTranslation;
    }

    if (modelTypeExpression != null) {
      paint["model-type"] = modelTypeExpression;
    } else if (modelType != null) {
      paint["model-type"] = modelType?.name.toLowerCase().replaceAll("_", "-");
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

  static ModelLayer decode(String properties) {
    var map = json.decode(properties);
    if (map["layout"] == null) {
      map["layout"] = {};
    }
    if (map["paint"] == null) {
      map["paint"] = {};
    }
    return ModelLayer(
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
      modelAllowDensityReduction: styleOptionalCast(
        map["layout"]["model-allow-density-reduction"],
      ),
      modelAllowDensityReductionExpression: styleOptionalCastList(
        map["layout"]["model-allow-density-reduction"],
      ),
      modelId: styleOptionalCast(map["layout"]["model-id"]),
      modelIdExpression: styleOptionalCastList(map["layout"]["model-id"]),
      modelAmbientOcclusionIntensity: styleOptionalCast(
        map["paint"]["model-ambient-occlusion-intensity"],
      ),
      modelAmbientOcclusionIntensityExpression: styleOptionalCastList(
        map["paint"]["model-ambient-occlusion-intensity"],
      ),
      modelCastShadows: styleOptionalCast(map["paint"]["model-cast-shadows"]),
      modelCastShadowsExpression: styleOptionalCastList(
        map["paint"]["model-cast-shadows"],
      ),
      modelColor: styleColorFromJson(map["paint"]["model-color"]),
      modelColorExpression: styleOptionalCastList(map["paint"]["model-color"]),
      modelColorUseTheme: ColorUseTheme.fromValue(
        map["paint"]["model-color-use-theme"],
      ),
      modelColorUseThemeExpression: styleOptionalCastList(
        map["paint"]["model-color-use-theme"],
      ),
      modelColorMixIntensity: styleOptionalCast(
        map["paint"]["model-color-mix-intensity"],
      ),
      modelColorMixIntensityExpression: styleOptionalCastList(
        map["paint"]["model-color-mix-intensity"],
      ),
      modelCutoffFadeRange: styleOptionalCast(
        map["paint"]["model-cutoff-fade-range"],
      ),
      modelCutoffFadeRangeExpression: styleOptionalCastList(
        map["paint"]["model-cutoff-fade-range"],
      ),
      modelElevationReference: map["paint"]["model-elevation-reference"] == null
          ? null
          : ModelElevationReference.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["model-elevation-reference"]),
            ),
      modelElevationReferenceExpression: styleOptionalCastList(
        map["paint"]["model-elevation-reference"],
      ),
      modelEmissiveStrength: styleOptionalCast(
        map["paint"]["model-emissive-strength"],
      ),
      modelEmissiveStrengthExpression: styleOptionalCastList(
        map["paint"]["model-emissive-strength"],
      ),
      modelHeightBasedEmissiveStrengthMultiplier:
          (map["paint"]["model-height-based-emissive-strength-multiplier"]
                  as List?)
              ?.map<double?>((e) => e.toDouble())
              .toList(),
      modelHeightBasedEmissiveStrengthMultiplierExpression:
          styleOptionalCastList(
            map["paint"]["model-height-based-emissive-strength-multiplier"],
          ),
      modelOpacity: styleOptionalCast(map["paint"]["model-opacity"]),
      modelOpacityExpression: styleOptionalCastList(
        map["paint"]["model-opacity"],
      ),
      modelReceiveShadows: styleOptionalCast(
        map["paint"]["model-receive-shadows"],
      ),
      modelReceiveShadowsExpression: styleOptionalCastList(
        map["paint"]["model-receive-shadows"],
      ),
      modelRotation: (map["paint"]["model-rotation"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      modelRotationExpression: styleOptionalCastList(
        map["paint"]["model-rotation"],
      ),
      modelRoughness: styleOptionalCast(map["paint"]["model-roughness"]),
      modelRoughnessExpression: styleOptionalCastList(
        map["paint"]["model-roughness"],
      ),
      modelScale: (map["paint"]["model-scale"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      modelScaleExpression: styleOptionalCastList(map["paint"]["model-scale"]),
      modelScaleMode: map["paint"]["model-scale-mode"] == null
          ? null
          : ModelScaleMode.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["model-scale-mode"]),
            ),
      modelScaleModeExpression: styleOptionalCastList(
        map["paint"]["model-scale-mode"],
      ),
      modelTranslation: (map["paint"]["model-translation"] as List?)
          ?.map<double?>((e) => e.toDouble())
          .toList(),
      modelTranslationExpression: styleOptionalCastList(
        map["paint"]["model-translation"],
      ),
      modelType: map["paint"]["model-type"] == null
          ? null
          : ModelType.values.firstWhere(
              (e) => e.name
                  .toLowerCase()
                  .replaceAll("_", "-")
                  .contains(map["paint"]["model-type"]),
            ),
      modelTypeExpression: styleOptionalCastList(map["paint"]["model-type"]),
    );
  }
}

// End of generated file.
