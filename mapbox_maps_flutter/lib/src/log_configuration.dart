// ignore_for_file: experimental_member_use

import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

/// Global log-backend configuration for Mapbox SDKs.
///
/// Users subclass [LogWriterBackend] and pass an instance to
/// [registerLogWriterBackend]; passing `null` restores the default backend.
///
/// Supported platforms: Android, iOS.
@SupportedOn({
  MapboxPlatform.android,
  MapboxPlatform.ios,
}, reason: 'Web writes logs to the browser console.')
final class LogConfiguration {
  /// Registers [backend] as the backend that writes log messages.
  /// Passing `null` restores the default backend.
  ///
  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web writes logs to the browser console.')
  static void registerLogWriterBackend(LogWriterBackend? backend) {
    MapboxMapsFlutterPlatform.instance.logConfiguration
        .registerLogWriterBackend(backend);
  }
}
