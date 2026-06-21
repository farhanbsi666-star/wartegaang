import 'package:flutter/material.dart';
import 'screens/admin/admin_main_screen.dart';
import 'screens/kasir/kasir_screen.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard/view_profile.dart'; 

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Warteg Bahagia',
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF0FDF4), 
        // Remove Comic Sans MS, fallback to modern system sans-serif
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  bool _isLoggedIn = false;
  Map<String, dynamic>? _userData;

  void _updateLoginStatus(bool status, [Map<String, dynamic>? data]) {
    setState(() {
      _isLoggedIn = status;
      if (status && data != null) {
        _userData = data;
      } else {
        _userData = null;
        _currentIndex = 0;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoggedIn) {
      return LoginScreen(onLoginSuccess: (data) => _updateLoginStatus(true, data));
    }

    final bool isAdmin = _userData?['role'] == 'admin';

    final List<Widget> screens = [
      isAdmin ? const AdminMainScreen() : KasirScreen(userData: _userData),
      ProfileScreen(
        onLogout: () => _updateLoginStatus(false),
        userData: _userData,
      ),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Color(0xFF15803D), // hijau-tua
              width: 3,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFFFFFFFF), // card-bg
          selectedItemColor: const Color(0xFF15803D), // hijau-tua for selected text
          unselectedItemColor: Colors.grey.shade500,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.normal,
            fontSize: 12,
          ),
          items: [
            if (isAdmin)
              const BottomNavigationBarItem(
                icon: Icon(Icons.list_alt_outlined),
                activeIcon: Icon(Icons.list_alt, color: Color(0xFFF59E0B)),
                label: 'Menu',
              )
            else
              const BottomNavigationBarItem(
                icon: Icon(Icons.book_outlined),
                activeIcon: Icon(Icons.book, color: Color(0xFFF59E0B)),
                label: 'Pesanan',
              ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person, color: Color(0xFFF59E0B)),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}

