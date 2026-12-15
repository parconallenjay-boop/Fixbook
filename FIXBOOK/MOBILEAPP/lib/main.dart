import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/api_client.dart';
import 'core/session_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final session = SessionController(ApiClient());
  runApp(FixBookApp(session: session));
  session.initialize();
}
