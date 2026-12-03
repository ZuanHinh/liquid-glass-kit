import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'showcase/showcase_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const LiquidGlassApp());
}

class LiquidGlassApp extends StatefulWidget {
  const LiquidGlassApp({super.key});

  @override
  State<LiquidGlassApp> createState() => _LiquidGlassAppState();
}

class _LiquidGlassAppState extends State<LiquidGlassApp> {
  bool _dark = true;

  ThemeData _theme(Brightness b) => ThemeData(
        brightness: b,
        useMaterial3: true,
        splashFactory: NoSplash.splashFactory,
        colorSchemeSeed: const Color(0xFF0A84FF),
      );

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: _dark ? Brightness.light : Brightness.dark,
        systemNavigationBarIconBrightness:
            _dark ? Brightness.light : Brightness.dark,
      ),
    );

    return MaterialApp(
      title: 'Liquid Glass Kit',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      home: ShowcasePage(
        dark: _dark,
        onThemeChanged: (v) => setState(() => _dark = v),
      ),
    );
  }
}
