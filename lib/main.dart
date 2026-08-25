import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'celebration_store.dart';
import 'roar_player.dart';
import 'screens/celebrate_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/styles_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  final store = await CelebrationStore.load();
  runApp(SuiiApp(store: store));
}

class SuiiApp extends StatelessWidget {
  const SuiiApp({super.key, required this.store});

  final CelebrationStore store;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Suii',
        debugShowCheckedModeBanner: false,
        theme: buildSuiiTheme(),
        home: SuiiShell(store: store),
      );
}

/// Three tabs, and the app opens on the pitch — no splash, no onboarding,
/// no permission prompt. The first tap should be a celebration.
class SuiiShell extends StatefulWidget {
  const SuiiShell({super.key, required this.store});

  final CelebrationStore store;

  @override
  State<SuiiShell> createState() => _SuiiShellState();
}

class _SuiiShellState extends State<SuiiShell> {
  final _roar = RoarPlayer();
  int _tab = 0;

  @override
  void dispose() {
    _roar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) => Scaffold(
          body: IndexedStack(
            index: _tab,
            children: [
              CelebrateScreen(store: widget.store, roar: _roar),
              StylesScreen(store: widget.store),
              StatsScreen(store: widget.store),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            height: 64,
            backgroundColor: const Color(0xCC080A0F),
            indicatorColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            selectedIndex: _tab,
            onDestinationSelected: (index) => setState(() => _tab = index),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.sports_soccer_outlined, color: SuiiColors.dim),
                selectedIcon: Icon(Icons.sports_soccer, color: SuiiColors.gold),
                label: 'Celebrate',
              ),
              NavigationDestination(
                icon: Icon(Icons.checkroom_outlined, color: SuiiColors.dim),
                selectedIcon: Icon(Icons.checkroom, color: SuiiColors.gold),
                label: 'Styles',
              ),
              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined, color: SuiiColors.dim),
                selectedIcon: Icon(Icons.bar_chart, color: SuiiColors.gold),
                label: 'Stats',
              ),
            ],
          ),
        ),
      );
}
