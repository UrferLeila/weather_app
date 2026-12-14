import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:weather_app/src/constant/app_size.dart';
import 'package:weather_app/src/theme/theme.dart';

class NavBar extends ConsumerStatefulWidget {
  const NavBar({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<NavBar> createState() => _NavBarState();
}

class _NavBarState extends ConsumerState<NavBar> {
  int getSelectedIndex(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();

    if (location.startsWith("/history")) return 1;
    if (location.startsWith("/settings")) return 2;
    return 0;
  }

  void onItemTapped(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go("/home");
        break;
      case 1:
        context.go("/history");
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedIndex = getSelectedIndex(context);
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [BoxShadow(color: AppColors.blue)],
        ),
        child: SizedBox(
          height: Sizes.p80,
          child: BottomNavigationBar(
            backgroundColor: AppColors.blue,
            selectedItemColor: AppColors.white,
            unselectedItemColor: AppColors.white.withValues(alpha: 0.6),
            currentIndex: selectedIndex,
            onTap: (index) => onItemTapped(context, index),
            items: [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_outlined),
                activeIcon: Icon(Icons.home),
                label: "Home",
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.trending_up_outlined),
                activeIcon: Icon(Icons.trending_up),
                label: "History",
              ),
            ],
          ),
        ),
      ),
    );
  }
}
