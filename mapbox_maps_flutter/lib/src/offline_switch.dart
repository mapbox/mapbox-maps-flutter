// ignore_for_file: experimental_member_use

import 'package:flutter/foundation.dart';
import 'package:mapbox_maps_flutter_platform_interface/mapbox_maps_flutter_platform_interface_internal.dart';

/// Controls the Mapbox network stack connectivity.
///
/// Supported platforms: Android, iOS.
@SupportedOn({
  MapboxPlatform.android,
  MapboxPlatform.ios,
}, reason: 'Web does not support offline use.')
class OfflineSwitch {
  final OfflineSwitchPlatformInterface _impl;

  @internal
  OfflineSwitch(this._impl);

  /// Supported platforms: Android, iOS.
  @SupportedOn({
    MapboxPlatform.android,
    MapboxPlatform.ios,
  }, reason: 'Web does not support offline use.')
  static final OfflineSwitch shared = OfflineSwitch(
    MapboxMapsFlutterPlatform.instance.offlineSwitch,
  );

  /// Returns whether the Mapbox network stack is connected.
  Future<bool> get isMapboxStackConnected => _impl.isMapboxStackConnected;

  /// Enables or disables the Mapbox network stack.
  Future<void> setMapboxStackConnected(bool isConnected) =>
      _impl.setMapboxStackConnected(isConnected);
}
