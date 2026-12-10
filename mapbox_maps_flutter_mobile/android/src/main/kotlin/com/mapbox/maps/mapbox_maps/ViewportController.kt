package com.mapbox.maps.mapbox_maps

import android.animation.Animator
import android.animation.AnimatorListenerAdapter
import android.content.Context
import android.view.animation.PathInterpolator
import com.google.gson.GsonBuilder
import com.mapbox.android.gestures.MoveGestureDetector
import com.mapbox.android.gestures.RotateGestureDetector
import com.mapbox.android.gestures.ShoveGestureDetector
import com.mapbox.android.gestures.StandardScaleGestureDetector
import com.mapbox.common.Cancelable
import com.mapbox.geojson.Polygon
import com.mapbox.geojson.gson.GeoJsonAdapterFactory
import com.mapbox.maps.CameraOptions
import com.mapbox.maps.MapboxMap
import com.mapbox.maps.ScreenCoordinate
import com.mapbox.maps.logE
import com.mapbox.maps.mapbox_maps.pigeons.PigeonEventSink
import com.mapbox.maps.mapbox_maps.pigeons.ViewportUserInteractionEventsStreamHandler
import com.mapbox.maps.mapbox_maps.pigeons._DefaultViewportTransitionOptions
import com.mapbox.maps.mapbox_maps.pigeons._EasingViewportTransitionOptions
import com.mapbox.maps.mapbox_maps.pigeons._FlyViewportTransitionOptions
import com.mapbox.maps.mapbox_maps.pigeons._FollowPuckViewportStateBearing
import com.mapbox.maps.mapbox_maps.pigeons._FollowPuckViewportStateOptions
import com.mapbox.maps.mapbox_maps.pigeons._OverviewViewportStateOptions
import com.mapbox.maps.mapbox_maps.pigeons._ViewportMessenger
import com.mapbox.maps.mapbox_maps.pigeons._ViewportStateStorage
import com.mapbox.maps.mapbox_maps.pigeons._ViewportStateType
import com.mapbox.maps.mapbox_maps.pigeons._ViewportTransitionStorage
import com.mapbox.maps.mapbox_maps.pigeons._ViewportTransitionType
import com.mapbox.maps.plugin.animation.CameraAnimationsPlugin
import com.mapbox.maps.plugin.animation.MapAnimationOptions
import com.mapbox.maps.plugin.gestures.GesturesPlugin
import com.mapbox.maps.plugin.gestures.OnMoveListener
import com.mapbox.maps.plugin.gestures.OnRotateListener
import com.mapbox.maps.plugin.gestures.OnScaleListener
import com.mapbox.maps.plugin.gestures.OnShoveListener
import com.mapbox.maps.plugin.viewport.CompletionListener
import com.mapbox.maps.plugin.viewport.ViewportPlugin
import com.mapbox.maps.plugin.viewport.ViewportStatus
import com.mapbox.maps.plugin.viewport.ViewportStatusObserver
import com.mapbox.maps.plugin.viewport.data.DefaultViewportTransitionOptions
import com.mapbox.maps.plugin.viewport.data.FollowPuckViewportStateBearing
import com.mapbox.maps.plugin.viewport.data.FollowPuckViewportStateOptions
import com.mapbox.maps.plugin.viewport.data.OverviewViewportStateOptions
import com.mapbox.maps.plugin.viewport.data.ViewportStatusChangeReason
import com.mapbox.maps.plugin.viewport.state.ViewportState
import com.mapbox.maps.plugin.viewport.state.ViewportStateDataObserver
import com.mapbox.maps.plugin.viewport.transition.ViewportTransition
import io.flutter.plugin.common.BinaryMessenger

class ViewportController(
  private val viewportPlugin: ViewportPlugin,
  private val cameraPlugin: CameraAnimationsPlugin,
  private val gesturesPlugin: GesturesPlugin,
  private val context: Context,
  private val mapboxMap: MapboxMap,
  messenger: BinaryMessenger,
  channelSuffix: String,
) : _ViewportMessenger {

  private var userInteractionSink: PigeonEventSink<Boolean>? = null

  // The reply of a failed transition. It waits for the next status change or
  // gesture begin, so Dart gets the user interaction event first.
  private var pendingFailedReply: ((Result<Boolean>) -> Unit)? = null

  // The viewport plugin reports a gesture that stops a state or a transition
  // with USER_INTERACTION. A gesture that stops a transition cancels the
  // transition animators first, so the plugin reports TRANSITION_FAILED
  // instead. The gesture begin listeners below catch that case.
  private val statusObserver = ViewportStatusObserver { _, _, reason ->
    if (reason == ViewportStatusChangeReason.USER_INTERACTION) reportUserInteraction()
    flushFailedReply()
  }

  private val moveListener = object : OnMoveListener {
    override fun onMoveBegin(detector: MoveGestureDetector) = onGestureBegin()
    override fun onMove(detector: MoveGestureDetector) = false
    override fun onMoveEnd(detector: MoveGestureDetector) = Unit
  }

  private val rotateListener = object : OnRotateListener {
    override fun onRotateBegin(detector: RotateGestureDetector) = onGestureBegin()
    override fun onRotate(detector: RotateGestureDetector) = Unit
    override fun onRotateEnd(detector: RotateGestureDetector) = Unit
  }

  private val scaleListener = object : OnScaleListener {
    override fun onScaleBegin(detector: StandardScaleGestureDetector) = onGestureBegin()
    override fun onScale(detector: StandardScaleGestureDetector) = Unit
    override fun onScaleEnd(detector: StandardScaleGestureDetector) = Unit
  }

  private val shoveListener = object : OnShoveListener {
    override fun onShoveBegin(detector: ShoveGestureDetector) = onGestureBegin()
    override fun onShove(detector: ShoveGestureDetector) = Unit
    override fun onShoveEnd(detector: ShoveGestureDetector) = Unit
  }

  private fun onGestureBegin() {
    if (viewportPlugin.status == ViewportStatus.Idle && pendingFailedReply == null) return
    if (viewportPlugin.options.transitionsToIdleUponUserInteraction) reportUserInteraction()
    flushFailedReply()
  }

  private fun reportUserInteraction() {
    userInteractionSink?.success(true)
  }

  private fun flushFailedReply() {
    val reply = pendingFailedReply ?: return
    pendingFailedReply = null
    reply(Result.success(false))
  }

  init {
    ViewportUserInteractionEventsStreamHandler.register(
      messenger,
      object : ViewportUserInteractionEventsStreamHandler() {
        override fun onListen(p0: Any?, sink: PigeonEventSink<Boolean>) {
          userInteractionSink = sink
        }

        override fun onCancel(p0: Any?) {
          userInteractionSink = null
        }
      },
      channelSuffix
    )
    viewportPlugin.addStatusObserver(statusObserver)
    gesturesPlugin.addOnMoveListener(moveListener)
    gesturesPlugin.addOnRotateListener(rotateListener)
    gesturesPlugin.addOnScaleListener(scaleListener)
    gesturesPlugin.addOnShoveListener(shoveListener)
  }

  fun dispose() {
    viewportPlugin.removeStatusObserver(statusObserver)
    gesturesPlugin.removeOnMoveListener(moveListener)
    gesturesPlugin.removeOnRotateListener(rotateListener)
    gesturesPlugin.removeOnScaleListener(scaleListener)
    gesturesPlugin.removeOnShoveListener(shoveListener)
    flushFailedReply()
    userInteractionSink = null
  }

  override fun setTransitionsToIdleUponUserInteraction(value: Boolean) {
    viewportPlugin.options = viewportPlugin.options.toBuilder()
      .transitionsToIdleUponUserInteraction(value)
      .build()
  }

  override fun transition(
    stateStorage: _ViewportStateStorage,
    transitionStorage: _ViewportTransitionStorage?,
    callback: (Result<Boolean>) -> Unit
  ) {
    flushFailedReply()
    try {
      val state = viewportPlugin.viewportStateFromFLTState(stateStorage, context, mapboxMap)
      if (state == null) {
        callback(Result.success(true))
        return
      }
      val transition = viewportPlugin.transitionFromFLTTransition(transitionStorage, cameraPlugin)
      var callbackCopy: ((Result<Boolean>) -> Unit)? = callback
      viewportPlugin.transitionTo(state, transition) { success ->
        val reply = callbackCopy ?: return@transitionTo
        callbackCopy = null
        if (success || viewportPlugin.status != ViewportStatus.Idle) {
          reply(Result.success(success))
        } else {
          // The status observer or a gesture begin listener sends the reply.
          pendingFailedReply = reply
        }
      }
    } catch (error: Exception) {
      logE("Viewport", "Could not create viewport state ouf of options: $stateStorage")
      callback(Result.success(false))
    }
  }
}

fun ViewportPlugin.transitionFromFLTTransition(
  transitionStorage: _ViewportTransitionStorage?,
  cameraPlugin: CameraAnimationsPlugin
): ViewportTransition {
  return when (transitionStorage?.type) {
    _ViewportTransitionType.DEFAULT_TRANSITION ->
      (transitionStorage.options as? _DefaultViewportTransitionOptions)
        ?.let { makeDefaultViewportTransition(it.toOptions()) }

    _ViewportTransitionType.FLY ->
      (transitionStorage.options as? _FlyViewportTransitionOptions)
        ?.let {
          GenericViewportTransition { cameraOptions, completion ->
            val options = MapAnimationOptions.Builder()
            if (it.durationMs != null) {
              options.duration(it.durationMs)
            }
            cameraPlugin.flyTo(
              cameraOptions, options.build(),
              object : AnimatorListenerAdapter() {
                override fun onAnimationEnd(animation: Animator) {
                  completion.onComplete(true)
                }

                override fun onAnimationCancel(animation: Animator) {
                  completion.onComplete(false)
                }
              }
            )
          }
        }

    _ViewportTransitionType.EASING ->
      (transitionStorage.options as? _EasingViewportTransitionOptions)
        ?.let {
          GenericViewportTransition { cameraOptions, completion ->
            val options = MapAnimationOptions.Builder()
              .duration(it.durationMs)
              .interpolator(
                PathInterpolator(
                  it.a.toFloat(),
                  it.b.toFloat(),
                  it.c.toFloat(),
                  it.d.toFloat()
                )
              )
              .build()
            cameraPlugin.easeTo(
              cameraOptions, options,
              object : AnimatorListenerAdapter() {
                override fun onAnimationEnd(animation: Animator) {
                  completion.onComplete(true)
                }

                override fun onAnimationCancel(animation: Animator) {
                  completion.onComplete(false)
                }
              }
            )
          }
        }

    null -> null
  } ?: makeImmediateViewportTransition()
}

typealias AnimationRunner = (CameraOptions, CompletionListener) -> Unit

class GenericViewportTransition(private val runAnimation: AnimationRunner) : ViewportTransition {

  override fun run(to: ViewportState, completionListener: CompletionListener): Cancelable {
    return to.observeDataSource { cameraOptions ->
      runAnimation(cameraOptions) { animationPosition ->
        completionListener.onComplete(animationPosition)
      }
      return@observeDataSource false
    }
  }
}

fun _DefaultViewportTransitionOptions.toOptions(): DefaultViewportTransitionOptions {
  return DefaultViewportTransitionOptions.Builder()
    .maxDurationMs(maxDurationMs)
    .build()
}

fun ViewportPlugin.viewportStateFromFLTState(
  stateStorage: _ViewportStateStorage,
  context: Context,
  mapboxMap: MapboxMap
): ViewportState? {
  return when (stateStorage.type) {
    _ViewportStateType.IDLE -> idle().let { null }
    _ViewportStateType.FOLLOW_PUCK ->
      makeFollowPuckViewportState((stateStorage.options as _FollowPuckViewportStateOptions).toOptions(context))

    _ViewportStateType.OVERVIEW ->
      makeOverviewViewportState(
        (stateStorage.options as _OverviewViewportStateOptions).toOptions(
          context
        )
      )

    _ViewportStateType.STYLE_DEFAULT -> StyleDefaultViewportState(mapboxMap)
    _ViewportStateType.CAMERA -> CameraViewportState(
      (stateStorage.options as com.mapbox.maps.mapbox_maps.pigeons.CameraOptions).toCameraOptions(
        context
      ),
      mapboxMap
    )
  }
}

fun _FollowPuckViewportStateOptions.toOptions(context: Context): FollowPuckViewportStateOptions {
  val bearing: FollowPuckViewportStateBearing? = when (this.bearing) {
    _FollowPuckViewportStateBearing.HEADING -> FollowPuckViewportStateBearing.SyncWithLocationPuck
    _FollowPuckViewportStateBearing.COURSE -> FollowPuckViewportStateBearing.SyncWithLocationPuck
    _FollowPuckViewportStateBearing.CONSTANT -> {
      if (bearingValue == null) {
        logE(
          "Viewport",
          "Invalid FollowPuckViewportStateOptions, bearing mode is CONSTANT but bearingValue is null"
        )
      }

      bearingValue?.let { FollowPuckViewportStateBearing.Constant(it) }
    }

    null -> null
  }

  return FollowPuckViewportStateOptions.Builder()
    .zoom(zoom)
    .bearing(bearing)
    .pitch(pitch)
    .padding(padding?.toEdgeInsets(context))
    .build()
}

fun _OverviewViewportStateOptions.toOptions(context: Context): OverviewViewportStateOptions {
  val geometry = GsonBuilder()
    .registerTypeAdapterFactory(GeoJsonAdapterFactory.create())
    .create()
    .fromJson(geometry, Polygon::class.java)
  return OverviewViewportStateOptions.Builder()
    .geometry(geometry)
    .padding(padding?.toEdgeInsets(context))
    .geometryPadding(geometryPadding.toEdgeInsets(context))
    .bearing(bearing)
    .pitch(pitch)
    .maxZoom(maxZoom)
    .offset(offset?.toScreenCoordinate(context) ?: ScreenCoordinate(0.0, 0.0))
    .animationDurationMs(animationDurationMs)
    .build()
}

class CameraViewportState(private val options: CameraOptions, private val mapboxMap: MapboxMap) :
  ViewportState {

  override fun observeDataSource(viewportStateDataObserver: ViewportStateDataObserver): Cancelable {
    viewportStateDataObserver.onNewData(options)
    return Cancelable { }
  }

  override fun startUpdatingCamera() {
    mapboxMap.setCamera(options)
  }

  override fun stopUpdatingCamera() {}
}

class StyleDefaultViewportState(private val mapboxMap: MapboxMap) : ViewportState {
  private var token: Cancelable? = null

  private fun observeStyleDefaultCamera(handler: (CameraOptions) -> Unit): Cancelable {
    if (mapboxMap.isStyleLoaded()) {
      handler(mapboxMap.styleManager.styleDefaultCamera)
      return Cancelable { }
    }

    return mapboxMap.subscribeStyleLoaded {
      handler(mapboxMap.styleManager.styleDefaultCamera)
    }
  }

  override fun observeDataSource(viewportStateDataObserver: ViewportStateDataObserver): Cancelable {
    return observeStyleDefaultCamera { viewportStateDataObserver.onNewData(it) }
  }

  override fun startUpdatingCamera() {
    token = observeStyleDefaultCamera { mapboxMap.setCamera(it) }
  }

  override fun stopUpdatingCamera() {
    token?.cancel()
  }
}