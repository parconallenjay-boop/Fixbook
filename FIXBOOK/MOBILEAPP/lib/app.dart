import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'core/session_controller.dart';
import 'features/auth/auth_screen.dart';
import 'features/home/app_shell.dart';

class FixBookApp extends StatefulWidget {
  const FixBookApp({super.key, required this.session});

  final SessionController session;

  @override
  State<FixBookApp> createState() => _FixBookAppState();
}

class _FixBookAppState extends State<FixBookApp> {
  bool _browsingAsGuest = true;
  bool _registering = false;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.session,
    builder: (context, _) => MaterialApp(
      title: 'FixBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(
            decoration: BoxDecoration(
              color: AppTheme.background,
              gradient: RadialGradient(
                center: Alignment(-.78, -.82),
                radius: 1.15,
                colors: [Color(0x1A75F5D2), AppTheme.background],
              ),
            ),
          ),
          const IgnorePointer(child: CustomPaint(painter: _GridPainter())),
          child ?? const SizedBox.shrink(),
        ],
      ),
      home: widget.session.isInitializing
          ? const _StartupScreen()
          : widget.session.isSignedIn || _browsingAsGuest
          ? AppShell(
              session: widget.session,
              guest: !widget.session.isSignedIn,
              onSignIn: () => setState(() {
                _browsingAsGuest = false;
                _registering = false;
              }),
              onRegister: () => setState(() {
                _browsingAsGuest = false;
                _registering = true;
              }),
              onSignedOut: () => setState(() => _browsingAsGuest = true),
            )
          : AuthScreen(
              session: widget.session,
              startupMessage: widget.session.startupMessage,
              initialRegistering: _registering,
              onBrowseAsGuest: () => setState(() {
                _browsingAsGuest = true;
                _registering = false;
              }),
            ),
    ),
  );
}

class _StartupScreen extends StatelessWidget {
  const _StartupScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.home_repair_service_rounded, size: 52),
          SizedBox(height: 18),
          CircularProgressIndicator(),
        ],
      ),
    ),
  );
}

class _GridPainter extends CustomPainter {
  const _GridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x0875F5D2)
      ..strokeWidth = 1;
    for (double x = 0; x <= size.width; x += 44) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += 44) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _GridPainter oldDelegate) => false;
}
