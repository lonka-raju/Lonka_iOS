import 'package:flutter/material.dart';
import 'package:open_air/src/screens/library_page.dart';
import 'package:open_air/src/screens/search_page.dart';
import 'package:open_air/src/theme/air_theme.dart';
import 'package:open_air/src/widgets/mini_player.dart';

class ShellPage extends StatefulWidget {
  const ShellPage({super.key});

  @override
  State<ShellPage> createState() => _ShellPageState();
}

class _ShellPageState extends State<ShellPage> {
  int _tab = 0;
  final _searchNav = GlobalKey<NavigatorState>();
  final _libraryNav = GlobalKey<NavigatorState>();

  void _selectTab(int index) {
    final navigator = index == 0 ? _searchNav : _libraryNav;
    if (index == _tab) {
      navigator.currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() => _tab = index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          Navigator(
            key: _searchNav,
            onGenerateRoute: (settings) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const SearchPage(),
              );
            },
          ),
          Navigator(
            key: _libraryNav,
            onGenerateRoute: (settings) {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => const LibraryPage(),
              );
            },
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          NavigationBar(
            backgroundColor: AirColors.surface,
            selectedIndex: _tab,
            onDestinationSelected: _selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.search),
                label: 'Search',
              ),
              NavigationDestination(
                icon: Icon(Icons.library_music_outlined),
                selectedIcon: Icon(Icons.library_music),
                label: 'Library',
              ),
            ],
          ),
        ],
      ),
    );
  }
}
