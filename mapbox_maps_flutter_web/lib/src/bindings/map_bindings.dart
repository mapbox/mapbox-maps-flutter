@JS('mapboxgl')
library;

import 'dart:js_interop';

import 'package:web/web.dart';

import 'indoor_bindings.dart';
import 'interaction_bindings.dart';
import 'json_helpers.dart';
import 'location_bindings.dart';
import 'ornament_bindings.dart';
import 'viewport_bindings.dart';

export 'camera_bindings.dart';
export 'indoor_bindings.dart';
export 'interaction_bindings.dart';
export 'location_bindings.dart';
export 'ornament_bindings.dart';
export 'viewport_bindings.dart';

@JS()
external String accessToken;

@JS()
external String baseApiUrl;

@JS()
external void setSdkInfo(String info);

// ===== Foundation =====

/// JS plain object viewed as a key/value dictionary. Use [toDart] to
/// convert into a Dart [Map].
@JS()
extension type JSDictionary<K, V>._(JSObject _) implements JSObject {
  factory JSDictionary.fromJson(String json) =>
      JSDictionary._(jsonParse(json) as JSObject);

  factory JSDictionary.fromDart(Map<K, V> map) =>
      JSDictionary._(map.jsify()! as JSObject);

  Map<K, V> toDart() => (dartify() as Map?)?.cast<K, V>() ?? <K, V>{};
}

/// GeoJSON geometry object. Same shape as [JSDictionary] but kept as a
/// distinct nominal type so geometry-specific helpers can be added here.
@JS()
extension type JSGeometry._(JSObject _)
    implements JSDictionary<String?, Object?> {}

/// Identifier value — GL JS types feature/source ids as `string | number`.
/// Numeric ids are treated as integers (the typical tile-feature shape).
@JS()
extension type JSIdentifier._(JSAny _) implements JSAny {
  String toDart() {
    if (isA<JSString>()) return (this as JSString).toDart;
    if (isA<JSNumber>()) return (this as JSNumber).toDartInt.toString();
    return '';
  }
}

@JS()
external void clearStorage(JSFunction callback);

@JS()
@anonymous
extension type JSMapOptions._(JSObject _) implements JSObject {
  external factory JSMapOptions({
    required HTMLDivElement container,
    double? minZoom,
    bool? preserveDrawingBuffer,
    JSString? style,
    JSFunction? transformRequest,
  });

  external set language(String value);
  external set worldview(String value);
  external set crossSourceCollisions(bool value);
  external set localFontFamily(String value);

  /// A font family string, or `false` to load all glyphs from the server.
  external set localIdeographFontFamily(JSAny value);
}

/// GL JS `RequestParameters`, returned from the `transformRequest` option.
@JS()
@anonymous
extension type JSRequestParameters._(JSObject _) implements JSObject {
  external factory JSRequestParameters({required String url, JSAny? headers});
}

@JS('LngLat')
extension type JSLngLat._(JSObject _) implements JSObject {
  external JSLngLat(double lng, double lat);
  external double get lng;
  external double get lat;
}

/// `[longitude, latitude]` array pair — GL JS's `LngLatLike` array form.
/// Used wherever the engine expects a coordinate as a 2-element array
/// rather than a [JSLngLat] instance (e.g. `ImageSource.coordinates`,
/// `StyleSpec.center`).
extension type JSLngLatPair._(JSArray<JSNumber> _)
    implements JSArray<JSNumber> {
  factory JSLngLatPair(double lng, double lat) =>
      JSLngLatPair._(<JSNumber>[lng.toJS, lat.toJS].toJS);

  double get lng => _[0].toDartDouble;
  double get lat => _[1].toDartDouble;
}

/// GL JS's `Point` (`@mapbox/point-geometry`). Pixel coordinate within the
/// map container; satisfies `PointLike` wherever GL JS accepts one.
@JS('Point')
extension type JSScreenPoint._(JSObject _) implements JSObject {
  external JSScreenPoint(double x, double y);
  external double get x;
  external double get y;
}

/// Geometry argument to `queryRenderedFeatures`: a [JSScreenPoint], or a
/// two-element [JSArray] of [JSScreenPoint] forming a bounding box.
extension type JSQueryGeometry._(JSAny _) implements JSAny {
  JSQueryGeometry.fromPoint(JSScreenPoint point) : this._(point);
  JSQueryGeometry.fromBox(JSArray<JSScreenPoint> box) : this._(box);
}

/// The root-level camera fields from a Mapbox style specification.
@JS()
@anonymous
extension type JSStyleSpec._(JSObject _) implements JSObject {
  external JSLngLatPair? get center;
  external double? get zoom;
  external double? get bearing;
  external double? get pitch;
}

@JS('Map')
extension type JSMap._(JSObject _) implements JSObject {
  external JSMap(JSMapOptions container);
  external void on(String event, JSFunction callback);
  external void off(String event, JSFunction callback);
  external void once(String event, JSFunction callback);

  /// Returns a Promise that resolves when the event fires once.
  @JS('once')
  external JSPromise<JSAny> onceAsync(String event);

  /// Instantly sets the camera to the given options.
  external void jumpTo(JSCameraOptions options);

  /// Animates the camera to the given options using an ease animation.
  external void easeTo(JSCameraOptions options);

  /// Animates the camera to the given options using a fly animation.
  external void flyTo(JSCameraOptions options);

  /// Fits the map to the given geographical bounds.
  external void fitBounds(JSAny bounds, JSFitBoundsOptions? options);

  /// Stops any current camera animation.
  external void stop();

  /// Whether a camera animation is running.
  external bool isEasing();

  /// Whether a camera animation or a user gesture moves the camera.
  external bool isMoving();
  external bool getRenderWorldCopies();

  /// Returns the map's current center as a LngLat object.
  external JSLngLat getCenter();

  /// Returns the map's current zoom level.
  external double getZoom();

  /// Returns the map's current bearing (rotation).
  external double getBearing();

  /// Returns the map's current pitch (tilt).
  external double getPitch();

  /// Returns the language used for map labels and UI, if set.
  external String? getLanguage();

  /// Sets the language used for map labels and UI; reloads the sources that
  /// carry localized labels.
  ///
  /// Omit [language] to clear it. Passing `null` is sent as JavaScript `null`,
  /// which the scale bar cannot format.
  external void setLanguage([String? language]);

  /// Returns the map's worldview code, if set.
  external String? getWorldview();

  /// Sets the map's worldview; reloads the sources that carry worldview-
  /// dependent features.
  external void setWorldview(String? worldview);

  /// Returns the HTMLElement the map is rendered into.
  external HTMLElement getContainer();

  /// Returns the map's `<canvas>` element.
  external HTMLCanvasElement getCanvas();

  /// Forces a single repaint of the map.
  external void triggerRepaint();

  /// One-finger pan handler.
  external JSDragPanHandler get dragPan;

  /// Right-click / two-finger rotate handler.
  external JSDragRotateHandler get dragRotate;

  /// Mouse-wheel / trackpad-pinch zoom handler.
  external JSGestureHandler get scrollZoom;

  /// Shift+drag box-zoom handler.
  external JSGestureHandler get boxZoom;

  /// Two-finger vertical pitch handler.
  external JSGestureHandler get touchPitch;

  /// Two-finger pinch zoom (and rotate) handler.
  external JSTouchZoomRotateHandler get touchZoomRotate;

  /// Double-click zoom-in handler.
  external JSGestureHandler get doubleClickZoom;

  /// Keyboard shortcut handler (+/-, arrows, shift+arrows).
  external JSKeyboardHandler get keyboard;

  /// Returns the map's style specification object.
  external JSStyleSpec getStyle();

  /// Loads a new style by URI (`mapbox://styles/...`) or inline JSON object.
  external void setStyle(JSAny style);

  external JSStyle? get style;

  /// Returns the glyphs URL of the root style, if the root style sets one.
  external String? getGlyphsUrl();

  /// Sets the glyphs URL of the root style.
  external void setGlyphsUrl(String url);

  /// Returns whether the map's style is fully loaded.
  external bool isStyleLoaded();

  /// Recalculates the map's dimensions and re-renders.
  external void resize();

  /// Debug overlay flags. Each flag re-renders the map when set.
  external bool showTileBoundaries;
  external bool showParseStatus;
  external bool showCollisionBoxes;
  external bool showOverdrawInspector;
  external bool showTerrainWireframe;
  external bool showLayers2DWireframe;
  external bool showLayers3DWireframe;
  external bool showPadding;
  external bool showTimestamps;
  external bool showCameraDebug;
  external bool showLightDebug;
  external bool showModelBounds;

  /// Cleans up all resources associated with this map instance:
  /// destroys the WebGL context, removes DOM elements, clears event listeners.
  external void remove();

  /// Registers an interaction (gesture handler) under [id]. GL JS throws if
  /// [id] is already registered.
  external void addInteraction(String id, JSInteraction interaction);

  /// Removes an interaction previously registered with [addInteraction].
  /// No-op when [id] is unknown.
  external void removeInteraction(String id);

  /// Attaches an `IControl` (e.g. a `GeolocateControl`) to the map, in the
  /// given corner. When [position] is omitted GL JS falls back to the
  /// control's own `getDefaultPosition()`, or `'top-right'` if it has none.
  external void addControl(JSControl control, [JSControlPosition? position]);

  /// Removes a previously attached control. No-op when the control was
  /// never added.
  external void removeControl(JSControl control);

  /// Synthesizes an event of [type] with the given [data] payload and
  /// dispatches it to all listeners (including interactions).
  external void fire(String type, JSObject? data);
}

/// A GL JS `FilterSpecification`: an expression array such as
/// `['==', ['get', 'id'], 3]`. The platform interface carries filters as
/// JSON-encoded strings, so [fromJson] parses one into the array GL JS wants.
extension type FilterSpecification._(JSArray<JSAny?> _)
    implements JSArray<JSAny?> {
  factory FilterSpecification.fromJson(String json) =>
      FilterSpecification._(jsonParse(json) as JSArray<JSAny?>);
}

/// Options passed to [JSMapQueryExtension.queryRenderedFeatures].
///
/// Null fields are omitted; GL JS skips `layers`/`filter` when falsy.
@JS()
@anonymous
extension type JSQueryRenderedFeaturesOptions._(JSObject _)
    implements JSObject {
  external factory JSQueryRenderedFeaturesOptions({
    JSArray<JSString>? layers,
    FilterSpecification? filter,
    JSTargetDescriptor? target,
  });
}

/// Options passed to [JSMapQueryExtension.querySourceFeatures].
///
/// Null fields are omitted; GL JS skips `sourceLayer`/`filter` when falsy.
@JS()
@anonymous
extension type JSQuerySourceFeaturesOptions._(JSObject _) implements JSObject {
  external factory JSQuerySourceFeaturesOptions({
    String? sourceLayer,
    JSArray<JSAny?>? filter,
  });
}

/// GL JS feature-state target: `FeatureSelector` | `GeoJSONFeature` | `TargetFeature`.
///
/// All three are plain objects at runtime; GL JS discriminates by the presence
/// of `target` vs `source`. Concrete interop types implement this nominally.
extension type JSFeatureStateFeature._(JSObject _) implements JSObject {}

/// A GL JS `MapboxGeoJSONFeature` as returned by the feature-query methods.
@JS()
extension type JSMapFeature._(JSObject _) implements JSFeatureStateFeature {
  external String get type;
  external JSGeometry? get geometry;
  external JSDictionary<String?, Object?> get properties;
  external JSIdentifier? get id;
  external String get source;
  external String? get sourceLayer;
  external JSObject? get state;

  /// The style layer the feature was rendered in (only set for
  /// [JSMapQueryExtension.queryRenderedFeatures] results).
  external JSFeatureLayer? get layer;
}

/// The style layer a [JSMapFeature] was rendered in.
@JS()
extension type JSFeatureLayer._(JSObject _) implements JSObject {
  external String get id;
}

/// GL JS `FeatureSelector` — identifies a feature within a style source.
@JS()
@anonymous
extension type JSFeatureSelector._(JSObject _)
    implements JSFeatureStateFeature {
  external factory JSFeatureSelector({
    required String source,
    String? sourceLayer,
    String? id,
  });
}

/// Feature query and feature-state methods on [JSMap].
extension JSMapQueryExtension on JSMap {
  /// Returns features rendered at [geometry].
  ///
  /// [geometry] may be a single [JSScreenPoint], an array of two
  /// [JSScreenPoint] forming a bounding box, or null to query the entire
  /// viewport.
  external JSArray<JSMapFeature> queryRenderedFeatures(
    JSQueryGeometry? geometry,
    JSQueryRenderedFeaturesOptions? options,
  );

  /// Returns features rendered for a featureset or layer target.
  @JS('queryRenderedFeatures')
  external JSArray<JSTargetFeature> queryRenderedFeaturesForTarget(
    JSQueryGeometry? geometry,
    JSQueryRenderedFeaturesOptions options,
  );

  /// Returns features from the source identified by [sourceId].
  external JSArray<JSMapFeature> querySourceFeatures(
    String sourceId,
    JSQuerySourceFeaturesOptions? options,
  );

  /// Merges [state] into the runtime state of [feature].
  external void setFeatureState(
    JSFeatureStateFeature feature,
    JSDictionary<String, Object?> state,
  );

  /// Returns the runtime state of [feature], or null when unset.
  external JSDictionary<String, Object?>? getFeatureState(
    JSFeatureStateFeature feature,
  );

  /// Clears [key] from [feature]'s state, or all keys when [key] is null.
  external void removeFeatureState(JSFeatureStateFeature feature, String? key);

  /// Clears the state of every feature in [target].
  external void resetFeatureStates(JSTargetDescriptor target);

  /// Returns featuresets in the root style, or in [importId] when supplied.
  external JSArray<JSTargetDescriptor> getFeaturesetDescriptors([
    String? importId,
  ]);
}

// ===== Event names =====

/// Mapbox GL JS event names that the web implementation subscribes to.
/// Kept as constants so callers can reference one name from bindings and
/// adapters without a typo-prone duplicate string.
class JSMapEvents {
  JSMapEvents._();

  static const load = 'load';
  static const styleLoad = 'style.load';
  static const styleImportLoad = 'style.import.load';
  static const styleData = 'styledata';
  static const idle = 'idle';

  /// Camera-position change. GL JS calls this `'move'`; renamed at the
  /// constant level to disambiguate from gesture events (mouse/touch
  /// `move` belongs to the gesture surface, not the camera surface).
  static const cameraMove = 'move';

  static const sourceData = 'sourcedata';
  static const renderStart = 'renderstart';
  static const render = 'render';
  static const styleImageMissing = 'styleimagemissing';
}

// ===== Event payload extern types =====

/// Payload of `styleimagemissing`. [id] is the image id that a layer
/// references but the style does not contain.
@JS()
@anonymous
extension type JSStyleImageMissingEvent._(JSObject _) implements JSObject {
  external String get id;
}

/// Shared shape of every Mapbox GL JS map event. Carries `type`; the full
/// object also exposes `target: JSMap` but we reach the map via closure
/// capture instead, so it isn't declared here.
@JS()
@anonymous
extension type JSMapBaseEvent._(JSObject _) implements JSObject {
  external String get type;
}

/// Payload of camera-related events (`movestart`, `move`, `moveend`).
/// Programmatic moves leave `originalEvent` null; keyboard-driven moves
/// carry a `KeyboardEvent`, pointer-driven ones a `MouseEvent`/`TouchEvent`.
@JS()
@anonymous
extension type JSMapMoveEvent._(JSObject _) implements JSObject {
  external Event? get originalEvent;
}

/// Payload of the `sourcedata` event (and the parent `data` event before
/// the Map re-fires it as `sourcedata`/`styledata`). Only the fields the
/// adapters read are declared.
@JS()
@anonymous
extension type JSMapDataEvent._(JSObject _) implements JSObject {
  /// `'source'` for a change of a source, `'style'` for a change of the
  /// whole style.
  external String? get dataType;

  /// Source id the event relates to, when `dataType == 'source'`.
  external String? get sourceId;

  /// True when every tile cache of the source has loaded its tiles.
  external bool? get isSourceLoaded;

  /// `'metadata'` when the source's spec or TileJSON loaded, `'content'`,
  /// `'visibility'` or `'error'` for other changes. Unset on a per-tile
  /// event.
  external String? get sourceDataType;

  /// The loaded tile when `dataType` is `'source'` and the event relates to
  /// the load of a tile, else null.
  external JSOverscaledTileID? get coord;

  /// The tile cache that loaded [coord]. One source can have several caches.
  external String? get sourceCacheId;

  /// The style that fired the event. Its scope is empty for the root style
  /// and set for an imported style.
  external JSEventStyle? get style;
}

/// GL JS `OverscaledTileID`.
@JS()
@anonymous
extension type JSOverscaledTileID._(JSObject _) implements JSObject {
  /// A number that identifies the tile, unique within a tile cache.
  external double get key;

  external JSCanonicalTileID get canonical;
}

/// GL JS `CanonicalTileID`.
@JS()
@anonymous
extension type JSCanonicalTileID._(JSObject _) implements JSObject {
  external int get z;
  external int get x;
  external int get y;
}

/// The `style` field of a GL JS data event.
@JS()
@anonymous
extension type JSEventStyle._(JSObject _) implements JSObject {
  external String? get scope;
}

/// Payload of camera-surface gesture events (`drag*` / `zoom*` / `rotate*`
/// / `pitch*`). Carries only `originalEvent`; `point`/`lngLat` are absent.
///
/// `originalEvent` is a `MouseEvent`/`TouchEvent` when a pointer/touch
/// gesture caused the change, a `KeyboardEvent` when the keyboard did (GL JS
/// fires these events for keyboard-driven zoom/rotate/pitch too), or null
/// for a programmatic camera change (e.g. a direct `flyTo` call, not caused
/// by any gesture handler).
@JS()
@anonymous
extension type JSGestureEventData._(JSObject _) implements JSObject {
  external Event? get originalEvent;
}

/// One of GL JS's toggleable gesture handlers (`dragPan`, `dragRotate`,
/// `scrollZoom`, `touchPitch`, `touchZoomRotate`, `doubleClickZoom`).
@JS()
extension type JSGestureHandler._(JSObject _) implements JSObject {
  external void enable();
  external void disable();
  external bool isEnabled();
}

/// `dragPan` handler. Adds read and write access to the pan inertia options.
@JS()
extension type JSDragPanHandler._(JSObject _) implements JSGestureHandler {
  /// Enables drag pan and replaces the inertia options with [options].
  /// Without [options], the inertia options reset to the defaults.
  external void enable([JSDragPanOptions? options]);
  external JSDragPanOptions getInertiaOptions();
  external void setInertiaOptions(JSDragPanOptions options);
}

/// GL JS `DragPanOptions`. An option that is not set uses its default value.
@JS()
@anonymous
extension type JSDragPanOptions._(JSObject _) implements JSObject {
  external num? get maxSpeed;
  external set maxSpeed(num? value);
}

/// `touchZoomRotate` handler — adds `disableRotation`/`enableRotation` for
/// turning off the rotate portion of pinch while keeping pinch-zoom on, and
/// `disableTapDragZoom`/`enableTapDragZoom` for turning off double-tap-and-
/// drag zoom while keeping pinch-zoom on.
@JS()
extension type JSTouchZoomRotateHandler._(JSObject _)
    implements JSGestureHandler {
  external void disableRotation();
  external void enableRotation();
  external bool isRotationEnabled();
  external void disableTapDragZoom();
  external void enableTapDragZoom();
  external bool isTapDragZoomEnabled();
}

/// `dragRotate` handler — adds `disablePitch`/`enablePitch` for turning off
/// ctrl+drag pitch while keeping ctrl+drag rotate on, and
/// `disableRotation`/`enableRotation` for the reverse.
@JS()
extension type JSDragRotateHandler._(JSObject _) implements JSGestureHandler {
  external void disablePitch();
  external void enablePitch();
  external bool isPitchEnabled();
  external void disableRotation();
  external void enableRotation();
  external bool isRotationEnabled();
}

/// Keyboard handler. Adds independent toggles for arrow-key pan, `+`/`-`
/// zoom, Shift+arrow rotate and Shift+arrow pitch.
@JS()
extension type JSKeyboardHandler._(JSObject _) implements JSGestureHandler {
  external void disablePan();
  external void enablePan();
  external bool isPanEnabled();
  external void disableZoom();
  external void enableZoom();
  external bool isZoomEnabled();
  external void disableBearing();
  external void enableBearing();
  external bool isBearingEnabled();
  external void disablePitch();
  external void enablePitch();
  external bool isPitchEnabled();
}
