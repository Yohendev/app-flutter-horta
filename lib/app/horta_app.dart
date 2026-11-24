part of '../main.dart';

/// Widget raiz do aplicativo HortaApp.
/// Configura o tema global, paleta de cores Material 3 e tipografia padrão.
class HortaApp extends StatelessWidget {
  const HortaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Horta',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _canvas,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _sage,
          primary: _sage,
          secondary: _yellow,
          surface: Colors.white,
        ),
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: 'Arial', bodyColor: _ink, displayColor: _ink),
      ),
      home: const GardenShell(),
    );
  }
}
