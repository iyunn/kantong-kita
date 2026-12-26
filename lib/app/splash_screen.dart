import 'package:material_ui/material_ui.dart';

/// Tampil sebentar saat status login dibaca.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
