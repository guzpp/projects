import 'package:flutter/material.dart';

import '../services/favorites_store.dart';
import 'diary_screen.dart';
import 'favorites_screen.dart';
import 'map_screen.dart';
import 'profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  // IndexedStack пази състоянието на всеки раздел (картата не се
  // зарежда наново при превключване)
  static const _pages = [
    MapScreen(),
    FavoritesScreen(),
    DiaryScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    favoritesStore.load(); // зарежда любимите при влизане
  }

  @override
  void dispose() {
    favoritesStore.clear(); // чисти ги при изход
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.location_on_outlined),
            selectedIcon: Icon(Icons.location_on),
            label: 'Карта',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Любими',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            selectedIcon: Icon(Icons.assignment),
            label: 'Дневник',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Профил',
          ),
        ],
      ),
    );
  }
}