// ignore_for_file: experimental_member_use
import 'dart:async';
import 'dart:convert';
import 'dart:core';
import 'dart:core' as core;
import 'dart:developer';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/services.dart' show PlatformException;
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';
import 'package:turf/turf.dart' show Feature, Point, Position;
import 'package:web/web.dart' as web;

import 'bindings/binding_adapters.dart';
import 'bindings/map_bindings.dart';
import 'bindings/style_bindings.dart';
import 'style/expression_operators.dart';
import 'style/lights.dart';
import 'style/source_properties.dart';

/// Web [StylePlatformInterface] implementation backed by Mapbox GL JS.
final class StyleController implements StylePlatformInterface, Disposable {
  final JSMap _map;

  /// The URI of the last style set through Dart, or null when no style URI
  /// was set or the last style was JSON.
  String? _styleURI;

  StyleController(this._map, {this._styleURI}) {
    _map.on(JSMapEvents.styleLoad, _syncLabelFadeListener);
    _map.on(JSMapEvents.styleData, _syncLabelFadeListener);
    _syncLabelFade();
  }

  // ===== Style loading =====

  @override
  Future<void> setStyleURI(String uri) async {
    _styleURI = uri;
    _revokeAllImageSourceObjectUrls();
    _map.setStyle(uri.toJS);
  }

  /// Returns the URI of the last style set through Dart.
  ///
  /// GL JS does not keep the style URI, so this value comes from the widget
  /// `styleUri` and the style setters. After a JSON style load, it is empty.
  @override
  Future<String> getStyleURI() async => _styleURI ?? '';

  @override
  Future<void> setStyleJSON(String json) async {
    _styleURI = null;
    _revokeAllImageSourceObjectUrls();
    _map.setStyle(jsonParse(json));
  }

  @override
  Future<String> getStyleJSON() async => jsonStringify(_map.getStyle());

  @override
  Future<CameraOptions> getStyleDefaultCamera() async {
    final spec = _map.getStyle();
    final pair = spec.center;
    final point = pair != null
        ? Point(coordinates: Position(pair.lng, pair.lat))
        : null;
    return CameraOptions(
      center: point,
      zoom: spec.zoom,
      bearing: spec.bearing,
      pitch: spec.pitch,
    );
  }

  @override
  Future<bool> isStyleLoaded() async => _map.isStyleLoaded();

  // ===== Transition =====

  static const _defaultTransitionDuration = 300;
  static const _defaultTransitionDelay = 0;

  // GL JS has no placement transition option. The label fade duration gives
  // the same result, and this field keeps the value for the getter.
  bool _placementTransitionsEnabled = true;

  // The stylesheet that the label fade duration agrees with. GL JS makes a
  // new stylesheet for each new style.
  JSStyleSpecification? _labelFadeStylesheet;

  late final JSFunction _syncLabelFadeListener = _syncLabelFade.toJS;

  @override
  Future<TransitionOptions> getStyleTransition() async {
    _syncLabelFade();
    final transition = _map.getTransition();
    return TransitionOptions(
      duration: transition?.duration ?? _defaultTransitionDuration,
      delay: transition?.delay ?? _defaultTransitionDelay,
      enablePlacementTransitions: _placementTransitionsEnabled,
    );
  }

  @override
  Future<void> setStyleTransition(TransitionOptions transitionOptions) async {
    final duration = transitionOptions.duration ?? _defaultTransitionDuration;
    // GL JS merges the transition into the current one. Android and iOS
    // replace it, thus set the two values each time.
    _map.setTransition(
      JSTransitionSpecification()
        ..duration = duration
        ..delay = transitionOptions.delay ?? _defaultTransitionDelay,
    );
    _labelFadeStylesheet = _map.style?.loadedStylesheet;
    _placementTransitionsEnabled =
        transitionOptions.enablePlacementTransitions ?? true;
    _setLabelFade(duration);
  }

  /// Keeps the label fade duration equal to the transition duration.
  ///
  /// A new style removes the transition override on all platforms. GL JS does
  /// this for the transition, but not for the label fade duration. GL JS can
  /// change the transition of a new style after its first style data event,
  /// for example when its imports load, thus each event sets the duration.
  void _syncLabelFade() {
    final stylesheet = _map.style?.loadedStylesheet;
    if (stylesheet == null) return;
    if (!(_labelFadeStylesheet?.strictEquals(stylesheet).toDart ?? false)) {
      _labelFadeStylesheet = stylesheet;
      _placementTransitionsEnabled = true;
    }
    _setLabelFade(_map.getTransition()?.duration ?? _defaultTransitionDuration);
  }

  // Android and iOS fade labels for the transition duration, or not at all.
  void _setLabelFade(int transitionDuration) => _map.setFadeDuration(
    _placementTransitionsEnabled ? transitionDuration : 0,
  );

  // ===== Style imports =====

  @override
  Future<void> addStyleImportFromJSON(
    String importId,
    String json, {
    Map<String, Object>? config,
    ImportPosition? importPosition,
  }) => _waitForImportLoad(
    () => _map.addImport(
      JSImportSpecification(
        id: importId,
        url: '',
        data: jsonParse(json),
        config: config?.jsify(),
      ),
      _resolveBeforeImportId(importPosition),
    ),
  );

  @override
  Future<void> addStyleImportFromURI(
    String importId,
    String uri, {
    Map<String, Object>? config,
    ImportPosition? importPosition,
  }) async {
    // A URI import merges only when its fetch completes, on all platforms, so
    // this does not wait for the merge.
    _map.addImport(
      JSImportSpecification(id: importId, url: uri, config: config?.jsify()),
      _resolveBeforeImportId(importPosition),
    );
  }

  // `Map#addImport` does not return a promise. A caller that changes the style
  // immediately after it races the merge, and gets "Style is not done
  // loading". GL JS merges in a microtask after `style.import.load`, then
  // fires `styledata`. Wait for that `styledata`.
  Future<void> _waitForImportLoad(void Function() addImport) {
    final completer = Completer<void>();
    late final JSFunction onImportLoad;
    late final JSFunction onStyleData;

    void finish() {
      _map.off(JSMapEvents.styleImportLoad, onImportLoad);
      _map.off(JSMapEvents.styleData, onStyleData);
      if (!completer.isCompleted) completer.complete();
    }

    onStyleData = (() => finish()).toJS;
    onImportLoad = (() => _map.once(JSMapEvents.styleData, onStyleData)).toJS;
    _map.once(JSMapEvents.styleImportLoad, onImportLoad);

    addImport();

    // An import that fails to load never reaches `styledata`. Complete the
    // future anyway, because the caller must not wait forever.
    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: finish,
    );
  }

  @override
  Future<void> updateStyleImportWithJSON(
    String importId,
    String json, {
    Map<String, Object>? config,
  }) {
    // gl-js's in-place updateImport keeps the import's old schema;
    // remove+add refreshes it. Capture beforeId and existing config first so
    // the import lands back in the same slot with its config preserved —
    // matching gl-native's documented "merge with existing" semantic.
    final beforeId = _siblingAfterImport(importId);
    final merged = _mergedImportConfig(importId, config);
    return _waitForImportLoad(() {
      _map.removeImport(importId);
      _map.addImport(
        JSImportSpecification(
          id: importId,
          url: '',
          data: jsonParse(json),
          config: merged?.jsify(),
        ),
        beforeId,
      );
    });
  }

  @override
  Future<void> updateStyleImportWithURI(
    String importId,
    String uri, {
    Map<String, Object>? config,
  }) async {
    // gl-js's in-place updateImport keeps the import's old schema;
    // remove+add refreshes it. Capture beforeId and existing config first so
    // the import lands back in the same slot with its config preserved —
    // matching gl-native's documented "merge with existing" semantic.
    // A URI import merges only when its fetch completes, so this does not
    // wait for the merge.
    final beforeId = _siblingAfterImport(importId);
    final merged = _mergedImportConfig(importId, config);
    _map.removeImport(importId);
    _map.addImport(
      JSImportSpecification(id: importId, url: uri, config: merged?.jsify()),
      beforeId,
    );
  }

  @override
  Future<void> moveStyleImport(
    String importId,
    ImportPosition? importPosition,
  ) async => _map.moveImport(importId, _resolveBeforeImportId(importPosition));

  @override
  Future<void> removeStyleImport(String importId) async =>
      _map.removeImport(importId);

  @override
  Future<Object> getStyleImportSchema(String importId) async {
    final raw = _map.getStyle().imports?.dartify();
    if (raw is List) {
      for (final e in raw) {
        if (e is Map && e['id'] == importId) {
          final data = e['data'];
          if (data is Map && data['schema'] != null) {
            return data['schema'] as Object;
          }
          break;
        }
      }
    }
    final schema = _map.getSchema(importId)?.dartify();
    return schema is Object ? schema : const <String, Object?>{};
  }

  @override
  Future<List<StyleObjectInfo?>> getStyleImports() async => [
    for (final id in _importIds()) StyleObjectInfo(id: id, type: ''),
  ];

  @override
  Future<Map<String, StylePropertyValue>> getStyleImportConfigProperties(
    String importId,
  ) async {
    final raw = _map.getConfig(importId)?.dartify();
    if (raw is! Map) return {};
    return {for (final e in raw.entries) '${e.key}': _wrap(e.value as Object?)};
  }

  @override
  Future<StylePropertyValue> getStyleImportConfigProperty(
    String importId,
    String config,
  ) async => _wrap(_map.getConfigProperty(importId, config)?.dartify());

  @override
  Future<void> setStyleImportConfigProperty(
    String importId,
    String config,
    Object value,
  ) async => _map.setConfigProperty(importId, config, value.jsify());

  @override
  Future<void> setStyleColorTheme(ColorTheme? colorTheme) async =>
      _map.setColorTheme(colorTheme?.toJson().jsify());

  @override
  Future<void> setStyleImportColorTheme(
    String importId,
    ColorTheme? colorTheme,
  ) async => _map.setImportColorTheme(importId, colorTheme?.toJson().jsify());

  @override
  Future<void> setStyleAtmosphere(String? properties) async =>
      _map.setFog(_decodeJs(properties));

  @override
  Future<StylePropertyValue> getStyleAtmosphereProperty(
    String property,
  ) async => _styleObjectProperty(_map.getFog(), property);

  @override
  Future<void> setStyleAtmosphereProperty(
    String property,
    Object value,
  ) async =>
      _map.setFog(_withStyleObjectProperty(_map.getFog(), property, value));

  @override
  Future<void> setStyleSnow(String? properties) async =>
      _map.setSnow(_decodeJs(properties));

  @override
  Future<StylePropertyValue> getStyleSnowProperty(String property) async =>
      _styleObjectProperty(_map.getSnow(), property);

  @override
  Future<void> setStyleSnowProperty(String property, Object value) async =>
      _map.setSnow(_withStyleObjectProperty(_map.getSnow(), property, value));

  @override
  Future<void> setStyleRain(String? properties) async =>
      _map.setRain(_decodeJs(properties));

  @override
  Future<StylePropertyValue> getStyleRainProperty(String property) async =>
      _styleObjectProperty(_map.getRain(), property);

  @override
  Future<void> setStyleRainProperty(String property, Object value) async =>
      _map.setRain(_withStyleObjectProperty(_map.getRain(), property, value));

  JSAny? _decodeJs(String? json) =>
      json == null ? null : (jsonDecode(json) as Object).jsify();

  /// Returns the value of [property] in the GL JS style object [object],
  /// such as the result of `getFog`.
  StylePropertyValue _styleObjectProperty(JSAny? object, String property) {
    final properties = object?.dartify();
    return _wrap(
      properties is core.Map ? properties[property] as Object? : null,
      property: property,
    );
  }

  /// Returns a copy of the GL JS style object [object] with [property] set
  /// to [value]. GL JS has no setter for a single property of these objects.
  JSAny? _withStyleObjectProperty(
    JSAny? object,
    String property,
    Object value,
  ) {
    final properties = object?.dartify();
    return <Object?, Object?>{
      if (properties is core.Map) ...properties,
      property: value,
    }.jsify();
  }

  @override
  Future<void> setStyleImportConfigProperties(
    String importId,
    Map<String, Object> configs,
  ) async => _map.setConfig(importId, configs.jsify()!);

  // ===== Layers =====

  @override
  Future<void> addStyleLayer(
    String properties,
    LayerPosition? layerPosition,
  ) async {
    _map.addLayer(jsonParse(properties), _resolveBeforeId(layerPosition));
  }

  @override
  Future<void> addPersistentStyleLayer(
    String properties,
    LayerPosition? layerPosition,
  ) async {
    // 1000 == `package:logging` SEVERE; gl-js has no persistent-layer
    // concept, so we degrade to a regular layer and emit a console warning.
    log(
      "Style.addPersistentStyleLayer() is not supported on web, adding as a regular layer",
      level: 1000,
    );
    return addStyleLayer(properties, layerPosition);
  }

  @override
  Future<bool> isStyleLayerPersistent(String layerId) async => false;

  @override
  Future<void> removeStyleLayer(String layerId) async =>
      _map.removeLayer(layerId);

  @override
  Future<bool> styleLayerExists(String layerId) async =>
      _map.getLayer(layerId) != null;

  @override
  Future<void> moveStyleLayer(
    String layerId,
    LayerPosition? layerPosition,
  ) async => _map.moveLayer(layerId, _resolveBeforeId(layerPosition));

  @override
  Future<List<StyleObjectInfo?>> getStyleLayers() async {
    final layers = _map.getStyle().layers?.toDart ?? const <JSLayer>[];
    return [for (final l in layers) StyleObjectInfo(id: l.id, type: l.type)];
  }

  @override
  Future<StylePropertyValue> getStyleLayerProperty(
    String layerId,
    String property,
  ) async {
    final dart = _map.getLayer(layerId)?.dartify();
    if (dart is! Map) {
      return StylePropertyValue(
        value: null,
        kind: StylePropertyValueKind.UNDEFINED,
      );
    }
    final spec = _normalizeColors(dart) as Map;
    final value =
        spec[property] ??
        (spec['paint'] is Map ? spec['paint'][property] : null) ??
        (spec['layout'] is Map ? spec['layout'][property] : null);
    return _wrap(value);
  }

  @override
  Future<void> setStyleLayerProperty(
    String layerId,
    String property,
    Object value,
  ) async {
    // TODO(roman.laitarenko): replace with a single setLayerProperty call when it is availabe in GL JS
    if (property == 'filter') {
      _map.setFilter(layerId, value.jsify());
      return;
    }
    if (property == 'minzoom') {
      _map.setLayerZoomRange(layerId, (value as num).toDouble(), null);
      return;
    }

    if (property == 'maxzoom') {
      _map.setLayerZoomRange(layerId, null, (value as num).toDouble());
      return;
    }

    final jsValue = value.jsify();
    if (kLayoutPropertyNames.contains(property)) {
      _map.setLayoutProperty(layerId, property, jsValue);
    } else {
      _map.setPaintProperty(layerId, property, jsValue);
    }
  }

  @override
  Future<String> getStyleLayerProperties(String layerId) async {
    final dart = _map.getLayer(layerId)?.dartify();
    if (dart is! Map) return '{}';
    return jsonEncode(_normalizeColors(dart) as Map);
  }

  @override
  Future<void> setStyleLayerProperties(
    String layerId,
    String properties,
  ) async {
    final parsed = jsonDecode(properties);
    if (parsed is! Map) return;
    for (final entry in parsed.entries) {
      final name = entry.key.toString();
      final value = entry.value as Object?;
      if (value == null) continue;
      await setStyleLayerProperty(layerId, name, value);
    }
  }

  // ===== Sources =====

  @override
  Future<void> addStyleSource(String sourceId, String properties) async {
    // The platform-interface source serializer bakes `id` into the JSON;
    // gl-js's `addSource(id, spec)` takes id as a separate arg and warns
    // ("sources.<id>: unknown property 'id'") — and fires a null-payload
    // error event that surfaces as a stray `null` in the browser console.
    // Strip it before handoff. Static `Object` typing so `.jsify()`
    // dispatches as an extension instead of via dynamic lookup.
    final Object spec = jsonDecode(properties);
    if (spec is Map) {
      spec.remove('id');
      // The platform-interface GeoJsonSource serializes `data` as a JSON-
      // encoded string (e.g. `'{"type":"FeatureCollection",...}'`). gl-js
      // treats a string `data` as a URL and fetches it, which 404s and
      // hits the dev-server SPA fallback (returns index.html); the model
      // sample above is the canonical reproducer. Parse the string back
      // into an object so gl-js takes the inline FeatureCollection path.
      if (spec['type'] == 'geojson') {
        // The facade's `GeoJsonSource.addToStyle` clears `_data` to `""`
        // before the non-volatile encode (it pushes the real payload via
        // `updateGeoJSON` afterwards), so `data` arrives here as either
        // null, an empty string, or — for a few code paths that bypass
        // that split — a JSON-encoded object literal. gl-js treats any
        // string `data` as a URL and fetches it, which on an empty/missing
        // URL hits the dev-server SPA fallback (returns index.html) and
        // surfaces as `Unexpected token '<'`. Seed with an empty
        // FeatureCollection for missing/empty data, or parse the JSON
        // string back into an object so gl-js takes the inline path.
        final data = spec['data'];
        if (data == null || (data is String && data.trimLeft().isEmpty)) {
          spec['data'] = const {'type': 'FeatureCollection', 'features': []};
        } else if (data is String) {
          final trimmed = data.trimLeft();
          if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
            spec['data'] = jsonDecode(data);
          }
        }
      }
    }
    _map.addSource(sourceId, spec.jsify()!);
  }

  @override
  Future<void> removeStyleSource(String sourceId) async {
    _map.removeSource(sourceId);
    _revokeImageSourceObjectUrl(sourceId);
  }

  @override
  Future<bool> styleSourceExists(String sourceId) async =>
      _map.getSource(sourceId) != null;

  @override
  Future<List<StyleObjectInfo?>> getStyleSources() async {
    final dart = _map.getStyle().sources?.dartify();
    if (dart is! Map) return const [];
    return [
      for (final entry in dart.entries)
        StyleObjectInfo(
          id: '${entry.key}',
          type:
              (entry.value is Map ? entry.value['type'] : '')?.toString() ?? '',
        ),
    ];
  }

  @override
  Future<String> getStyleSourceProperties(String sourceId) async {
    final source = _map.getSource(sourceId)?.serialize().dartify();
    if (source is! Map) return '{}';
    return jsonEncode(source);
  }

  @override
  Future<StylePropertyValue> getStyleSourceProperty(
    String sourceId,
    String property,
  ) async {
    final source = _map.getSource(sourceId)?.serialize().dartify();
    if (source is! Map) {
      return StylePropertyValue(
        value: null,
        kind: StylePropertyValueKind.UNDEFINED,
      );
    }
    return _wrap(source[property]);
  }

  @override
  Future<void> setStyleSourceProperty(
    String sourceId,
    String property,
    Object value,
  ) async {
    final source = _map.getSource(sourceId);
    if (source == null) {
      throw StateError('Style source "$sourceId" not found.');
    }
    final type = source.type;
    switch ((type, property)) {
      case ('geojson', 'data'):
        // The platform interface ships GeoJSON `data` as a Dart String. gl-js
        // accepts either a URL string or a parsed FeatureCollection / Feature
        // object — if we pass the raw JSON string through `setData`, gl-js
        // treats it as a URL and fails with a fetch error. Detect a JSON
        // payload by the leading character and feed gl-js the parsed object.
        Object payload = value;
        if (value is String) {
          final trimmed = value.trimLeft();
          if (trimmed.startsWith('{') || trimmed.startsWith('[')) {
            payload = jsonDecode(value) as Object;
          }
        }
        (source as JSGeoJSONSource).setData(payload.jsify()!);
      case ('image', 'url'):
        (source as JSImageSource).updateImage(
          JSImageSourceUpdateOptions(url: value as String),
        );
      case ('image', 'coordinates'):
        (source as JSImageSource).setCoordinates(_lngLatPairs(value));
      case (final type, 'tiles') when _tileSourceTypes.contains(type):
        (source as JSRasterTileSource).setTiles(value.jsify()!);
      case (final type, 'url') when _tileSourceTypes.contains(type):
        (source as JSRasterTileSource).setUrl((value as String).toJS);
      case (final type, 'minzoom') when _tileSourceTypes.contains(type):
        (source as JSRasterTileSource).setMinzoom((value as num).toDouble());
      case (final type, 'maxzoom') when _tileSourceTypes.contains(type):
        (source as JSRasterTileSource).setMaxzoom((value as num).toDouble());
      case ('model', 'models'):
        (source as JSModelSource).setModels(value.jsify()!);
      default:
        final specType = type == 'batched-model' ? 'model' : type;
        final unsupportedReason =
            webUnsupportedLiveSourceProperties[specType]?[property];
        if (unsupportedReason != null) {
          throw UnimplementedError(
            'Style.setStyleSourceProperty($property) on source type "$type" '
            'is not supported on web. $unsupportedReason',
          );
        }
        throw _ni('setStyleSourceProperty($property) on source type "$type"');
    }
  }

  /// The source types that share the gl-js tile source setters.
  static const _tileSourceTypes = {
    'raster',
    'raster-dem',
    'raster-array',
    'vector',
  };

  /// Converts `[[lng, lat], ...]` corner coordinates to gl-js pairs.
  JSArray<JSLngLatPair> _lngLatPairs(Object coordinates) => [
    for (final pair in coordinates as List)
      JSLngLatPair(
        ((pair as List)[0] as num).toDouble(),
        (pair[1] as num).toDouble(),
      ),
  ].toJS;

  @override
  Future<void> setStyleSourceProperties(
    String sourceId,
    String properties,
  ) async {
    final parsed = jsonDecode(properties);
    if (parsed is! Map) return;
    // gl-js only exposes live setters for `data`, `url`, `tiles`,
    // `minzoom`, `maxzoom`, `coordinates` and `models`; the rest of the
    // source spec is fixed at addSource time.
    // Callers (e.g. the generated source update tests) hand in the full
    // spec, so skip keys the singular setter doesn't handle instead of
    // erroring out on the first immutable property.
    for (final entry in parsed.entries) {
      final name = entry.key.toString();
      final value = entry.value as Object?;
      if (value == null) continue;
      try {
        await setStyleSourceProperty(sourceId, name, value);
      } on UnimplementedError catch (e) {
        // Property has no live setter on gl-js — write-once at addSource.
        log('setStyleSourceProperties: skipping "$name" — $e');
      }
    }
  }

  // ===== GeoJSON partial updates =====
  //
  // GL JS's `GeoJSONSource.updateData` merges by feature id. The mobile
  // `dataId` ticketing scheme has no gl-js analogue; we drop it and let
  // gl-js coalesce updates internally. The source must set
  // `GeoJsonSource.dynamicData` to accept these calls. GL JS reports a
  // refusal on its error event rather than throwing, so check here instead.
  //
  // Feature ids must be numeric (or numeric strings) for this merge — and
  // for feature state and querySourceFeatures/queryRenderedFeatures id
  // round-tripping in general — because GL JS re-encodes GeoJSON data into
  // real vector-tile PBF buffers internally, and the vector tile spec only
  // supports integer feature ids. Non-numeric ids are silently dropped at
  // that step. This is a GL JS platform limitation, not specific to this
  // plugin.

  @override
  Future<void> addGeoJSONSourceFeatures(
    String sourceId,
    String dataId,
    List<Feature> features,
  ) async => _updateGeoJSON(sourceId, features.map((f) => f.toJson()).toList());

  @override
  Future<void> updateGeoJSONSourceFeatures(
    String sourceId,
    String dataId,
    List<Feature> features,
  ) async => _updateGeoJSON(sourceId, features.map((f) => f.toJson()).toList());

  @override
  Future<void> removeGeoJSONSourceFeatures(
    String sourceId,
    String dataId,
    List<String> featureIds,
  ) async => _updateGeoJSON(sourceId, [
    // GL JS matches by strict equality on the feature id, so a numeric id
    // added as a number must be removed as a number, not the string this
    // method receives.
    for (final id in featureIds)
      {'type': 'Feature', 'id': num.tryParse(id) ?? id, 'geometry': null},
  ]);

  void _updateGeoJSON(String sourceId, List<Map<String, dynamic>> features) {
    final source = _map.getSource(sourceId);
    if (source == null || source.type != 'geojson') {
      throw StateError('GeoJSON source "$sourceId" not found.');
    }
    final geoJsonSource = source as JSGeoJSONSource;
    if (!geoJsonSource.isDynamic) {
      throw StateError(
        'GeoJSON source "$sourceId" does not accept feature updates. '
        'Set GeoJsonSource.dynamicData to true when you add the source.',
      );
    }
    final fc = {'type': 'FeatureCollection', 'features': features};
    geoJsonSource.updateData(fc.jsify()!);
  }

  // ===== Images =====
  //
  // gl-js `Map.addImage` errors when the id already exists, but the platform
  // contract replaces. A replacement with the same size and options uses the
  // cheaper `Map.updateImage`; any other replacement removes and re-adds.

  @override
  Future<bool> hasStyleImage(String imageId) async => _map.hasImage(imageId);

  @override
  Future<void> removeStyleImage(String imageId) async =>
      _map.removeImage(imageId);

  @override
  Future<void> addStyleImage(
    String imageId,
    double scale,
    StyleImage image,
    bool sdf,
    List<ImageStretches?> stretchX,
    List<ImageStretches?> stretchY,
    ImageContent? content,
  ) async {
    final jsImage = await image.toJSImage();
    final stretchesX = stretchX.whereType<ImageStretches>().toList();
    final stretchesY = stretchY.whereType<ImageStretches>().toList();
    if (_map.hasImage(imageId)) {
      final existing = _internalStyleImage(imageId);
      if (existing != null &&
          _hasSameLayout(
            existing,
            jsImage,
            scale,
            sdf,
            stretchesX,
            stretchesY,
            content,
          )) {
        _map.updateImage(imageId, jsImage);
        return;
      }
      _map.removeImage(imageId);
    }
    _map.addImage(
      imageId,
      jsImage,
      JSAddImageOptions(
        pixelRatio: scale,
        sdf: sdf,
        stretchX: stretchesX.toJS(),
        stretchY: stretchesY.toJS(),
        content: content?.toJS(),
      ),
    );
  }

  /// Whether [image] and its options match [existing], so that gl-js
  /// `Map.updateImage` can replace the pixels.
  bool _hasSameLayout(
    JSInternalStyleImage existing,
    JSSizedImage image,
    double scale,
    bool sdf,
    List<ImageStretches> stretchX,
    List<ImageStretches> stretchY,
    ImageContent? content,
  ) {
    final pixels = existing.data;
    if (pixels == null) return false;
    if (pixels.width != image.width || pixels.height != image.height) {
      return false;
    }
    return existing.pixelRatio == scale &&
        existing.sdf == sdf &&
        listEquals(existing.stretchX.toImageStretches(), stretchX) &&
        listEquals(existing.stretchY.toImageStretches(), stretchY) &&
        existing.content?.toImageContent() == content;
  }

  /// Object URLs that currently back image sources, by source id. gl-js
  /// re-reads the current URL on coordinates-only updates, so a URL is
  /// revoked only after a new one replaces it or the source is removed.
  final _imageSourceObjectUrls = <String, String>{};

  @override
  Future<void> updateStyleImageSourceImage(
    String sourceId,
    StyleImage image,
  ) async {
    final source = _map.getSource(sourceId);
    if (source == null || source.type != 'image') {
      throw ArgumentError.value(sourceId, 'sourceId', 'is not an image source');
    }
    final imageSource = source as JSImageSource;
    final url = web.URL.createObjectURL(await image.toBlob());
    imageSource.updateImage(JSImageSourceUpdateOptions(url: url));
    _revokeImageSourceObjectUrl(sourceId);
    _imageSourceObjectUrls[sourceId] = url;
  }

  void _revokeImageSourceObjectUrl(String sourceId) {
    final url = _imageSourceObjectUrls.remove(sourceId);
    if (url != null) web.URL.revokeObjectURL(url);
  }

  /// A new style removes all sources without [removeStyleSource], so their
  /// object URLs are revoked here.
  void _revokeAllImageSourceObjectUrls() {
    for (final url in _imageSourceObjectUrls.values) {
      web.URL.revokeObjectURL(url);
    }
    _imageSourceObjectUrls.clear();
  }

  @override
  void dispose() {
    _map.off(JSMapEvents.styleLoad, _syncLabelFadeListener);
    _map.off(JSMapEvents.styleData, _syncLabelFadeListener);
    _revokeAllImageSourceObjectUrls();
  }

  @override
  Future<StyleImageRgba?> getStyleImage(String imageId) async {
    if (!_map.hasImage(imageId)) return null;
    final style = _internalStyle;
    if (style == null) {
      throw UnsupportedError(
        'Style.getStyleImage() is not supported by this GL JS version',
      );
    }
    return style.getImage(imageId)?.data?.toStyleImage();
  }

  /// The internal gl-js style, or null when its `getImage` is not available.
  JSInternalStyle? get _internalStyle {
    final style = _map.internalStyle;
    return style != null && style.has('getImage') ? style : null;
  }

  JSInternalStyleImage? _internalStyleImage(String imageId) =>
      _internalStyle?.getImage(imageId);

  // ===== Models =====

  @override
  Future<void> addStyleModel(String modelId, String modelUri) async {
    // Callers commonly pass `asset://assets/foo.glb`; gl-js will try to
    // fetch that scheme verbatim and fail. Route through the same Flutter-
    // asset resolver MapboxMapsFlutter.getFlutterAssetPath uses so the URI
    // ends up as a relative path gl-js can fetch from the deployed host.
    final resolved = await MapboxMapsFlutterPlatform.instance.mapboxMapsOptions
        .getFlutterAssetPath(modelUri);
    _map.addModel(modelId, resolved ?? modelUri);
  }

  @override
  Future<void> removeStyleModel(String modelId) async =>
      _map.removeModel(modelId);

  // ===== Lights =====

  /// The style in which [setLight] set the flat light. GL JS does not add
  /// this light to the style JSON.
  JSStyle? _flatLightStyle;

  /// Returns the flat light, or null if the style does not set one.
  ///
  /// GL JS always has a flat light and uses a default one when the style
  /// does not set it. Android and iOS have a flat light only after the style
  /// JSON or [setLight] sets one. Thus the default flat light of GL JS is
  /// returned as null, to agree with Android and iOS.
  JSFlatLight? _flatLight() {
    final style = _map.style;
    if (style == null) return null;
    final isSet =
        (_flatLightStyle?.strictEquals(style).toDart ?? false) ||
        _hasFlatLight(style.stylesheet);
    return isSet ? style.light : null;
  }

  static bool _hasFlatLight(JSStyleSpecification stylesheet) =>
      stylesheet.light != null ||
      (stylesheet.lights?.toDart.any((light) => light.type == 'flat') ?? false);

  @override
  Future<List<StyleObjectInfo?>> getStyleLights() async => [
    for (final light in _lights3D())
      StyleObjectInfo(id: light.id, type: light.type),
    if (_flatLight() case final flat?)
      StyleObjectInfo(id: flat.id, type: 'flat'),
  ];

  /// Replaces the flat light.
  ///
  /// GL JS merges new light properties into the old ones, but Android and iOS
  /// replace the light. Thus each property without a value gets its
  /// style-spec default, to remove the old value as Android and iOS do.
  @override
  Future<void> setLight(FlatLight flatLight) async {
    _map.setLights(
      [
        JSLightSpecification(
          id: flatLight.id,
          type: 'flat',
          properties:
              {
                    ...flatLightResetValues,
                    ..._dartProperties(flatLight.toJSProperties()),
                  }.jsify()
                  as JSObject,
        ),
      ].toJS,
    );
    _flatLightStyle = _map.style;
  }

  @override
  Future<void> setLights(
    AmbientLight ambientLight,
    DirectionalLight directionalLight,
  ) async {
    // Remove the old lights, so that their properties do not merge into the
    // new lights. Android and iOS also replace the lights.
    _map.setLights(null);
    _map.setLights(
      [
        JSLightSpecification(
          id: ambientLight.id,
          type: 'ambient',
          properties: ambientLight.toJSProperties(),
        ),
        JSLightSpecification(
          id: directionalLight.id,
          type: 'directional',
          properties: directionalLight.toJSProperties(),
        ),
      ].toJS,
    );
  }

  @override
  Future<StylePropertyValue> getStyleLightProperty(
    String id,
    String property,
  ) async => _wrap(
    _normalizeColors(_lightPropertyValue(id, property)),
    property: property,
  );

  @override
  Future<void> setStyleLightProperty(
    String id,
    String property,
    Object value,
  ) async {
    // Throw the gl-native errors, as Android and iOS do. GL JS only warns
    // about an unknown property.
    final lights = _lights3D();
    if (lights.isEmpty && _flatLight()?.id != id) {
      throw _lightError('Style lights are not set');
    }
    // Like Android and iOS, ignore an unknown id while the ambient and
    // directional lights exist.
    final type = lights.isEmpty
        ? 'flat'
        : lights.where((light) => light.id == id).firstOrNull?.type;
    if (type == null) return;
    if (!lightPropertyNames[type]!.contains(property)) {
      final light = type == 'flat' ? 'light' : '$type light';
      throw _lightError("$light doesn't support this property: $property");
    }
    // GL JS merges the given properties into the light, so the other
    // properties keep their values.
    _map.setLights(
      [
        JSLightSpecification(
          id: id,
          type: type,
          properties: {property: value}.jsify() as JSObject,
        ),
      ].toJS,
    );
  }

  /// Returns the ambient and the directional light, or no lights.
  ///
  /// The ambient light is first, as on Android and iOS. GL JS returns the
  /// directional light first.
  List<JSLightSpecification> _lights3D() {
    final lights = _map.getLights()?.toDart ?? const [];
    return [
      for (final type in const ['ambient', 'directional'])
        ...lights.where((light) => light.type == type),
    ];
  }

  Object? _lightPropertyValue(String id, String property) {
    for (final light in _lights3D()) {
      if (light.id == id) return _dartProperties(light.properties)[property];
    }
    final flat = _flatLight();
    if (flat == null || flat.id != id) return null;
    return _dartProperties(flat.getLight())[property];
  }

  static Map<String, Object> _dartProperties(JSObject? properties) => {
    for (final MapEntry(:key, :value)
        in (properties.dartify() as Map? ?? const {}).entries)
      '$key': ?value,
  };

  static PlatformException _lightError(String message) =>
      PlatformException(code: 'light-error', message: message);

  // ===== Terrain =====

  @override
  Future<void> setStyleTerrain(String properties) async {
    final Object? parsed = jsonDecode(properties);
    if (parsed is! core.Map) {
      throw ArgumentError.value(
        properties,
        'properties',
        'Expected a JSON object.',
      );
    }
    _map.setTerrain(parsed.jsify());
  }

  @override
  Future<StylePropertyValue> getStyleTerrainProperty(String property) async {
    final terrain = _map.getTerrain()?.dartify();
    if (terrain is! core.Map || !terrain.containsKey(property)) {
      return StylePropertyValue(
        value: null,
        kind: StylePropertyValueKind.UNDEFINED,
      );
    }
    return _wrap(terrain[property], property: property);
  }

  @override
  Future<void> setStyleTerrainProperty(String property, Object value) async {
    _map.setTerrain(<String, Object>{property: value}.jsify());
  }

  @override
  Future<void> removeStyleTerrain() async => _map.setTerrain(null);

  // ===== Projection =====

  @override
  Future<StyleProjection?> getProjection() async {
    final projection = _map.getProjection()?.dartify();
    if (projection is! core.Map) return null;
    final type = StyleProjectionType.values.asNameMap()[projection['name']];
    if (type == null) return null;
    if (type != StyleProjectionType.albers) return createStyleProjection(type);
    return createStyleProjection(
      type,
      center: switch (projection['center']) {
        [final num lng, final num lat] => Point(
          coordinates: Position(lng, lat),
        ),
        _ => null,
      },
      parallels: switch (projection['parallels']) {
        [final num lat0, final num lat1] => (
          start: lat0.toDouble(),
          end: lat1.toDouble(),
        ),
        _ => null,
      },
    );
  }

  @override
  Future<void> setProjection(StyleProjection projection) async =>
      _map.setProjection(
        {
          'name': projection.styleProjectionType.name,
          if (projection.center case final center?)
            'center': [center.coordinates.lng, center.coordinates.lat],
          if (projection.parallels case final parallels?)
            'parallels': [parallels.start, parallels.end],
        }.jsify()!,
      );

  // ===== Custom geometry sources =====

  @override
  Future<void> invalidateStyleCustomGeometrySourceTile(
    String sourceId,
    CanonicalTileID tileId,
  ) => throw UnsupportedError(
    'Style.invalidateStyleCustomGeometrySourceTile is not supported on web.',
  );
  @override
  Future<void> invalidateStyleCustomGeometrySourceRegion(
    String sourceId,
    CoordinateBounds bounds,
  ) => throw UnsupportedError(
    'Style.invalidateStyleCustomGeometrySourceRegion is not supported on web.',
  );

  // ===== Misc =====

  @override
  Future<void> localizeLabels(String locale, List<String>? layerIds) =>
      throw UnsupportedError(
        'Style.localizeLabels is not supported on web. '
        'Use MapboxMapsOptions.setLanguage instead.',
      );

  @override
  Future<List<FeaturesetDescriptor>> getFeaturesets() async => [
    ..._map.getFeaturesetDescriptors().toDart.map(
      (descriptor) => FeaturesetDescriptor(
        featuresetId: descriptor.featuresetId,
        importId: descriptor.importId,
        layerId: descriptor.layerId,
      ),
    ),
    for (final importId in _importIds())
      ..._map
          .getFeaturesetDescriptors(importId)
          .toDart
          .map(
            (descriptor) => FeaturesetDescriptor(
              featuresetId: descriptor.featuresetId,
              importId: descriptor.importId,
              layerId: descriptor.layerId,
            ),
          ),
  ];

  // ===== Helpers =====

  /// Resolves a [LayerPosition] to gl-js's `beforeId` argument. Mirrors
  /// gl-native's `above` → `below` → `at` precedence so the misuse case
  /// (multiple fields set) behaves identically across platforms.
  String? _resolveBeforeId(LayerPosition? position) {
    if (position == null) return null;
    final layers = _map.getStyle().layers?.toDart ?? const <JSLayer>[];
    if (position.above != null) {
      final index = layers.indexWhere((l) => l.id == position.above);
      if (index == -1) {
        return null;
      }
      return index + 1 < layers.length ? layers[index + 1].id : null;
    }
    if (position.below != null) return position.below;
    if (position.at != null) {
      final at = position.at!;
      if (at >= 0 && at < layers.length) return layers[at].id;
    }
    return null;
  }

  String? _resolveBeforeImportId(ImportPosition? position) {
    if (position == null) return null;
    final ids = _importIds();
    if (position.above != null) {
      final i = ids.indexOf(position.above!);
      if (i == -1) return null;
      return i + 1 < ids.length ? ids[i + 1] : null;
    }
    if (position.below != null) return position.below;
    if (position.at != null) {
      final at = position.at!;
      if (at >= 0 && at < ids.length) return ids[at];
    }
    return null;
  }

  List<String> _importIds() {
    final raw = _map.getStyle().imports?.dartify();
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map && e['id'] is String) e['id'] as String,
    ];
  }

  /// Id of the import that follows [importId] in the current order — the
  /// `beforeImportId` value `addImport` needs to re-insert at the same slot
  /// after a remove. Null when [importId] is missing or already last.
  String? _siblingAfterImport(String importId) {
    final ids = _importIds();
    final i = ids.indexOf(importId);
    return (i >= 0 && i + 1 < ids.length) ? ids[i + 1] : null;
  }

  /// Merges [importId]'s current config (as reported by gl-js) with the
  /// caller-supplied [overrides], with the overrides winning on key
  /// collisions. Used by `updateStyleImportWith*` to preserve existing
  /// config across the remove+add emulation, matching gl-native's documented
  /// merge semantics. Returns null when the resulting map would be empty so
  /// the binding omits the `config` field on the import spec — gl-js may
  /// otherwise treat an explicit `{}` as a reset.
  Map<String, Object>? _mergedImportConfig(
    String importId,
    Map<String, Object>? overrides,
  ) {
    final existing = _map.getConfig(importId)?.dartify();
    final merged = <String, Object>{};
    if (existing is Map) {
      for (final entry in existing.entries) {
        final value = entry.value;
        if (value is Object) merged['${entry.key}'] = value;
      }
    }
    if (overrides != null) merged.addAll(overrides);
    return merged.isEmpty ? null : merged;
  }

  /// Wraps an already-dartified value into a [StylePropertyValue]. The
  /// receiver is intentionally typed `Object?` rather than `dynamic` so the
  /// extension-method dispatch inside the function resolves statically;
  /// callers that hand in a `dynamic` from a `Map<dynamic, dynamic>` get
  /// the implicit-cast for free.
  StylePropertyValue _wrap(Object? value, {String? property}) {
    if (value == null) {
      return StylePropertyValue(
        value: null,
        kind: StylePropertyValueKind.UNDEFINED,
      );
    }
    if (property != null &&
        property.endsWith('-transition') &&
        value is core.Map) {
      return StylePropertyValue(
        value: value,
        kind: StylePropertyValueKind.TRANSITION,
      );
    }
    // A list is only an expression if its head is one of the style-spec
    // expression operators; otherwise it's a constant (e.g. a numeric pair
    // like [x, y] for *-translate, or a list of font names for text-font).
    final kind =
        (value is List &&
            value.isNotEmpty &&
            value.first is String &&
            expressionOperators.contains(value.first))
        ? StylePropertyValueKind.EXPRESSION
        : StylePropertyValueKind.CONSTANT;
    return StylePropertyValue(value: value, kind: kind);
  }

  /// Match `rgb(r, g, b)` and `rgba(r, g, b, a)`. Components allow
  /// integers and decimals to accommodate gl-js's variable output format.
  static final _rgbaPattern = RegExp(
    r'^rgba?\(\s*([\d.]+)\s*,\s*([\d.]+)\s*,\s*([\d.]+)(?:\s*,\s*([\d.]+))?\s*\)$',
  );

  /// Walk a serialized spec and rewrite values into the shape the generated
  /// layer deserializers expect:
  ///   * `"rgba(r, g, b, a)"` / `"rgb(r, g, b)"` → `["rgba"/"rgb", …]` lists
  ///     (gl-js returns colors as CSS strings; mobile returns them as
  ///     spec lists, which `toRGBAInt` consumes.)
  ///   * `["string", X]` / `["number", X]` / `["boolean", X]` /
  ///     `["literal", X]` → `X` — gl-native silently evaluates these
  ///     "no-op" expressions before serializing; matching that here lets
  ///     deserializers that treat the slot as a constant (e.g. visibility-
  ///     as-enum) round-trip identically to mobile.
  /// Only descends through Maps. Lists are kept opaque so non-trivial
  /// expressions (`["interpolate", …]`, `["get", …]`, …) survive verbatim.
  Object? _normalizeColors(Object? value) {
    if (value is String) {
      final m = _rgbaPattern.firstMatch(value);
      if (m == null) return value;
      final r = num.parse(m.group(1)!);
      final g = num.parse(m.group(2)!);
      final b = num.parse(m.group(3)!);
      final a = m.group(4);
      return a == null
          ? <Object>['rgb', r, g, b]
          : <Object>['rgba', r, g, b, num.parse(a)];
    }
    if (value is List &&
        value.length == 2 &&
        const {
          'string',
          'number',
          'boolean',
          'literal',
        }.contains(value.first)) {
      return value[1];
    }
    if (value is List &&
        value.length == 3 &&
        value.first == '==' &&
        _isLiteralPrimitive(value[1]) &&
        _isLiteralPrimitive(value[2])) {
      // gl-native evaluates trivial constant comparisons before serializing
      // (e.g. `["==", true, true]` → `true`), so the layer deserializer's
      // plain-bool getter sees a literal. gl-js stores the array verbatim;
      // mirror gl-native's evaluation here when both sides are literals.
      return value[1] == value[2];
    }
    if (value is Map) {
      return <String, Object?>{
        for (final entry in value.entries)
          '${entry.key}': _normalizeLayerEntry(
            '${entry.key}',
            _normalizeColors(entry.value),
          ),
      };
    }
    return value;
  }

  /// Returns true for values that can stand on their own as a style property
  /// constant: numbers, strings, booleans, and null. Used to spot trivial
  /// constant expressions like `["==", true, true]` that gl-native folds
  /// away during serialize.
  static bool _isLiteralPrimitive(Object? value) =>
      value == null || value is num || value is String || value is bool;

  /// Per-property fixups that run after the generic walker. Currently:
  ///   * `text-field` — gl-native serializes plain string text as the
  ///     `["format", "...", {}]` expression form (the only shape the layer
  ///     deserializer's `textFieldExpression` getter recognizes). gl-js
  ///     keeps the original string; mirror gl-native's wrap here so the
  ///     mobile contract round-trips.
  Object? _normalizeLayerEntry(String key, Object? value) {
    if (key == 'text-field' && value is String) {
      return <Object>['format', value, <String, Object?>{}];
    }
    return value;
  }
}

UnimplementedError _ni(String method) =>
    UnimplementedError('Style.$method is not yet implemented on web.');
