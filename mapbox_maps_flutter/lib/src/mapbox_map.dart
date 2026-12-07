// ignore_for_file: experimental_member_use

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';
import 'package:meta/meta.dart';
import 'package:turf/turf.dart';

import 'annotations_manager.dart';
import 'attribution_settings.dart';
import 'compass_settings.dart';
import 'gestures_settings.dart';
import 'http_service.dart';
import 'indoor.dart';
import 'indoor_selector_settings.dart';
import 'location_settings.dart';
import 'logo_settings.dart';
import 'map_recorder.dart';
import 'projection.dart';
import 'scale_bar_settings.dart';
import 'style_manager.dart';

/// User-facing controller for a Mapbox map instance.
///
/// Application code and the [MapCreatedCallback] in [MapWidget] use this class.
/// Platform packages implement [MapboxMapPlatformInterface] directly.
///
/// Style APIs are available directly on this class, which extends
/// [StyleManager] (e.g. `mapboxMap.addLayer(...)`).
base class MapboxMap extends StyleManager implements MapboxMapInterface {
  final MapboxMapPlatformInterface _impl;

  @internal
  MapboxMap(this._impl) : super(_impl.style);

  // ===== Sub-interfaces =====

  /// Provides access to the map's style APIs.
  @Deprecated('Call style APIs on this map instance directly.')
  StyleManager get style => this;

  /// Provides access to gesture configuration.
  late final GesturesSettingsManager gestures = GesturesSettingsManager(
    _impl.gestures,
  );

  /// Provides access to the user location indicator.
  late final LocationSettingsManager location = LocationSettingsManager(
    _impl.location,
  );

  /// Provides access to the scale bar ornament settings.
  late final ScaleBarSettingsManager scaleBar = ScaleBarSettingsManager(
    _impl.scaleBar,
  );

  /// Provides access to the compass ornament settings.
  late final CompassSettingsManager compass = CompassSettingsManager(
    _impl.compass,
  );

  /// Provides access to the attribution ornament settings.
  late final AttributionSettingsManager attribution =
      AttributionSettingsManager(_impl.attribution);

  /// Provides access to the Mapbox logo ornament settings.
  late final LogoSettingsManager logo = LogoSettingsManager(_impl.logo);

  /// Provides access to the indoor floor selector settings.
  late final IndoorSelectorSettingsManager indoorSelector =
      IndoorSelectorSettingsManager(_impl.indoorSelector);

  /// Provides access to indoor floor state and selection.
  @experimental
  late final IndoorManager indoor = IndoorManager(_impl.indoor);

  /// Provides access to annotation manager creation.
  late final AnnotationManager annotations = AnnotationManager(
    _impl.annotations,
  );

  /// Provides access to HTTP request configuration.
  ///
  /// The settings are process-wide and apply to all maps.
  @Deprecated(
    'Use MapboxHttpService.instance. The settings apply to all maps, and a '
    'map is not necessary. This getter will be removed in v4.',
  )
  MapboxHttpService get httpService => MapboxHttpService.instance;

  /// Provides access to Spherical Mercator projection math.
  late final Projection projection = const Projection();

  /// Provides access to recording and replaying API calls on the map.
  ///
  /// Supported platforms: Android, iOS.
  @experimental
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web does not support the map recorder.')
  late final MapRecorder recorder = MapRecorder(_impl.mapRecorder);

  // ===== Gesture listeners =====

  OnMapScrollListener? _onMapScrollListener;
  StreamSubscription<MapContentGestureContext>? _scrollSubscription;

  @Deprecated('Subscribe to mapboxMap.gestures.pan.gestureEvents instead.')
  OnMapScrollListener? get onMapScrollListener => _onMapScrollListener;
  @Deprecated('Subscribe to mapboxMap.gestures.pan.gestureEvents instead.')
  set onMapScrollListener(OnMapScrollListener? listener) {
    _scrollSubscription?.cancel();
    _onMapScrollListener = listener;
    _scrollSubscription = listener == null
        ? null
        : _impl.gestures.panEvents.listen(listener);
  }

  OnMapZoomListener? _onMapZoomListener;
  StreamSubscription<MapContentGestureContext>? _zoomSubscription;

  @Deprecated('Subscribe to mapboxMap.gestures.zoom.gestureEvents instead.')
  OnMapZoomListener? get onMapZoomListener => _onMapZoomListener;
  @Deprecated('Subscribe to mapboxMap.gestures.zoom.gestureEvents instead.')
  set onMapZoomListener(OnMapZoomListener? listener) {
    _zoomSubscription?.cancel();
    _onMapZoomListener = listener;
    _zoomSubscription = listener == null
        ? null
        : _impl.gestures.zoomEvents.listen(listener);
  }

  // ===== Style loading =====

  /// Loads the style from a given URI.
  Future<void> loadStyleURI(String styleURI) => _impl.loadStyleURI(styleURI);

  /// Loads the style from a JSON string.
  Future<void> loadStyleJson(String styleJson) =>
      _impl.loadStyleJson(styleJson);

  // ===== Camera getters / setters =====

  /// Returns the current camera state.
  Future<CameraState> getCameraState() => _impl.getCameraState();

  /// Sets the camera to the given [CameraOptions] without animation.
  Future<void> setCamera(CameraOptions cameraOptions) =>
      _impl.setCamera(cameraOptions);

  /// Returns the position and orientation of the camera.
  ///
  /// On the globe projection, the result is the equivalent camera on the
  /// flat mercator map.
  Future<FreeCameraOptions> getFreeCameraOptions() =>
      _impl.getFreeCameraOptions();

  /// Sets the position and orientation of the camera without animation.
  ///
  /// The camera keeps its current value for each field of [options] that is
  /// null. The map uses only the pitch and the bearing of the orientation,
  /// and ignores a roll. The map can clamp the result:
  ///
  /// * The pitch has an upper limit.
  /// * An orientation that turns the camera upside down is ignored.
  /// * The distance from the camera to the center of the map is kept in the
  ///   range of the minimum and the maximum zoom. A low camera that looks
  ///   at a near target can need a higher maximum zoom. Set it with
  ///   [setBounds]. The default maximum zoom is 25.5 on Android and iOS,
  ///   and 22 on web.
  ///
  /// Use it with [FreeCameraOptionsGeography.lookingAt] to follow a moving
  /// object. On terrain, pass the ground height as the target altitude:
  ///
  /// ```dart
  /// final camera = (await mapboxMap.getFreeCameraOptions())
  ///     .withLocation(cameraLocation, altitude: 400)
  ///     .lookingAt(
  ///       target,
  ///       altitude: await mapboxMap.getElevation(target) ?? 0,
  ///     );
  /// await mapboxMap.setFreeCameraOptions(camera);
  /// ```
  ///
  /// A viewport state that follows a target, such as
  /// [FollowPuckViewportState], also moves the camera and overrides these
  /// options. Use [IdleViewportState] or a static state such as
  /// [CameraViewportState] while you set the free camera.
  Future<void> setFreeCameraOptions(FreeCameraOptions options) =>
      _impl.setFreeCameraOptions(options);

  // ===== Camera convenience =====

  /// Returns camera options that fit the given [coordinates] with optional padding, max zoom and offset.
  Future<CameraOptions> cameraForCoordinatesPadding(
    List<Point> coordinates,
    CameraOptions camera,
    MbxEdgeInsets? coordinatesPadding,
    double? maxZoom,
    ScreenCoordinate? offset,
  ) => _impl.cameraForCoordinatesPadding(
    coordinates,
    camera,
    coordinatesPadding,
    maxZoom,
    offset,
  );

  /// Returns camera options that fit the given coordinate [bounds].
  Future<CameraOptions> cameraForCoordinateBounds(
    CoordinateBounds bounds,
    MbxEdgeInsets padding,
    double? bearing,
    double? pitch,
    double? maxZoom,
    ScreenCoordinate? offset,
  ) => _impl.cameraForCoordinateBounds(
    bounds,
    padding,
    bearing,
    pitch,
    maxZoom,
    offset,
  );

  /// Returns camera options centered on the given [coordinates].
  Future<CameraOptions> cameraForCoordinates(
    List<Point> coordinates,
    MbxEdgeInsets padding,
    double? bearing,
    double? pitch,
  ) => _impl.cameraForCoordinates(coordinates, padding, bearing, pitch);

  /// Returns the camera options adjusted so the given [coordinates] fit
  /// inside the given [box], using the given starting [camera] state.
  Future<CameraOptions> cameraForCoordinatesCameraOptions(
    List<Point> coordinates,
    CameraOptions camera,
    ScreenBox box,
  ) => _impl.cameraForCoordinatesCameraOptions(coordinates, camera, box);

  /// Returns camera options that fit the given GeoJSON [geometry].
  Future<CameraOptions> cameraForGeometry(
    Map<String?, Object?> geometry,
    MbxEdgeInsets padding,
    double? bearing,
    double? pitch,
  ) => _impl.cameraForGeometry(geometry, padding, bearing, pitch);

  /// Returns the coordinate bounds that are visible for a given [camera].
  ///
  /// On Android and iOS, the bounds cover the full map view, including the
  /// area under the camera padding. Terrain elevation has no effect. Fields that [camera] does not set come from the current
  /// camera. [CameraOptions.anchor] has no effect.
  ///
  /// {@template coordinate_bounds_for_camera_web}
  /// On web, the bounds cover only the area inside the camera padding, and
  /// they include the terrain elevation. The bounds can be slightly different
  /// from the bounds on Android and iOS.
  /// {@endtemplate}
  Future<CoordinateBounds> coordinateBoundsForCamera(CameraOptions camera) =>
      _impl.coordinateBoundsForCamera(camera);

  /// Returns the coordinate bounds that are visible for a given [camera],
  /// without longitude wrapping.
  ///
  /// Longitudes can be less than -180 or more than 180, so bounds that cross
  /// the antimeridian stay continuous. Otherwise this is the same as
  /// [coordinateBoundsForCamera].
  ///
  /// {@macro coordinate_bounds_for_camera_web}
  Future<CoordinateBounds> coordinateBoundsForCameraUnwrapped(
    CameraOptions camera,
  ) => _impl.coordinateBoundsForCameraUnwrapped(camera);

  /// Returns the coordinate bounds and the zoom level for a given [camera].
  ///
  /// The zoom level is the zoom of [camera] after the map applies its camera
  /// constraints, for example the zoom limits. Otherwise this is the same as
  /// [coordinateBoundsForCamera].
  ///
  /// {@macro coordinate_bounds_for_camera_web}
  Future<CoordinateBoundsZoom> coordinateBoundsZoomForCamera(
    CameraOptions camera,
  ) => _impl.coordinateBoundsZoomForCamera(camera);

  /// Returns the coordinate bounds and the zoom level for a given [camera],
  /// without longitude wrapping.
  ///
  /// See [coordinateBoundsZoomForCamera] and
  /// [coordinateBoundsForCameraUnwrapped].
  ///
  /// {@macro coordinate_bounds_for_camera_web}
  Future<CoordinateBoundsZoom> coordinateBoundsZoomForCameraUnwrapped(
    CameraOptions camera,
  ) => _impl.coordinateBoundsZoomForCameraUnwrapped(camera);

  // ===== Camera bounds =====

  /// Constrains the camera to the given bounds options.
  ///
  /// Fields left null on [options] are left unchanged. To remove the
  /// existing bounds constraint, pass [InfiniteCoordinateBounds].
  Future<void> setBounds(CameraBoundsOptions options) =>
      _impl.setBounds(options);

  /// Returns the current camera bounds.
  ///
  /// When no bounds constraint is set, the returned [CameraBounds.bounds]
  /// has `infiniteBounds: true`.
  Future<CameraBounds> getBounds() => _impl.getBounds();

  // ===== Animation =====

  /// Animates the camera to [cameraOptions] using an ease animation.
  Future<void> easeTo(
    CameraOptions cameraOptions,
    MapAnimationOptions? mapAnimationOptions,
  ) => _impl.easeTo(cameraOptions, mapAnimationOptions);

  /// Animates the camera to [cameraOptions] using a fly animation.
  Future<void> flyTo(
    CameraOptions cameraOptions,
    MapAnimationOptions? mapAnimationOptions,
  ) => _impl.flyTo(cameraOptions, mapAnimationOptions);

  /// Pitches the camera by [pitch] degrees with optional animation.
  ///
  /// Supported platforms: Android, Web.
  /// iOS support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.web},
    planned: {MapboxPlatform.ios},
    reason: 'iOS does not support this camera animation yet.',
  )
  Future<void> pitchBy(
    double pitch,
    MapAnimationOptions? mapAnimationOptions,
  ) => _impl.pitchBy(pitch, mapAnimationOptions);

  /// Scales the camera by [amount] around an optional [anchor] point.
  ///
  /// Supported platforms: Android, Web.
  /// iOS support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.web},
    planned: {MapboxPlatform.ios},
    reason: 'iOS does not support this camera animation yet.',
  )
  Future<void> scaleBy(
    double amount,
    ScreenCoordinate? anchor,
    MapAnimationOptions? mapAnimationOptions,
  ) => _impl.scaleBy(amount, anchor, mapAnimationOptions);

  /// Moves the camera by a [screenCoordinate] offset.
  ///
  /// Supported platforms: Android, Web.
  /// iOS support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.web},
    planned: {MapboxPlatform.ios},
    reason: 'iOS does not support this camera animation yet.',
  )
  Future<void> moveBy(
    ScreenCoordinate screenCoordinate,
    MapAnimationOptions? mapAnimationOptions,
  ) => _impl.moveBy(screenCoordinate, mapAnimationOptions);

  /// Rotates the camera between two touch points.
  ///
  /// Supported platforms: Android, Web.
  /// iOS support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.web},
    planned: {MapboxPlatform.ios},
    reason: 'iOS does not support this camera animation yet.',
  )
  Future<void> rotateBy(
    ScreenCoordinate first,
    ScreenCoordinate second,
    MapAnimationOptions? mapAnimationOptions,
  ) => _impl.rotateBy(first, second, mapAnimationOptions);

  /// Cancels any in-progress camera animation.
  Future<void> cancelCameraAnimation() => _impl.cancelCameraAnimation();

  // ===== Coordinate / pixel conversion =====

  /// Converts a geographic [coordinate] to a screen [ScreenCoordinate].
  Future<ScreenCoordinate> pixelForCoordinate(Point coordinate) =>
      _impl.pixelForCoordinate(coordinate);

  /// Converts a [pixel] screen position to a geographic coordinate.
  Future<Point> coordinateForPixel(ScreenCoordinate pixel) =>
      _impl.coordinateForPixel(pixel);

  /// Converts a list of geographic [coordinates] to screen positions.
  Future<List<ScreenCoordinate>> pixelsForCoordinates(
    List<Point> coordinates,
  ) => _impl.pixelsForCoordinates(coordinates);

  /// Converts a list of screen [pixels] to geographic coordinates.
  Future<List<Point>> coordinatesForPixels(List<ScreenCoordinate> pixels) =>
      _impl.coordinatesForPixels(pixels);

  // ===== Map state =====

  /// Returns the current map size in logical pixels.
  Future<Size> getSize() => _impl.getSize();

  /// Triggers a repaint of the map.
  Future<void> triggerRepaint() => _impl.triggerRepaint();

  /// Returns the elevation in meters at the given [coordinate].
  Future<double?> getElevation(Point coordinate) =>
      _impl.getElevation(coordinate);

  /// Reduces memory usage by clearing caches.
  ///
  /// Supported platforms: Android, iOS.
  /// Web support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.ios},
    planned: {MapboxPlatform.web},
    reason: 'Web does not support this method yet.',
  )
  Future<void> reduceMemoryUse() => _impl.reduceMemoryUse();

  /// Sets the tile cache budget.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web sets the tile cache size only when the map is created.')
  Future<void> setTileCacheBudget(
    TileCacheBudgetInMegabytes? tileCacheBudgetInMegabytes,
    TileCacheBudgetInTiles? tileCacheBudgetInTiles,
  ) => _impl.setTileCacheBudget(
    tileCacheBudgetInMegabytes,
    tileCacheBudgetInTiles,
  );

  /// Clears temporary map data for this instance, freeing resources.
  Future<void> clearData() => _impl.clearData();

  /// Returns the configured `MapOptions` for this map.
  ///
  /// On web, the options come from the live GL JS map state. `size` is the
  /// size of the map container, and `pixelRatio` is the browser device pixel
  /// ratio. `constrainMode` is always `ConstrainMode.HEIGHT_ONLY`,
  /// `orientation` is always `NorthOrientation.UPWARDS`, `viewportMode` is
  /// always `ViewportMode.DEFAULT`, and `crossSourceCollisions` is always
  /// `true`. `glyphsRasterizationOptions` is always null, and the GL JS default
  /// local font options apply. `contextMode` is always null.
  Future<MapOptions> getMapOptions() => _impl.getMapOptions();

  /// Captures a snapshot of the current map view as PNG-encoded bytes.
  Future<Uint8List> snapshot() => _impl.snapshot();

  // ===== Gesture / animation flags =====

  /// Tells the rendering engine that a gesture is in progress so labels can
  /// switch to gesture-friendly texture filters.
  ///
  /// Supported platforms: Android, iOS.
  /// Web support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.ios},
    planned: {MapboxPlatform.web},
    reason: 'Web does not support this method yet.',
  )
  Future<void> setGestureInProgress(bool inProgress) =>
      _impl.setGestureInProgress(inProgress);

  /// Returns whether a gesture is currently in progress.
  ///
  /// Supported platforms: Android, iOS.
  /// Web support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.ios},
    planned: {MapboxPlatform.web},
    reason: 'Web does not support this method yet.',
  )
  Future<bool> isGestureInProgress() => _impl.isGestureInProgress();

  /// Tells the rendering engine that a user-driven animation is in progress
  /// so symbol placement is more stable.
  ///
  /// Supported platforms: Android, iOS.
  /// Web support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.ios},
    planned: {MapboxPlatform.web},
    reason: 'Web does not support this method yet.',
  )
  Future<void> setUserAnimationInProgress(bool inProgress) =>
      _impl.setUserAnimationInProgress(inProgress);

  /// Returns whether a user-driven animation is currently in progress.
  ///
  /// Supported platforms: Android, iOS.
  /// Web support is planned.
  @SupportedOn(
    {MapboxPlatform.android, MapboxPlatform.ios},
    planned: {MapboxPlatform.web},
    reason: 'Web does not support this method yet.',
  )
  Future<bool> isUserAnimationInProgress() => _impl.isUserAnimationInProgress();

  /// Sets the prefetch zoom delta. When non-zero, the engine first requests
  /// tiles `delta` levels below the target zoom so the map fills in faster
  /// at lower resolution.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS has no map-level tile prefetch setting.')
  Future<void> setPrefetchZoomDelta(int delta) =>
      _impl.setPrefetchZoomDelta(delta);

  /// Returns the current prefetch zoom delta.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'GL JS has no map-level tile prefetch setting.')
  Future<int> getPrefetchZoomDelta() => _impl.getPrefetchZoomDelta();

  /// Dispatches a synthetic gesture event for testing purposes.
  ///
  /// For internal use only.
  @visibleForTesting
  Future<void> dispatch(String gesture, ScreenCoordinate screenCoordinate) =>
      _impl.dispatch(gesture, screenCoordinate);

  // ===== Legacy gesture listener aliases (v2 surface) =====

  @Deprecated('Subscribe to mapboxMap.gestures.pan.gestureEvents instead.')
  void setOnMapMoveListener(OnMapScrollListener? listener) {
    onMapScrollListener = listener;
  }

  @Deprecated('Subscribe to mapboxMap.gestures.zoom.gestureEvents instead.')
  void setOnMapZoomListener(OnMapZoomListener? listener) {
    onMapZoomListener = listener;
  }

  // ===== Snapshotter / glyphs =====

  /// Sets whether legacy mode is used for [snapshot].
  ///
  /// Supported platforms: Android.
  @experimental
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'iOS and web have no legacy snapshot mode.')
  Future<void> setSnapshotLegacyMode(bool enabled) =>
      _impl.setSnapshotLegacyMode(enabled);

  /// Returns the glyph URL template that text labels use.
  ///
  /// {@template mapbox_map_style_glyph_url_resolution}
  /// If the root style does not set a glyph URL, or the URL is an empty
  /// string, the map uses the URL that the first style import resolves to.
  /// If no style sets a URL, the map uses the default Mapbox glyph URL
  /// `mapbox://fonts/mapbox/{fontstack}/{range}.pbf`. The returned URL is
  /// never empty.
  /// {@endtemplate}
  @experimental
  Future<String> styleGlyphURL() => _impl.styleGlyphURL();

  /// Sets the glyph URL template that text labels use, without a change to
  /// the base style.
  ///
  /// The template must contain the `{fontstack}` and `{range}` tokens. You
  /// can use `mapbox://` URLs. The map does not validate the URL. If the
  /// map cannot load glyphs from the URL, labels do not show.
  ///
  /// Set the URL after the style loads. When the map loads a new style with
  /// [loadStyleURI] or [loadStyleJson], the map uses the glyph URL of the new
  /// style again. To keep a custom URL, set it again in the style loaded
  /// callback.
  ///
  /// An empty string removes the custom URL. [styleGlyphURL] then returns the
  /// URL that the map uses instead, never an empty string:
  ///
  /// {@macro mapbox_map_style_glyph_url_resolution}
  @experimental
  Future<void> setStyleGlyphURL(String glyphURL) =>
      _impl.setStyleGlyphURL(glyphURL);

  // ===== Map orientation =====

  /// Sets the map's north orientation.
  ///
  /// On web, this call has no effect. The north orientation is always
  /// `NorthOrientation.UPWARDS`.
  Future<void> setNorthOrientation(NorthOrientation orientation) =>
      _impl.setNorthOrientation(orientation);

  /// Sets the map's constrain mode.
  ///
  /// On web, this call has no effect. The constrain mode is always
  /// `ConstrainMode.HEIGHT_ONLY`.
  Future<void> setConstrainMode(ConstrainMode mode) =>
      _impl.setConstrainMode(mode);

  /// Sets the map's viewport mode.
  ///
  /// On web, this call has no effect. The viewport mode is always
  /// `ViewportMode.DEFAULT`.
  Future<void> setViewportMode(ViewportMode mode) =>
      _impl.setViewportMode(mode);

  // ===== Interactions =====

  /// Adds an interaction to the map.
  ///
  /// An [interactionID] can be provided to later remove the interaction
  /// with [removeInteraction].
  void addInteraction<T extends TypedFeaturesetFeature<FeaturesetDescriptor>>(
    TypedInteraction<T> interaction, {
    String? interactionID,
  }) => _impl.addInteraction(interaction, interactionID: interactionID);

  /// Removes an interaction from the map by its [interactionID].
  void removeInteraction(String interactionID) =>
      _impl.removeInteraction(interactionID);

  // ===== Feature queries =====

  /// Queries the map for rendered features inside [geometry] matching the
  /// given query [options].
  ///
  /// {@template web_numeric_feature_id}
  /// On web, GeoJSON feature ids must be a numeric string — GL JS's
  /// internal vector-tile pipeline only supports integer feature ids.
  /// {@endtemplate}
  Future<List<QueriedRenderedFeature?>> queryRenderedFeatures(
    RenderedQueryGeometry geometry,
    RenderedQueryOptions options,
  ) => _impl.queryRenderedFeatures(geometry, options);

  /// Queries the source identified by [sourceId] for features matching the
  /// given query [options].
  ///
  /// {@macro web_numeric_feature_id}
  Future<List<QueriedSourceFeature?>> querySourceFeatures(
    String sourceId,
    SourceQueryOptions options,
  ) => _impl.querySourceFeatures(sourceId, options);

  /// Returns the leaves (original points) of a cluster from a GeoJSON source.
  ///
  /// [cluster] is a cluster feature with a `cluster_id` property. [limit] is
  /// the maximum number of leaves to return and defaults to 10. [offset] is
  /// the number of leaves to skip, for pagination, and defaults to 0. The
  /// leaves are in [FeatureExtensionValue.featureCollection].
  ///
  /// {@template cluster_query_result}
  /// Completes with an error if the source does not exist. If the source is
  /// not a clustered GeoJSON source, or [cluster] is not a cluster of it, the
  /// result has no value.
  /// {@endtemplate}
  Future<FeatureExtensionValue> getGeoJsonClusterLeaves(
    String sourceIdentifier,
    Map<String?, Object?> cluster,
    int? limit,
    int? offset,
  ) => _impl.getGeoJsonClusterLeaves(sourceIdentifier, cluster, limit, offset);

  /// Returns the children of a cluster from a GeoJSON source: the clusters
  /// and points that it splits into on the next zoom level.
  ///
  /// [cluster] is a cluster feature with a `cluster_id` property. The
  /// children are in [FeatureExtensionValue.featureCollection].
  ///
  /// {@macro cluster_query_result}
  Future<FeatureExtensionValue> getGeoJsonClusterChildren(
    String sourceIdentifier,
    Map<String?, Object?> cluster,
  ) => _impl.getGeoJsonClusterChildren(sourceIdentifier, cluster);

  /// Returns the zoom at which a cluster expands into multiple children.
  ///
  /// [cluster] is a cluster feature with a `cluster_id` property. The zoom is
  /// in [FeatureExtensionValue.value], as a string such as `"1"`.
  ///
  /// {@macro cluster_query_result}
  Future<FeatureExtensionValue> getGeoJsonClusterExpansionZoom(
    String sourceIdentifier,
    Map<String?, Object?> cluster,
  ) => _impl.getGeoJsonClusterExpansionZoom(sourceIdentifier, cluster);

  /// Queries the map for rendered features matching a [featureset].
  Future<List<FeaturesetFeature>> queryRenderedFeaturesForFeatureset({
    required FeaturesetDescriptor featureset,
    RenderedQueryGeometry? geometry,
    String? filter,
  }) => _impl.queryRenderedFeaturesForFeatureset(
    featureset: featureset,
    geometry: geometry,
    filter: filter,
  );

  // ===== Source-feature state (pre-Featureset shapes) =====

  /// Updates entries in the state map of a feature within a style source.
  ///
  /// Requirements for [featureId]:
  /// {@macro web_numeric_feature_id}
  Future<void> setFeatureState(
    String sourceId,
    String? sourceLayerId,
    String featureId,
    String state,
  ) => _impl.setFeatureState(sourceId, sourceLayerId, featureId, state);

  /// Returns the state map of a feature within a style source as a JSON
  /// string.
  ///
  /// Requirements for [featureId]:
  /// {@macro web_numeric_feature_id}
  Future<String> getFeatureState(
    String sourceId,
    String? sourceLayerId,
    String featureId,
  ) => _impl.getFeatureState(sourceId, sourceLayerId, featureId);

  /// Removes a single state property (or all properties) from a feature
  /// within a style source. Pass `null` for [stateKey] to remove all.
  ///
  /// Requirements for [featureId]:
  /// {@macro web_numeric_feature_id}
  Future<void> removeFeatureState(
    String sourceId,
    String? sourceLayerId,
    String featureId,
    String? stateKey,
  ) => _impl.removeFeatureState(sourceId, sourceLayerId, featureId, stateKey);

  // ===== Featureset state =====

  /// Updates entries in the state map of a feature within a [featureset].
  ///
  /// Requirements for [featureId]:
  /// {@macro web_numeric_feature_id}
  Future<void> setFeatureStateForFeaturesetDescriptor(
    FeaturesetDescriptor featureset,
    FeaturesetFeatureId featureId,
    FeatureState state,
  ) => _impl.setFeatureStateForFeaturesetDescriptor(
    featureset,
    featureId,
    state,
  );

  /// Updates the state map of an individual [feature].
  ///
  /// Requirements for the feature's id:
  /// {@macro web_numeric_feature_id}
  Future<void> setFeatureStateForFeaturesetFeature(
    FeaturesetFeature feature,
    FeatureState state,
  ) => _impl.setFeatureStateForFeaturesetFeature(feature, state);

  /// Gets the state map of a feature within a [featureset].
  ///
  /// Requirements for [featureId]:
  /// {@macro web_numeric_feature_id}
  Future<Map<String, Object?>> getFeatureStateForFeaturesetDescriptor(
    FeaturesetDescriptor featureset,
    FeaturesetFeatureId featureId,
  ) => _impl.getFeatureStateForFeaturesetDescriptor(featureset, featureId);

  /// Gets the state map of a [feature].
  ///
  /// Requirements for the feature's id:
  /// {@macro web_numeric_feature_id}
  Future<Map<String, Object?>> getFeatureStateForFeaturesetFeature(
    FeaturesetFeature feature,
  ) => _impl.getFeatureStateForFeaturesetFeature(feature);

  /// Removes entries from a feature state object within a [featureset].
  ///
  /// Requirements for [featureId]:
  /// {@macro web_numeric_feature_id}
  Future<void> removeFeatureStateForFeaturesetDescriptor({
    required FeaturesetDescriptor featureset,
    required FeaturesetFeatureId featureId,
    String? stateKey,
  }) => _impl.removeFeatureStateForFeaturesetDescriptor(
    featureset: featureset,
    featureId: featureId,
    stateKey: stateKey,
  );

  /// Removes entries from a [feature] state object.
  ///
  /// Requirements for the feature's id:
  /// {@macro web_numeric_feature_id}
  Future<void> removeFeatureStateForFeaturesetFeature({
    required FeaturesetFeature feature,
    String? stateKey,
  }) => _impl.removeFeatureStateForFeaturesetFeature(
    feature: feature,
    stateKey: stateKey,
  );

  /// Resets all feature states within a [featureset].
  Future<void> resetFeatureStatesForFeatureset(
    FeaturesetDescriptor featureset,
  ) => _impl.resetFeatureStatesForFeatureset(featureset);

  // ===== Performance statistics =====

  /// Starts collecting CPU/GPU render performance statistics with the
  /// given [options], delivering each sampled snapshot to [listener].
  /// Calling this while collection is already active stops that collection
  /// and starts a new one with [options] and [listener].
  ///
  /// The map delivers a snapshot at the end of the first rendered frame
  /// after [PerformanceStatisticsOptions.samplingDurationMillis] has
  /// elapsed. A map that does not render delivers no snapshots.
  ///
  /// Platform differences:
  /// - iOS and web: [CumulativeRenderingStatistics.textureBytes] and
  ///   [CumulativeRenderingStatistics.vertexBytes] are null.
  /// - Web: render times are measured on the browser main thread. Web
  ///   reports fewer render groups than Android and iOS: `upload`,
  ///   `shadowmap`, `opaque` and `translucent`.
  ///
  /// Throws an [ArgumentError] if
  /// [PerformanceStatisticsOptions.samplingDurationMillis] is negative.
  @experimental
  void startPerformanceStatisticsCollection(
    PerformanceStatisticsOptions options,
    PerformanceStatisticsListener listener,
  ) {
    if (options.samplingDurationMillis < 0) {
      throw ArgumentError.value(
        options.samplingDurationMillis,
        'options.samplingDurationMillis',
        'Must not be negative',
      );
    }
    _impl.startPerformanceStatisticsCollection(options, listener);
  }

  /// Stops collection started by [startPerformanceStatisticsCollection].
  /// No-op when no collection is active.
  @experimental
  void stopPerformanceStatisticsCollection() =>
      _impl.stopPerformanceStatisticsCollection();

  // ===== Debug options =====

  /// Returns the currently-enabled widget debug options for this map.
  Future<List<MapWidgetDebugOptions>> getDebugOptions() =>
      _impl.getDebugOptions();

  /// Replaces the set of enabled widget debug options with [options].
  Future<void> setDebugOptions(List<MapWidgetDebugOptions> options) =>
      _impl.setDebugOptions(options);

  // ===== Lifecycle =====

  /// Releases resources held by this map instance.
  void dispose() {
    _scrollSubscription?.cancel();
    _zoomSubscription?.cancel();
    _impl.dispose();
  }
}

/// [CoordinateBounds] spanning the entire world with `infiniteBounds: true`.
/// Pass to APIs like [MapboxMap.setBounds] to clear the bounds constraint.
class InfiniteCoordinateBounds extends CoordinateBounds {
  InfiniteCoordinateBounds()
    : super(
        southwest: Point(coordinates: Position(-180, -90)),
        northeast: Point(coordinates: Position(180, 90)),
        infiniteBounds: true,
      );
}
