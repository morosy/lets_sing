import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_bottom_navigation.dart';

final StateProvider<int> navigationIndexProvider = StateProvider<int>(
  (Ref ref) => 0,
);

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key, required this.pages});

  final List<Widget> pages;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int currentIndex = ref.watch(navigationIndexProvider);

    return Scaffold(
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: IndexedStack(index: currentIndex, children: pages),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: SafeArea(
              top: false,
              child: AppBottomNavigation(
                currentIndex: currentIndex,
                onDestinationSelected: (int index) {
                  ref.read(navigationIndexProvider.notifier).state = index;
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
