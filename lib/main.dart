import 'package:material_ui/material_ui.dart';

// Tahap 1b: kerangka kosong untuk membuktikan proyek jalan di Android & web.
// Tema, router, l10n, dan token desain dipasang di Tahap 2a (ROADMAP).
void main() {
  runApp(const KantongKitaApp());
}

class KantongKitaApp extends StatelessWidget {
  const KantongKitaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kantong Kita',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(brightness: Brightness.light),
      darkTheme: ThemeData(brightness: Brightness.dark),
      home: const _PlaceholderScreen(),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Kantong Kita', style: textTheme.headlineMedium),
              const SizedBox(height: 8),
              Text('Tahap 1b', style: textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
