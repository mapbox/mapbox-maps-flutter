import 'package:flutter/widgets.dart';

import '../../patrol.dart';

/// Drags the map at [at] to the left with a native touch gesture.
///
/// [at] is relative to the screen size. A Flutter test gesture does not reach
/// the native map view, so the drag goes through the platform automation of
/// Patrol.
Future<void> dragMap(
  PatrolIntegrationTester $, {
  Offset at = const Offset(0.5, 0.5),
}) => $.platform.mobile.swipe(from: at, to: Offset(at.dx - 0.3, at.dy));
