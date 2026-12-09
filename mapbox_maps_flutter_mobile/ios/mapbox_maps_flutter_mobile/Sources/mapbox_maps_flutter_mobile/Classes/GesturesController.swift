import Foundation
@_spi(Experimental) import MapboxMaps
import Flutter

/// Shared sink-management for the four `MapContentGestureContext`-typed
/// pigeon stream handlers. Each gesture-specific subclass conforms and
/// inherits `send` for free; only the storage and the two pigeon
/// overrides are repeated (Swift can't override a parent class method
/// from a protocol extension).
private protocol GestureEventStream: AnyObject {
    var sink: PigeonEventSink<MapContentGestureContext>? { get }
}

extension GestureEventStream {
    func send(_ event: MapContentGestureContext) { sink?.success(event) }
}

private final class PanEventStream: PanEventsStreamHandler, GestureEventStream {
    var sink: PigeonEventSink<MapContentGestureContext>?
    override func onListen(withArguments _: Any?, sink: PigeonEventSink<MapContentGestureContext>) { self.sink = sink }
    override func onCancel(withArguments _: Any?) { sink = nil }
}

private final class ZoomEventStream: ZoomEventsStreamHandler, GestureEventStream {
    var sink: PigeonEventSink<MapContentGestureContext>?
    override func onListen(withArguments _: Any?, sink: PigeonEventSink<MapContentGestureContext>) { self.sink = sink }
    override func onCancel(withArguments _: Any?) { sink = nil }
}

private final class RotateEventStream: RotateEventsStreamHandler, GestureEventStream {
    var sink: PigeonEventSink<MapContentGestureContext>?
    override func onListen(withArguments _: Any?, sink: PigeonEventSink<MapContentGestureContext>) { self.sink = sink }
    override func onCancel(withArguments _: Any?) { sink = nil }
}

private final class PitchEventStream: PitchEventsStreamHandler, GestureEventStream {
    var sink: PigeonEventSink<MapContentGestureContext>?
    override func onListen(withArguments _: Any?, sink: PigeonEventSink<MapContentGestureContext>) { self.sink = sink }
    override func onCancel(withArguments _: Any?) { sink = nil }
}

final class GesturesController: NSObject, UIGestureRecognizerDelegate {

    private let mapView: MapView
    private let messenger: SuffixBinaryMessenger

    private let panStream = PanEventStream()
    private let zoomStream = ZoomEventStream()
    private let rotateStream = RotateEventStream()
    private let pitchStream = PitchEventStream()

    init(withMapView mapView: MapView, messenger: SuffixBinaryMessenger) {
        self.mapView = mapView
        self.messenger = messenger
        super.init()
        register(messenger: messenger)
    }

    private func register(messenger: SuffixBinaryMessenger) {
        mapView.gestures.panGestureRecognizer.addTarget(self, action: #selector(onMapPan))
        mapView.gestures.quickZoomGestureRecognizer.addTarget(self, action: #selector(onMapQuickZoom))
        mapView.gestures.pinchGestureRecognizer.addTarget(self, action: #selector(onMapPinch))
        mapView.gestures.doubleTapToZoomInGestureRecognizer.addTarget(self, action: #selector(onMapDoubleTapZoomIn))
        mapView.gestures.doubleTouchToZoomOutGestureRecognizer.addTarget(self, action: #selector(onMapDoubleTouchZoomOut))
        mapView.gestures.rotateGestureRecognizer.addTarget(self, action: #selector(onMapRotate))
        mapView.gestures.pitchGestureRecognizer.addTarget(self, action: #selector(onMapPitch))

        PanEventsStreamHandler.register(with: messenger.messenger, instanceName: messenger.suffix, streamHandler: panStream)
        ZoomEventsStreamHandler.register(with: messenger.messenger, instanceName: messenger.suffix, streamHandler: zoomStream)
        RotateEventsStreamHandler.register(with: messenger.messenger, instanceName: messenger.suffix, streamHandler: rotateStream)
        PitchEventsStreamHandler.register(with: messenger.messenger, instanceName: messenger.suffix, streamHandler: pitchStream)
    }

    private func makeContext(at touchPoint: CGPoint, state: UIGestureRecognizer.State) -> MapContentGestureContext {
        let point = Point(mapView.mapboxMap.coordinate(for: touchPoint))
        return MapContentGestureContext(
            touchPosition: touchPoint.toFLTScreenCoordinate(),
            point: point,
            gestureState: state.toFLTGestureState()
        )
    }

    @objc private func onMapPan(_ sender: UIPanGestureRecognizer) {
        guard sender.state == .began || sender.state == .changed || sender.state == .ended else { return }
        let context = makeContext(at: sender.location(in: mapView), state: sender.state)
        panStream.send(context)
    }

    @objc private func onMapQuickZoom(_ sender: UIGestureRecognizer) {
        guard sender.state == .began || sender.state == .changed || sender.state == .ended else { return }
        let context = makeContext(at: sender.location(in: mapView), state: sender.state)
        zoomStream.send(context)
    }

    @objc private func onMapPinch(_ sender: UIPinchGestureRecognizer) {
        guard sender.state == .began || sender.state == .changed || sender.state == .ended else { return }
        let context = makeContext(at: sender.location(in: mapView), state: sender.state)
        zoomStream.send(context)
    }

    @objc private func onMapDoubleTapZoomIn(_ sender: UITapGestureRecognizer) {
        guard sender.state == .ended else { return }
        let context = makeContext(at: sender.location(in: mapView), state: sender.state)
        zoomStream.send(context)
    }

    @objc private func onMapDoubleTouchZoomOut(_ sender: UITapGestureRecognizer) {
        guard sender.state == .ended else { return }
        let context = makeContext(at: sender.location(in: mapView), state: sender.state)
        zoomStream.send(context)
    }

    @objc private func onMapRotate(_ sender: UIGestureRecognizer) {
        guard sender.state == .began || sender.state == .changed || sender.state == .ended else { return }
        rotateStream.send(makeContext(at: sender.location(in: mapView), state: sender.state))
    }

    @objc private func onMapPitch(_ sender: UIGestureRecognizer) {
        guard sender.state == .began || sender.state == .changed || sender.state == .ended else { return }
        pitchStream.send(makeContext(at: sender.location(in: mapView), state: sender.state))
    }
}

extension GesturesController: _GesturesSettingsMessenger {

    private static func unsupported(_ name: String) -> FlutterError {
        FlutterError(code: "unsupported_gesture_setting", message: "\(name) is not supported on iOS.", details: nil)
    }

    func getPanEnabled() throws -> Bool { mapView.gestures.options.panEnabled }
    func setPanEnabled(value: Bool) throws { mapView.gestures.options.panEnabled = value }

    func getPanDecelerationEnabled() throws -> Bool { mapView.gestures.options.panDecelerationFactor > 0.0 }
    func setPanDecelerationEnabled(value: Bool) throws {
        mapView.gestures.options.panDecelerationFactor = value ? UIScrollView.DecelerationRate.normal.rawValue : 0.0
    }

    func getPanMode() throws -> PanMode {
        switch mapView.gestures.options.panMode {
        case .horizontal: return .hORIZONTAL
        case .vertical: return .vERTICAL
        case .horizontalAndVertical: return .hORIZONTALANDVERTICAL
        }
    }
    func setPanMode(value: PanMode) throws {
        switch value {
        case .hORIZONTAL: mapView.gestures.options.panMode = MapboxMaps.PanMode.horizontal
        case .vERTICAL: mapView.gestures.options.panMode = MapboxMaps.PanMode.vertical
        case .hORIZONTALANDVERTICAL: mapView.gestures.options.panMode = MapboxMaps.PanMode.horizontalAndVertical
        }
    }

    func getPinchToZoomEnabled() throws -> Bool { mapView.gestures.options.pinchZoomEnabled }
    func setPinchToZoomEnabled(value: Bool) throws { mapView.gestures.options.pinchZoomEnabled = value }

    func getDoubleTapToZoomInEnabled() throws -> Bool { mapView.gestures.options.doubleTapToZoomInEnabled }
    func setDoubleTapToZoomInEnabled(value: Bool) throws { mapView.gestures.options.doubleTapToZoomInEnabled = value }

    func getQuickZoomEnabled() throws -> Bool { mapView.gestures.options.quickZoomEnabled }
    func setQuickZoomEnabled(value: Bool) throws { mapView.gestures.options.quickZoomEnabled = value }

    func getDoubleTouchToZoomOutEnabled() throws -> Bool { mapView.gestures.options.doubleTouchToZoomOutEnabled }
    func setDoubleTouchToZoomOutEnabled(value: Bool) throws { mapView.gestures.options.doubleTouchToZoomOutEnabled = value }

    func getPinchToZoomDecelerationEnabled() throws -> Bool { throw Self.unsupported("pinchToZoomDecelerationEnabled") }
    func setPinchToZoomDecelerationEnabled(value: Bool) throws { throw Self.unsupported("pinchToZoomDecelerationEnabled") }

    func getZoomAnimationAmount() throws -> Double { throw Self.unsupported("zoomAnimationAmount") }
    func setZoomAnimationAmount(value: Double) throws { throw Self.unsupported("zoomAnimationAmount") }

    func getRotateEnabled() throws -> Bool { mapView.gestures.options.rotateEnabled }
    func setRotateEnabled(value: Bool) throws { mapView.gestures.options.rotateEnabled = value }

    func getRotateDecelerationEnabled() throws -> Bool { throw Self.unsupported("rotateDecelerationEnabled") }
    func setRotateDecelerationEnabled(value: Bool) throws { throw Self.unsupported("rotateDecelerationEnabled") }

    func getPitchEnabled() throws -> Bool { mapView.gestures.options.pitchEnabled }
    func setPitchEnabled(value: Bool) throws { mapView.gestures.options.pitchEnabled = value }

    func getFocalPoint() throws -> ScreenCoordinate? {
        mapView.gestures.options.focalPoint.map { ScreenCoordinate(x: $0.x, y: $0.y) }
    }
    func setFocalPoint(value: ScreenCoordinate?) throws {
        mapView.gestures.options.focalPoint = value.map { CGPoint(x: $0.x, y: $0.y) }
    }

    func getSimultaneousRotateAndPinchZoomEnabled() throws -> Bool {
        mapView.gestures.options.simultaneousRotateAndPinchZoomEnabled
    }
    func setSimultaneousRotateAndPinchZoomEnabled(value: Bool) throws {
        mapView.gestures.options.simultaneousRotateAndPinchZoomEnabled = value
    }

    func getPinchPanEnabled() throws -> Bool { mapView.gestures.options.pinchPanEnabled }
    func setPinchPanEnabled(value: Bool) throws { mapView.gestures.options.pinchPanEnabled = value }

    func getIncreasePinchToZoomThresholdWhenRotating() throws -> Bool {
        throw Self.unsupported("increasePinchToZoomThresholdWhenRotating")
    }
    func setIncreasePinchToZoomThresholdWhenRotating(value: Bool) throws {
        throw Self.unsupported("increasePinchToZoomThresholdWhenRotating")
    }

    func getIncreaseRotateThresholdWhenPinchingToZoom() throws -> Bool {
        throw Self.unsupported("increaseRotateThresholdWhenPinchingToZoom")
    }
    func setIncreaseRotateThresholdWhenPinchingToZoom(value: Bool) throws {
        throw Self.unsupported("increaseRotateThresholdWhenPinchingToZoom")
    }
}
