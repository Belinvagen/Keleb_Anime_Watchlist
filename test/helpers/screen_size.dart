import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// Sets the test screen to [width] x [height] logical pixels (dp) and
/// restores the default after the test.
void setScreenSize(WidgetTester tester, double width, {double height = 800}) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = Size(width, height);
  addTearDown(tester.view.reset);
}
