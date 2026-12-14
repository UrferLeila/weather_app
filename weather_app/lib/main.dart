import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:weather_app/src/routing/app_router.dart';
import 'package:weather_app/src/theme/theme.dart';
import "package:flutter_web_plugins/url_strategy.dart";

void main() {
  usePathUrlStrategy();
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: "Weather App",
      darkTheme: AppColors.primaryTheme,
      routerConfig: goRouter,
    );
  }
}
