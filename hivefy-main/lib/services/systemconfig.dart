import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// NOTE: The Hivefy update checker (GitHub releases / SourceForge JSON) was
// removed in AURÉ. The app no longer contacts the old Hivefy endpoints.

class SystemUiConfigurator {
  static Future<void> configure() async {
    // Restrict orientation
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Set edge-to-edge system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }
}
