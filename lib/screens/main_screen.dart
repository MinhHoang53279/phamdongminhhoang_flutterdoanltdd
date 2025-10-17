import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';
import '../core/theme/app_theme.dart';

class MainScreen extends StatefulWidget {
  final Widget child;
  
  const MainScreen({super.key, required this.child});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final List<String> _routes = [
    '/home',
    '/friends',
    '/leaderboard',
    '/profile',
  ];

  int _getCurrentIndex(BuildContext context) {
    final location = GoRouterState.of(context).matchedLocation;
    final index = _routes.indexOf(location);
    return index == -1 ? 0 : index;
  }

  void _onItemTapped(int index) {
    if (index != _getCurrentIndex(context)) {
      context.go(_routes[index]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _getCurrentIndex(context),
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppTheme.surfaceColor,
          selectedItemColor: AppTheme.primaryColor,
          unselectedItemColor: Colors.white54,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          items: [
            BottomNavigationBarItem(
              icon: const Icon(Icons.home_rounded),
              label: 'nav.home'.tr(),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.people_rounded),
              label: 'nav.friends'.tr(),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.leaderboard_rounded),
              label: 'nav.leaderboard'.tr(),
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person_rounded),
              label: 'nav.profile'.tr(),
            ),
          ],
        ),
      ),
    );
  }
}
