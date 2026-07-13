import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/login/login_screen.dart';
import '../screens/register/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/bet/bet_screen.dart';
import '../screens/tickets/tickets_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/results/results_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

GoRouter createRouter(AuthProvider authProvider) {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    refreshListenable: authProvider,
    redirect: (context, state) {
      final isAuthenticated = authProvider.isAuthenticated;
      final isLoginRoute = state.matchedLocation == '/login' ||
          state.matchedLocation == '/register';

      if (!isAuthenticated && !isLoginRoute) return '/login';
      if (isAuthenticated && isLoginRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return MainScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/bet',
                builder: (context, state) => const BetScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/results',
                builder: (context, state) => const ResultsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tickets',
                builder: (context, state) => const TicketsScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const ProfileScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

// Scaffold principal con Bottom Navigation Bar estilo BetPlay
class MainScaffold extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const MainScaffold({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: GNav(
              selectedIndex: navigationShell.currentIndex,
              onTabChange: (index) {
                navigationShell.goBranch(
                  index,
                  initialLocation: index == navigationShell.currentIndex,
                );
              },
              color: Colors.white54,
              activeColor: const Color(0xFFE94560),
              tabActiveBorder: Border.all(color: const Color(0xFFE94560), width: 1),
              gap: 8,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              tabs: const [
                GButton(
                  icon: Icons.home_rounded,
                  text: 'Inicio',
                ),
                GButton(
                  icon: Icons.casino_rounded,
                  text: 'Jugar',
                ),
                GButton(
                  icon: Icons.emoji_events_rounded,
                  text: 'Resultados',
                ),
                GButton(
                  icon: Icons.confirmation_number_rounded,
                  text: 'Tickets',
                ),
                GButton(
                  icon: Icons.person_rounded,
                  text: 'Perfil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Reimplementacion ligera de GNav para evitar dependencia extra
class GNav extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTabChange;
  final Color color;
  final Color activeColor;
  final Border? tabActiveBorder;
  final double gap;
  final EdgeInsets padding;
  final List<GButton> tabs;

  const GNav({
    super.key,
    required this.selectedIndex,
    required this.onTabChange,
    required this.color,
    required this.activeColor,
    this.tabActiveBorder,
    this.gap = 8,
    this.padding = EdgeInsets.zero,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: tabs.asMap().entries.map((entry) {
        final index = entry.key;
        final tab = entry.value;
        final isSelected = index == selectedIndex;

        return Expanded(
          child: GestureDetector(
            onTap: () => onTabChange(index),
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: padding,
              decoration: isSelected && tabActiveBorder != null
                  ? BoxDecoration(
                      border: tabActiveBorder,
                      borderRadius: BorderRadius.circular(12),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    tab.icon,
                    color: isSelected ? activeColor : color,
                    size: 24,
                  ),
                  if (tab.text != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      tab.text!,
                      style: TextStyle(
                        color: isSelected ? activeColor : color,
                        fontSize: 11,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class GButton {
  final IconData icon;
  final String? text;

  const GButton({required this.icon, this.text});
}