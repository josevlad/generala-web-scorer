import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'data/game_storage.dart';
import 'presentation/providers/game_provider.dart';
import 'presentation/screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GameStorage.init();
  runApp(const GeneralaApp());
}

class GeneralaApp extends StatelessWidget {
  const GeneralaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => GameProvider(),
      child: MaterialApp(
        title: 'Generala',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme,
        // En escritorio, permite deslizar entre jugadores arrastrando con el mouse.
        scrollBehavior: const MaterialScrollBehavior().copyWith(
          dragDevices: PointerDeviceKind.values.toSet(),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}