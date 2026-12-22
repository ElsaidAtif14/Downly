import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:window_manager/window_manager.dart';

import 'app/app.dart';
import 'core/di/injection_container.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initDependencies();

  if (Platform.isLinux || Platform.isWindows) {
    final window = WindowManager.instance.getCurrent();
    if (window == null) {
      throw StateError(
        'Downly desktop window is not available during startup.',
      );
    }

    window.title = 'Downly';
    window.minimumSize = const Size(1100, 720).toNative();
    window.setSize(const Size(1280, 1024).toNative(), false);
  }

  runApp(const DownlyApp());
}
