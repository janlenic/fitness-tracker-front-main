import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class BottomNav extends StatelessWidget {
  final int currentIndex;
  const BottomNav({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) {
        switch (index) {
          case 0: context.go('/home'); break;
          case 1: context.go('/workout/add'); break;
          case 2: context.go('/analytics'); break;
          case 3: context.go('/profile'); break;
        }
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Domov'),
        NavigationDestination(icon: Icon(Icons.add_circle), label: 'Nova vadba'),
        NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Analitika'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
      ],
    );
  }
}
