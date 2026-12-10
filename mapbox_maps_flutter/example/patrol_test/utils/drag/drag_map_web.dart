import 'package:flutter/widgets.dart';
import 'package:web/web.dart' as web;

import '../../patrol.dart';

/// Drags the map at [at] to the left with DOM mouse events.
///
/// [at] is relative to the window size. GL JS listens for `mousedown` on the
/// map canvas and for `mousemove` and `mouseup` on the window, so the move
/// events go to the document.
Future<void> dragMap(
  PatrolIntegrationTester $, {
  Offset at = const Offset(0.5, 0.5),
}) async {
  final x = web.window.innerWidth * at.dx;
  final y = web.window.innerHeight * at.dy;
  final distance = web.window.innerWidth * 0.3;
  final target = web.document.elementFromPoint(x, y);
  if (target == null) throw StateError('No element at ($x, $y)');

  target.dispatchEvent(_mouseEvent('mousedown', x, y, buttons: 1));
  for (var step = 1; step <= 10; step++) {
    web.document.dispatchEvent(
      _mouseEvent('mousemove', x - distance * step / 10, y, buttons: 1),
    );
    await $.tester.pump(const Duration(milliseconds: 16));
  }
  web.document.dispatchEvent(_mouseEvent('mouseup', x - distance, y));
  await $.tester.pump(const Duration(milliseconds: 16));
}

web.MouseEvent _mouseEvent(String type, num x, num y, {int buttons = 0}) =>
    web.MouseEvent(
      type,
      web.MouseEventInit(
        clientX: x.round(),
        clientY: y.round(),
        bubbles: true,
        cancelable: true,
        buttons: buttons,
      ),
    );
