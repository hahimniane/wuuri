import 'package:flutter/material.dart';

import '../screens/app_shell.dart';
import '../screens/onboarding_flow.dart';
import 'app_state.dart';
import 'theme.dart';

class WuuriRoot extends StatefulWidget {
  const WuuriRoot({super.key});

  @override
  State<WuuriRoot> createState() => _WuuriRootState();
}

class _WuuriRootState extends State<WuuriRoot> {
  final WuuriController _controller = WuuriController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WuuriScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Wuuri',
            theme: buildWuuriTheme(),
            home: _controller.isOnboardingComplete ? const AppShell() : const OnboardingFlow(),
          );
        },
      ),
    );
  }
}
