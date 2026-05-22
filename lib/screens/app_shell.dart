import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/localization.dart';
import '../app/theme.dart';
import '../models/models.dart';
import 'circle_detail_screen.dart';
import 'circles_screen.dart';
import 'community_screen.dart';
import 'create_circle_screen.dart';
import 'home_screen.dart';
import 'properties_screen.dart';
import 'wallet_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  void _openCircle(Circle circle) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => CircleDetailScreen(circleId: circle.id)),
    );
  }

  Future<void> _createCircle() async {
    final circleId = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CreateCircleScreen()),
    );
    if (!mounted || circleId == null) {
      return;
    }
    final circle = WuuriScope.of(context).circleById(circleId);
    _openCircle(circle);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final screens = [
      HomeScreen(
        onOpenCircle: _openCircle,
        onOpenCirclesTab: () => setState(() => _index = 1),
        onOpenPropertiesTab: () => setState(() => _index = 2),
      ),
      CirclesScreen(
        onOpenCircle: _openCircle,
        onCreateCircle: _createCircle,
      ),
      const PropertiesScreen(),
      const WalletScreen(),
      const CommunityScreen(),
    ];

    return Scaffold(
      body: DecoratedBox(
        decoration: appBackgroundDecoration(),
        child: SafeArea(
          child: IndexedStack(
            index: _index,
            children: screens,
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home_rounded), label: strings.text('home')),
          NavigationDestination(icon: const Icon(Icons.groups_outlined), selectedIcon: const Icon(Icons.groups_rounded), label: strings.text('circles')),
          NavigationDestination(icon: const Icon(Icons.domain_add_outlined), selectedIcon: const Icon(Icons.domain_rounded), label: strings.text('properties')),
          NavigationDestination(icon: const Icon(Icons.account_balance_wallet_outlined), selectedIcon: const Icon(Icons.account_balance_wallet_rounded), label: strings.text('wallet')),
          NavigationDestination(icon: const Icon(Icons.person_outline_rounded), selectedIcon: const Icon(Icons.person_rounded), label: strings.text('community')),
        ],
      ),
      floatingActionButton: _index == 1
          ? FloatingActionButton.extended(
              backgroundColor: WuuriColors.primary,
              foregroundColor: Colors.white,
              onPressed: _createCircle,
              icon: const Icon(Icons.add),
              label: Text(strings.text('createCircle')),
            )
          : null,
    );
  }
}
