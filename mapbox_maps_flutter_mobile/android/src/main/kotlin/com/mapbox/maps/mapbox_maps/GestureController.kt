package com.mapbox.maps.mapbox_maps

import android.content.Context
import com.mapbox.android.gestures.MoveGestureDetector
import com.mapbox.android.gestures.RotateGestureDetector
import com.mapbox.android.gestures.ShoveGestureDetector
import com.mapbox.android.gestures.StandardScaleGestureDetector
import com.mapbox.geojson.Point
import com.mapbox.maps.MapView
import com.mapbox.maps.mapbox_maps.pigeons.GestureState
import com.mapbox.maps.mapbox_maps.pigeons.MapContentGestureContext
import com.mapbox.maps.mapbox_maps.pigeons.PanEventsStreamHandler
import com.mapbox.maps.mapbox_maps.pigeons.PanMode
import com.mapbox.maps.mapbox_maps.pigeons.PigeonEventSink
import com.mapbox.maps.mapbox_maps.pigeons.PitchEventsStreamHandler
import com.mapbox.maps.mapbox_maps.pigeons.RotateEventsStreamHandler
import com.mapbox.maps.mapbox_maps.pigeons.ScreenCoordinate
import com.mapbox.maps.mapbox_maps.pigeons.ZoomEventsStreamHandler
import com.mapbox.maps.mapbox_maps.pigeons._GesturesSettingsMessenger
import com.mapbox.maps.plugin.ScrollMode
import com.mapbox.maps.plugin.gestures.OnMoveListener
import com.mapbox.maps.plugin.gestures.OnRotateListener
import com.mapbox.maps.plugin.gestures.OnScaleListener
import com.mapbox.maps.plugin.gestures.OnShoveListener
import com.mapbox.maps.plugin.gestures.gestures
import io.flutter.plugin.common.BinaryMessenger

class GestureController(
  private val mapView: MapView,
  private val context: Context,
  private val messenger: BinaryMessenger,
  private val channelSuffix: String,
) : _GesturesSettingsMessenger {

  override fun getPanEnabled(): Boolean = mapView.gestures.scrollEnabled
  override fun setPanEnabled(value: Boolean) { mapView.gestures.scrollEnabled = value }

  override fun getPanDecelerationEnabled(): Boolean = mapView.gestures.scrollDecelerationEnabled
  override fun setPanDecelerationEnabled(value: Boolean) { mapView.gestures.scrollDecelerationEnabled = value }

  override fun getPanMode(): PanMode = when (mapView.gestures.scrollMode) {
    ScrollMode.HORIZONTAL -> PanMode.HORIZONTAL
    ScrollMode.VERTICAL -> PanMode.VERTICAL
    ScrollMode.HORIZONTAL_AND_VERTICAL -> PanMode.HORIZONTAL_AND_VERTICAL
  }
  override fun setPanMode(value: PanMode) {
    mapView.gestures.scrollMode = when (value) {
      PanMode.HORIZONTAL -> ScrollMode.HORIZONTAL
      PanMode.VERTICAL -> ScrollMode.VERTICAL
      PanMode.HORIZONTAL_AND_VERTICAL -> ScrollMode.HORIZONTAL_AND_VERTICAL
    }
  }

  override fun getPinchToZoomEnabled(): Boolean = mapView.gestures.pinchToZoomEnabled
  override fun setPinchToZoomEnabled(value: Boolean) { mapView.gestures.pinchToZoomEnabled = value }

  override fun getDoubleTapToZoomInEnabled(): Boolean = mapView.gestures.doubleTapToZoomInEnabled
  override fun setDoubleTapToZoomInEnabled(value: Boolean) { mapView.gestures.doubleTapToZoomInEnabled = value }

  override fun getQuickZoomEnabled(): Boolean = mapView.gestures.quickZoomEnabled
  override fun setQuickZoomEnabled(value: Boolean) { mapView.gestures.quickZoomEnabled = value }

  override fun getDoubleTouchToZoomOutEnabled(): Boolean = mapView.gestures.doubleTouchToZoomOutEnabled
  override fun setDoubleTouchToZoomOutEnabled(value: Boolean) { mapView.gestures.doubleTouchToZoomOutEnabled = value }

  override fun getPinchToZoomDecelerationEnabled(): Boolean = mapView.gestures.pinchToZoomDecelerationEnabled
  override fun setPinchToZoomDecelerationEnabled(value: Boolean) { mapView.gestures.pinchToZoomDecelerationEnabled = value }

  override fun getZoomAnimationAmount(): Double = mapView.gestures.zoomAnimationAmount.toDouble()
  override fun setZoomAnimationAmount(value: Double) { mapView.gestures.zoomAnimationAmount = value.toFloat() }

  override fun getRotateEnabled(): Boolean = mapView.gestures.rotateEnabled
  override fun setRotateEnabled(value: Boolean) { mapView.gestures.rotateEnabled = value }

  override fun getRotateDecelerationEnabled(): Boolean = mapView.gestures.rotateDecelerationEnabled
  override fun setRotateDecelerationEnabled(value: Boolean) { mapView.gestures.rotateDecelerationEnabled = value }

  override fun getPitchEnabled(): Boolean = mapView.gestures.pitchEnabled
  override fun setPitchEnabled(value: Boolean) { mapView.gestures.pitchEnabled = value }

  // The native focal point is in device pixels; Flutter uses logical pixels.
  override fun getFocalPoint(): ScreenCoordinate? = mapView.gestures.focalPoint?.let {
    ScreenCoordinate(x = it.x.toLogicalPixels(context), y = it.y.toLogicalPixels(context))
  }
  override fun setFocalPoint(value: ScreenCoordinate?) {
    mapView.gestures.focalPoint = value?.let {
      com.mapbox.maps.ScreenCoordinate(it.x.toDevicePixels(context).toDouble(), it.y.toDevicePixels(context).toDouble())
    }
  }

  override fun getSimultaneousRotateAndPinchZoomEnabled(): Boolean =
    mapView.gestures.simultaneousRotateAndPinchToZoomEnabled
  override fun setSimultaneousRotateAndPinchZoomEnabled(value: Boolean) {
    mapView.gestures.simultaneousRotateAndPinchToZoomEnabled = value
  }

  override fun getPinchPanEnabled(): Boolean = mapView.gestures.pinchScrollEnabled
  override fun setPinchPanEnabled(value: Boolean) { mapView.gestures.pinchScrollEnabled = value }

  override fun getIncreasePinchToZoomThresholdWhenRotating(): Boolean =
    mapView.gestures.increasePinchToZoomThresholdWhenRotating
  override fun setIncreasePinchToZoomThresholdWhenRotating(value: Boolean) {
    mapView.gestures.increasePinchToZoomThresholdWhenRotating = value
  }

  override fun getIncreaseRotateThresholdWhenPinchingToZoom(): Boolean =
    mapView.gestures.increaseRotateThresholdWhenPinchingToZoom
  override fun setIncreaseRotateThresholdWhenPinchingToZoom(value: Boolean) {
    mapView.gestures.increaseRotateThresholdWhenPinchingToZoom = value
  }

  init {
    register()
  }

  private fun register() {
    val panEvents = object : PanEventsStreamHandler() {
      var sink: PigeonEventSink<MapContentGestureContext>? = null
      override fun onListen(p0: Any?, sink: PigeonEventSink<MapContentGestureContext>) { this.sink = sink }
      override fun onCancel(p0: Any?) { sink = null }
    }
    val zoomEvents = object : ZoomEventsStreamHandler() {
      var sink: PigeonEventSink<MapContentGestureContext>? = null
      override fun onListen(p0: Any?, sink: PigeonEventSink<MapContentGestureContext>) { this.sink = sink }
      override fun onCancel(p0: Any?) { sink = null }
    }
    val rotateEvents = object : RotateEventsStreamHandler() {
      var sink: PigeonEventSink<MapContentGestureContext>? = null
      override fun onListen(p0: Any?, sink: PigeonEventSink<MapContentGestureContext>) { this.sink = sink }
      override fun onCancel(p0: Any?) { sink = null }
    }
    val pitchEvents = object : PitchEventsStreamHandler() {
      var sink: PigeonEventSink<MapContentGestureContext>? = null
      override fun onListen(p0: Any?, sink: PigeonEventSink<MapContentGestureContext>) { this.sink = sink }
      override fun onCancel(p0: Any?) { sink = null }
    }

    PanEventsStreamHandler.register(messenger, panEvents, channelSuffix)
    ZoomEventsStreamHandler.register(messenger, zoomEvents, channelSuffix)
    RotateEventsStreamHandler.register(messenger, rotateEvents, channelSuffix)
    PitchEventsStreamHandler.register(messenger, pitchEvents, channelSuffix)

    fun reportMove(detector: MoveGestureDetector, state: GestureState) {
      val pixel = com.mapbox.maps.ScreenCoordinate(detector.currentEvent.x.toDouble(), detector.currentEvent.y.toDouble())
      val point = mapView.mapboxMap.coordinateForPixel(pixel)
      val context = MapContentGestureContext(pixel.toFLTScreenCoordinate(context), point, state)
      panEvents.sink?.success(context)
    }

    fun reportScale(detector: StandardScaleGestureDetector, state: GestureState) {
      val pixel = com.mapbox.maps.ScreenCoordinate(detector.currentEvent.x.toDouble(), detector.currentEvent.y.toDouble())
      val point = mapView.mapboxMap.coordinateForPixel(pixel)
      val context = MapContentGestureContext(pixel.toFLTScreenCoordinate(context), point, state)
      zoomEvents.sink?.success(context)
    }

    fun reportRotate(detector: RotateGestureDetector, state: GestureState) {
      val pixel = com.mapbox.maps.ScreenCoordinate(detector.currentEvent.x.toDouble(), detector.currentEvent.y.toDouble())
      val point = mapView.mapboxMap.coordinateForPixel(pixel)
      val context = MapContentGestureContext(pixel.toFLTScreenCoordinate(context), point, state)
      rotateEvents.sink?.success(context)
    }

    fun reportShove(detector: ShoveGestureDetector, state: GestureState) {
      val pixel = com.mapbox.maps.ScreenCoordinate(detector.currentEvent.x.toDouble(), detector.currentEvent.y.toDouble())
      val point = mapView.mapboxMap.coordinateForPixel(pixel)
      val context = MapContentGestureContext(pixel.toFLTScreenCoordinate(context), point, state)
      pitchEvents.sink?.success(context)
    }

    mapView.gestures.addOnMoveListener(object : OnMoveListener {
      override fun onMove(detector: MoveGestureDetector): Boolean {
        reportMove(detector, GestureState.CHANGED)
        return false
      }

      override fun onMoveBegin(detector: MoveGestureDetector) {
        reportMove(detector, GestureState.STARTED)
      }

      override fun onMoveEnd(detector: MoveGestureDetector) {
        reportMove(detector, GestureState.ENDED)
      }
    })

    mapView.gestures.addOnScaleListener(object : OnScaleListener {
      override fun onScale(detector: StandardScaleGestureDetector) {
        reportScale(detector, GestureState.CHANGED)
      }

      override fun onScaleBegin(detector: StandardScaleGestureDetector) {
        reportScale(detector, GestureState.STARTED)
      }

      override fun onScaleEnd(detector: StandardScaleGestureDetector) {
        reportScale(detector, GestureState.ENDED)
      }
    })

    mapView.gestures.addOnRotateListener(object : OnRotateListener {
      override fun onRotateBegin(detector: RotateGestureDetector) {
        reportRotate(detector, GestureState.STARTED)
      }

      override fun onRotate(detector: RotateGestureDetector) {
        reportRotate(detector, GestureState.CHANGED)
      }

      override fun onRotateEnd(detector: RotateGestureDetector) {
        reportRotate(detector, GestureState.ENDED)
      }
    })

    mapView.gestures.addOnShoveListener(object : OnShoveListener {
      override fun onShoveBegin(detector: ShoveGestureDetector) {
        reportShove(detector, GestureState.STARTED)
      }

      override fun onShove(detector: ShoveGestureDetector) {
        reportShove(detector, GestureState.CHANGED)
      }

      override fun onShoveEnd(detector: ShoveGestureDetector) {
        reportShove(detector, GestureState.ENDED)
      }
    })
  }
}

private fun Point.toFLTScreenCoordinate(): ScreenCoordinate {
  return ScreenCoordinate(x = latitude(), y = longitude())
}