import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Runs on the laptop while screenshots_test.dart runs on the phone, and
/// saves every screenshot the test takes into docs/screenshots/.
Future<void> main() => integrationDriver(
      onScreenshot: (name, bytes, [args]) async {
        File('docs/screenshots/$name.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes);
        return true;
      },
    );
