import 'package:flutter/material.dart';
import '../home/home_screen.dart';
import '../requests/requests_screen.dart';
import '../bookings/bookings_screen.dart';
import '../profile/profile_screen.dart';
import '../../theme/app_colors.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;

  final _screens = const [
    HomeScreen(),
    RequestsScreen(),
    BookingsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _tab, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.buttonGreen.withValues(alpha: 0.12),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined, color: AppColors.navInactive),
            selectedIcon: Icon(Icons.dashboard, color: AppColors.buttonGreen),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.inbox_outlined, color: AppColors.navInactive),
            selectedIcon: Icon(Icons.inbox, color: AppColors.buttonGreen),
            label: 'Requests',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined, color: AppColors.navInactive),
            selectedIcon: Icon(Icons.calendar_month, color: AppColors.buttonGreen),
            label: 'Bookings',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline, color: AppColors.navInactive),
            selectedIcon: Icon(Icons.person, color: AppColors.buttonGreen),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
