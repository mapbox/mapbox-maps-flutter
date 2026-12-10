// AndroidPlatformViewHostingMode is @experimental but the facade widget
// has surfaced it as a public param since v2; suppress the consumer-side
// experimental_member_use here.
// ignore_for_file: experimental_member_use, deprecated_member_use_from_same_package

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:meta/meta.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

import 'mapbox_map.dart';
import 'mapbox_styles.dart';
import 'viewport_controller.dart';

typedef MapCreatedCallback = MapboxMapCreatedCallback<MapboxMap>;

/// A widget that displays a Mapbox map using the Mapbox Maps Flutter SDK.
///
/// You use this class to display map information and to manipulate the map contents from your application.
/// You can center the map on a given coordinate, specify the size of the area you want to display,
/// and style the features of the map to fit your application's use case.
///
/// Use of MapWidget requires a Mapbox API access token.
/// Obtain an access token on the [Mapbox account page](https://www.mapbox.com/studio/account/tokens/).
///
/// <strong>Warning:</strong> Please note that you are responsible for getting permission to use the map data,
/// and for ensuring your use adheres to the relevant terms of use.
class MapWidget extends StatelessWidget {
  /// The styleUri will applied for the MapWidget in the onStart lifecycle event if no style is set. Default is [MapboxStyles.STANDARD].
  final String styleUri;

  /// The camera position and behavior of the map.
  ///
  /// Use [viewport] to specify how the camera is positioned when the map is displayed.
  /// By providing a [ViewportState] subclass, you can control the camera's focus,
  /// such as centering on a specific location or following the user's position.
  ///
  /// If [viewport] is not provided, the map uses its default camera settings.
  ///
  /// When a [viewportController] is provided, the controller's state takes precedence
  /// over [viewport] once [ViewportController.moveTo] has been called.
  final ViewportState? viewport;

  /// A controller for imperatively changing the map's viewport with animations.
  ///
  /// Use [viewportController] when you need to animate the camera to a new position
  /// in response to user actions. See [ViewportController] for usage details.
  ///
  /// If not provided, the map can only be positioned via [viewport].
  final ViewportController? viewportController;

  /// Called when the viewport status changes, with the old status, the new
  /// status, and the reason.
  ///
  /// For example, a drag in [FollowPuckViewportState] gives the new status
  /// [IdleViewportStatus] with the reason
  /// [ViewportStatusChangeReason.userInteraction]. The map sends no event for
  /// the initial status [IdleViewportStatus].
  ///
  /// On iOS, a tap on the map also stops the viewport and gives the reason
  /// [ViewportStatusChangeReason.userInteraction]. On Android and web, only a
  /// gesture that moves the camera stops the viewport.
  ///
  /// [viewportController] gets each change before this callback.
  final ViewportStatusChangedCallback? onViewportStatusChanged;

  /// Options that change how the viewport reacts to gestures.
  ///
  /// Set [ViewportOptions.transitionsToIdleUponUserInteraction] to `false` to
  /// keep the active viewport state in control during gestures. For example,
  /// [FollowPuckViewportState] then moves the camera back to the puck after a
  /// drag, and [onViewportStatusChanged] gets no
  /// [ViewportStatusChangeReason.userInteraction] event.
  final ViewportOptions viewportOptions;

  /// Called when the map is created and ready for interaction.
  final MapCreatedCallback? onMapCreated;

  /// Invoked when the requested style has been fully loaded, including the style, specified sprite and sources' metadata.
  final OnStyleLoadedListener? onStyleLoadedListener;

  /// Invoked whenever camera position changes.
  final OnCameraChangeListener? onCameraChangeListener;

  /// Invoked when the Map has entered the idle state. The Map is in the idle state when there are no ongoing transitions
  /// and the Map has rendered all available tiles.
  final OnMapIdleListener? onMapIdleListener;

  /// Invoked when the Map's style has been fully loaded, and the Map has rendered all visible tiles.
  final OnMapLoadedListener? onMapLoadedListener;

  /// Invoked whenever the map load errors out.
  final OnMapLoadErrorListener? onMapLoadErrorListener;

  /// Invoked whenever the Map started rendering a frame.
  final OnRenderFrameStartedListener? onRenderFrameStartedListener;

  /// Invoked whenever the Map finished rendering a frame.
  /// The render-mode value tells whether the Map has all data ("full") required to render the visible viewport.
  /// The needs-repaint value provides information about ongoing transitions that trigger Map repaint.
  /// The placement-changed value tells if the symbol placement has been changed in the visible viewport.
  final OnRenderFrameFinishedListener? onRenderFrameFinishedListener;

  /// Invoked whenever the Source has been added with StyleManager#addStyleSource runtime API.
  final OnSourceAddedListener? onSourceAddedListener;

  /// Invoked when the requested source data has been loaded.
  final OnSourceDataLoadedListener? onSourceDataLoadedListener;

  /// Invoked whenever the Source has been removed with StyleManager#removeStyleSource runtime API.
  final OnSourceRemovedListener? onSourceRemovedListener;

  /// Invoked when the requested style data has been loaded.
  final OnStyleDataLoadedListener? onStyleDataLoadedListener;

  /// Invoked when a layer needs an image that the style does not have.
  ///
  /// The map sends the event while it renders the visible tiles. To show the
  /// image, add it with `MapboxMap.addImage` and the id from the event. Use
  /// this to add images only when the map needs them.
  final OnStyleImageMissingListener? onStyleImageMissingListener;

  /// Invoked whenever an image added to the Style is no longer needed and can be removed using StyleManager#removeStyleImage method.
  final OnStyleImageUnusedListener? onStyleImageUnusedListener;

  /// Invoked when map makes a request to load required resources.
  final OnResourceRequestListener? onResourceRequestListener;

  @Deprecated(
    'Subscribe to mapboxMap.gestures.pan.gestureEvents inside [onMapCreated] instead.',
  )
  final OnMapScrollListener? onScrollListener;

  @Deprecated(
    'Subscribe to mapboxMap.gestures.zoom.gestureEvents inside [onMapCreated] instead.',
  )
  final OnMapZoomListener? onZoomListener;

  /// Initial map options applied at native-map construction time. Mobile
  /// only; ignored on web.
  final MapOptions? mapOptions;

  /// Whether to use a `TextureView` as the Android render surface.
  ///
  /// When unset, a `SurfaceView` is used on Android 14+ and a `TextureView` on
  /// older versions, where a `SurfaceView` can draw over Flutter UI after the
  /// app resumes. A `SurfaceView` renders directly, without the per-frame
  /// `SurfaceTexture` copy a `TextureView` requires. Set it to `true`
  /// for a transparent background ([isOpaque] `false`) and for the hosting
  /// modes that cannot display a `SurfaceView`
  /// ([AndroidPlatformViewHostingMode.VD] and
  /// [AndroidPlatformViewHostingMode.TLHC_VD]), which both need a `TextureView`.
  ///
  /// Supported platforms: Android.
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'Only Android has a TextureView.')
  final bool? textureView;

  /// How the underlying Android `MapView` is hosted by Flutter.
  ///
  /// With [AndroidPlatformViewHostingMode.HC] (the default), the map starts,
  /// and loads its style, only when it is first shown on screen. A map that
  /// is built but not shown, such as one in an inactive tab, does not load
  /// its style until it is shown. Use [AndroidPlatformViewHostingMode.VD]
  /// with [textureView] `true` to load it right away.
  ///
  /// Supported platforms: Android.
  @experimental
  @SupportedOn({
    MapboxPlatform.android,
  }, reason: 'Only Android uses this hosting mode.')
  final AndroidPlatformViewHostingMode androidHostingMode;

  /// Gesture recognizers that should compete with the map for pointer
  /// events. Used to integrate the map inside scrollables.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web does not use platform view gestures.')
  final Set<Factory<OneSequenceGestureRecognizer>>? gestureRecognizers;

  /// Whether the map is rendered as opaque.
  ///
  /// On Android, a transparent background also needs [textureView] to be
  /// `true`.
  ///
  /// Defaults to `true`. Set to `false` (together with a transparent style)
  /// to render a transparent map background.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web always renders with transparency.')
  final bool? isOpaque;

  const MapWidget({
    super.key,
    this.styleUri = MapboxStyles.STANDARD,
    this.viewport,
    this.viewportController,
    this.onViewportStatusChanged,
    this.viewportOptions = const ViewportOptions(),
    this.onMapCreated,
    this.onStyleLoadedListener,
    this.onCameraChangeListener,
    this.onMapIdleListener,
    this.onMapLoadedListener,
    this.onMapLoadErrorListener,
    this.onRenderFrameStartedListener,
    this.onRenderFrameFinishedListener,
    this.onSourceAddedListener,
    this.onSourceDataLoadedListener,
    this.onSourceRemovedListener,
    this.onStyleDataLoadedListener,
    this.onStyleImageMissingListener,
    this.onStyleImageUnusedListener,
    this.onResourceRequestListener,
    @Deprecated(
      'Subscribe to mapboxMap.gestures.pan.gestureEvents inside [onMapCreated] instead.',
    )
    this.onScrollListener,
    @Deprecated(
      'Subscribe to mapboxMap.gestures.zoom.gestureEvents inside [onMapCreated] instead.',
    )
    this.onZoomListener,
    this.mapOptions,
    this.textureView,
    this.androidHostingMode = AndroidPlatformViewHostingMode.HC,
    this.gestureRecognizers,
    this.isOpaque = true,
  });

  @override
  Widget build(BuildContext context) {
    final controller = viewportController;
    if (controller != null) {
      return ListenableBuilder(
        listenable: controller,
        builder: (context, _) => _buildMap(
          controller.state ?? viewport,
          controller.consumeTransition(),
          controller.consumeCompletion(),
          controller.requestId,
        ),
      );
    }
    return _buildMap(viewport, null, null, null);
  }

  Widget _buildMap(
    ViewportState? viewport,
    ViewportTransition? transition,
    void Function(bool)? completion,
    int? requestId,
  ) {
    return MapboxMapsFlutterPlatform.instance.buildView(
      styleUri: styleUri,
      mapOptions: mapOptions,
      textureView: textureView,
      androidHostingMode: androidHostingMode,
      gestureRecognizers: gestureRecognizers,
      onMapCreated:
          (onMapCreated != null ||
              onScrollListener != null ||
              onZoomListener != null)
          ? (map) {
              final mapboxMap = MapboxMap(map);
              mapboxMap.onMapScrollListener = onScrollListener;
              mapboxMap.onMapZoomListener = onZoomListener;
              onMapCreated?.call(mapboxMap);
            }
          : null,
      viewport: viewport,
      viewportTransition: transition,
      viewportTransitionCompletion: completion,
      viewportRequestId: requestId,
      // A platform can report a change while the widget tree builds, for
      // example when it applies a new viewport. A microtask delivers each
      // change in order after the build, when the app can call setState.
      onViewportStatusChanged: (from, to, reason) => scheduleMicrotask(() {
        viewportController?.updateStatus(to);
        onViewportStatusChanged?.call(from, to, reason);
      }),
      viewportOptions: viewportOptions,
      isOpaque: isOpaque,
      onMapEvent: (event) {
        switch (event) {
          case StyleLoadedEventData():
            onStyleLoadedListener?.call(event);
          case CameraChangedEventData():
            onCameraChangeListener?.call(event);
          case MapIdleEventData():
            onMapIdleListener?.call(event);
          case MapLoadedEventData():
            onMapLoadedListener?.call(event);
          case MapLoadingErrorEventData():
            onMapLoadErrorListener?.call(event);
          case RenderFrameStartedEventData():
            onRenderFrameStartedListener?.call(event);
          case RenderFrameFinishedEventData():
            onRenderFrameFinishedListener?.call(event);
          case SourceAddedEventData():
            onSourceAddedListener?.call(event);
          case SourceRemovedEventData():
            onSourceRemovedListener?.call(event);
          case SourceDataLoadedEventData():
            onSourceDataLoadedListener?.call(event);
          case StyleDataLoadedEventData():
            onStyleDataLoadedListener?.call(event);
          case StyleImageMissingEventData():
            onStyleImageMissingListener?.call(event);
          case StyleImageUnusedEventData():
            onStyleImageUnusedListener?.call(event);
          case ResourceEventData():
            onResourceRequestListener?.call(event);
        }
      },
    );
  }
}
