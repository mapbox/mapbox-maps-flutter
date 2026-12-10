import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

import '../interfaces/geofencing_interface.dart';
import '../interfaces/http_service_interface.dart';
import '../interfaces/log_configuration_interface.dart';
import '../interfaces/mapbox_map_interface.dart';
import '../interfaces/mapbox_maps_options_interface.dart';
import '../interfaces/mapbox_options_interface.dart';
import '../interfaces/offline_interface.dart';
import '../interfaces/snapshotter_interface.dart';
import '../pigeons/platform_interface_data_types.dart'
    show MapOptions, MapSnapshotOptions;
import '../public/android_platform_view_hosting_mode.dart';
import '../public/events.dart'
    show
        MapEvent,
        OnMapLoadErrorListener,
        OnStyleDataLoadedListener,
        OnStyleImageMissingListener,
        OnStyleLoadedListener;
import '../public/viewport/viewport_state.dart';
import '../public/viewport/viewport_status.dart';
import '../public/viewport/viewport_transition.dart';

abstract base class MapboxMapsFlutterPlatform {
  static MapboxMapsFlutterPlatform? _instance;

  /// The default instance of [MapboxMapsFlutterPlatform] to use.
  ///
  /// This is the default instance that will be used by the [MapboxMapsFlutterPlatform] class.
  static MapboxMapsFlutterPlatform get instance {
    if (_instance == null) {
      throw AssertionError(
        'No default instance of MapboxMapsFlutterPlatform has been set. '
        'Ensure that you have called MapboxMapsFlutterPlatform.setInstance() '
        'before using the MapboxMapsFlutterPlatform instance.',
      );
    }
    return _instance!;
  }

  static set instance(MapboxMapsFlutterPlatform instance) {
    _instance = instance;
  }

  /// Constructs a MapboxMapsFlutterPlatform.
  MapboxMapsFlutterPlatform();

  // ===== Global Configs =====

  OfflineSwitchPlatformInterface get offlineSwitch;
  MapboxOptionsPlatformInterface get mapboxOptions;
  MapboxMapsOptionsPlatformInterface get mapboxMapsOptions;
  LogConfigurationPlatformInterface get logConfiguration;
  GeofencingPlatformInterface get geofencing;
  MapboxHttpServicePlatformInterface get httpService;

  // ===== Offline Interfaces =====

  Future<OfflineManagerPlatformInterface> createOfflineManager();
  Future<TileStorePlatformInterface> createTileStore({Uri filePath});

  // ===== Snapshotter =====

  /// Creates a [SnapshotterPlatformInterface] for capturing styled map
  /// snapshots without a live map view.
  Future<SnapshotterPlatformInterface> createSnapshotter({
    required MapSnapshotOptions options,
    OnStyleLoadedListener? onStyleLoadedListener,
    OnMapLoadErrorListener? onMapLoadErrorListener,
    OnStyleDataLoadedListener? onStyleDataLoadedListener,
    OnStyleImageMissingListener? onStyleImageMissingListener,
  });

  // ===== Widget =====

  /// Builds a platform-specific widget for displaying the map.
  ///
  /// [styleUri] is the URI of the map style to load.
  /// [onMapCreated] is called once the underlying map view is ready, providing
  /// a [MapboxMapPlatformInterface] that callers use to interact with the map.
  ///
  /// [onViewportStatusChanged] receives each change of the viewport status.
  /// [viewportOptions] changes how the viewport reacts to gestures.
  /// A new [viewportRequestId] applies [viewport] again when [viewport] did
  /// not change.
  ///
  /// [mapOptions], [textureView], [androidHostingMode] and [gestureRecognizers]
  /// are forwarded to the platform implementation when supported. The web
  /// implementation ignores them.
  Widget buildView({
    required String styleUri,
    PlatformMapCreatedCallback? onMapCreated,
    ViewportState? viewport,
    ViewportTransition? viewportTransition,
    void Function(bool)? viewportTransitionCompletion,
    int? viewportRequestId,
    ViewportStatusChangedCallback? onViewportStatusChanged,
    ViewportOptions viewportOptions = const ViewportOptions(),
    void Function(MapEvent)? onMapEvent,
    MapOptions? mapOptions,
    bool? textureView,
    required AndroidPlatformViewHostingMode androidHostingMode,
    Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers,
    bool? isOpaque = true,
  });
}

/// Callback signature invoked when a map instance is ready.
typedef MapboxMapCreatedCallback<T extends MapboxMapInterface> =
    void Function(T mapboxMap);
typedef PlatformMapCreatedCallback =
    MapboxMapCreatedCallback<MapboxMapPlatformInterface>;
