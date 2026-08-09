import 'package:flutter/material.dart';
import '../widgets/app_header.dart';
import '../widgets/bottom_navbar.dart';

class BerandaScreen extends StatelessWidget {
  const BerandaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Beranda'),
      bottomNavigationBar: const BottomNavbar(selectedIndex: 0),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: const Color(0xFF1A3A8F).withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.home_outlined,
                color: Color(0xFF1A3A8F),
                size: 36,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Beranda',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1A3A8F),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Konten Beranda segera hadir',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
