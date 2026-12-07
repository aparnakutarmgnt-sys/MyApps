import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'discover_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static final tab = ValueNotifier<int>(0);

  static void goToTab(int i) => tab.value = i;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: tab,
      builder: (context, current, _) => Scaffold(
        body: IndexedStack(
          index: current,
          children: const [DiscoverScreen(), HistoryScreen(), ProfileScreen()],
        ),
        bottomNavigationBar: ListenableBuilder(
          listenable: AppState.I,
          builder: (context, _) => NavigationBar(
            selectedIndex: current,
            onDestinationSelected: goToTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.auto_awesome_outlined),
                selectedIcon: Icon(Icons.auto_awesome),
                label: 'Discover',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: AppState.I.history.isNotEmpty,
                  label: Text('${AppState.I.history.length}'),
                  child: const Icon(Icons.menu_book_outlined),
                ),
                selectedIcon: const Icon(Icons.menu_book_rounded),
                label: 'My Bites',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
