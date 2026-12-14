import 'package:go_router/go_router.dart';
import 'package:weather_app/src/common_widgets/nav_bar.dart';
import 'package:weather_app/src/features/presentation/history_screen.dart';
import 'package:weather_app/src/features/presentation/home_screen.dart';

enum AppRoute { home, history, settings }

final goRouter = GoRouter(
  initialLocation: "/home",
  debugLogDiagnostics: true,
  routes: [
    ShellRoute(
      builder: (context, state, child) {
        return NavBar(child: child);
      },
      routes: [
        GoRoute(
          path: "/home",
          name: AppRoute.home.name,
          builder: (context, state) => const Home(),
        ),
        GoRoute(
          path: "/history",
          name: AppRoute.history.name,
          builder: (context, state) => const History(),
        ),
      ],
    ),
  ],
);
