import 'package:flutter/material.dart';
import 'mother_home_screen.dart';
import 'mother_tasks_screen.dart';
import 'mother_health_dashboard_screen.dart';
import 'mother_support_screen_placeholder.dart';
import 'mother_profile_screen.dart';
import '../services/auth_service.dart';

class MotherMainScreen extends StatefulWidget {
  const MotherMainScreen({super.key});

  @override
  _MotherMainScreenState createState() => _MotherMainScreenState();
}

class _MotherMainScreenState extends State<MotherMainScreen> {
  int _currentIndex = 0;
  late List<Widget> _screens;
  bool _isFather = false; // Demo purposes, can be toggled or fetched from service

  @override
  void initState() {
    super.initState();
    _checkUserRole();
    _screens = [
      MotherHomeScreen(onNavigateToTasks: () => setState(() => _currentIndex = 1)),
      const MotherTasksScreen(),
      MotherHealthDashboardScreen(isFather: _isFather),
      const MotherSupportScreenPlaceholder(),
      const MotherProfileScreen(),
    ];
  }

  void _checkUserRole() {
    // In a real app, fetch from AuthService. For demo, we default to Mother.
    // If you want to see Father view, set _isFather = true manually here.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) => setState(() => _currentIndex = index),
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFFC2185B),
            unselectedItemColor: const Color(0xFF9CA3AF),
            selectedFontSize: 12,
            unselectedFontSize: 11,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home_rounded),
                activeIcon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.task_alt_outlined),
                activeIcon: Icon(Icons.task_alt),
                label: 'Tasks',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.favorite_outline),
                activeIcon: Icon(Icons.favorite),
                label: 'Health',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.support_agent_outlined),
                activeIcon: Icon(Icons.support_agent),
                label: 'Support',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person_outline),
                activeIcon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
