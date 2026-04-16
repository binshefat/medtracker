import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';
import 'home_screen.dart';
import 'medicine_screens.dart';
import 'records_screen.dart';
import 'history_screen.dart';
import 'profile_screen.dart';

class MainNav extends StatefulWidget {
  const MainNav({super.key});
  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _idx = 0;

  final _pages = const [
    HomeScreen(),
    MedicineListScreen(),
    RecordsScreen(),
    HistoryScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      body: IndexedStack(index: _idx, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _idx,
        onTap: (i) => setState(() => _idx = i),
        items: [
          BottomNavigationBarItem(icon: const Icon(Icons.home_outlined),       activeIcon: const Icon(Icons.home_rounded),       label: l.home),
          BottomNavigationBarItem(icon: const Icon(Icons.medication_outlined), activeIcon: const Icon(Icons.medication_rounded), label: l.medicines),
          BottomNavigationBarItem(icon: const Icon(Icons.folder_outlined),     activeIcon: const Icon(Icons.folder_rounded),     label: l.records),
          BottomNavigationBarItem(icon: const Icon(Icons.bar_chart_outlined),  activeIcon: const Icon(Icons.bar_chart_rounded),  label: l.history),
          BottomNavigationBarItem(icon: const Icon(Icons.person_outline),      activeIcon: const Icon(Icons.person_rounded),     label: l.profile),
        ],
      ),
    );
  }
}
