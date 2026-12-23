import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'app/app.dart';
import 'core/bootstrap/desktop_window_stub.dart'
    if (dart.library.io) 'core/bootstrap/desktop_window_io.dart'
    as desktop_window;
import 'core/di/injection_container.dart';
import 'firebase_options_dev.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    await Firebase.initializeApp(options: DevelopmentFirebaseOptions.android);
  }

  await initDependencies();
  desktop_window.configureDesktopWindow();
  runApp(const DownlyApp());
}
