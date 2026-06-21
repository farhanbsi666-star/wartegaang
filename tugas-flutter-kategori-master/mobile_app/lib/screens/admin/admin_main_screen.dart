import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'kelola_menu_screen.dart';
import '../kategori/list_kategori.dart';
import '../kasir/kasir_history_screen.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const DashboardScreen(),
    const KelolaMenuScreen(),
    const ListKategoriScreen(),
    const KasirHistoryScreen(), // Reuse KasirHistoryScreen as Laporan Transaksi
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pop(context); // Close the drawer
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Warteg', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF15803D),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF15803D),
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color(0xFF16A34A),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.restaurant, color: Colors.white, size: 48),
                  SizedBox(height: 8),
                  Text('Admin Warteg', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
            _buildDrawerItem(icon: Icons.dashboard, title: 'Dashboard', index: 0),
            _buildDrawerItem(icon: Icons.fastfood, title: 'Kelola Menu', index: 1),
            _buildDrawerItem(icon: Icons.folder, title: 'Kategori', index: 2),
            _buildDrawerItem(icon: Icons.receipt_long, title: 'Laporan Transaksi', index: 3),
          ],
        ),
      ),
      body: _pages[_selectedIndex],
    );
  }

  Widget _buildDrawerItem({required IconData icon, required String title, required int index}) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      leading: Icon(icon, color: isSelected ? const Color(0xFFF59E0B) : Colors.white),
      title: Text(title, style: TextStyle(color: isSelected ? const Color(0xFFF59E0B) : Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      selected: isSelected,
      onTap: () => _onItemTapped(index),
    );
  }
}
