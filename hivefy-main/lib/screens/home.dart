// lib/screens/home.dart
import 'package:flutter/material.dart';
import '../components/glass.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconly/iconly.dart';
import 'package:page_transition/page_transition.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../shared/constants.dart';
import '../shared/player.dart';
import 'features/drawer.dart';
import 'dashboard.dart';
import 'features/profile.dart';
import 'library.dart';
import 'search.dart';

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState<Home> createState() => HomeState();
}

class HomeState extends ConsumerState<Home> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  // per-tab navigators
  final List<GlobalKey<NavigatorState>> _navigatorKeys = [
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
    GlobalKey<NavigatorState>(),
  ];

  late final List<Widget> _navigators;

  @override
  void initState() {
    super.initState();

    _navigators = [
      _buildNavigator(const Dashboard(), _navigatorKeys[0]),
      _buildNavigator(const Search(), _navigatorKeys[1]),
      _buildNavigator(const LibraryPage(), _navigatorKeys[2]),
    ];
    loadProfiles();
  }

  Widget _buildNavigator(Widget page, GlobalKey<NavigatorState> key) {
    return Navigator(
      key: key,
      onGenerateRoute: (_) => MaterialPageRoute(builder: (_) => page),
    );
  }

  // Helper to push into the currently active tab navigator
  Future<void> pushToActiveTab(Widget page) async {
    final tabIndex = ref.read(tabIndexProvider);
    final currentKey = _navigatorKeys[tabIndex];
    final state = currentKey.currentState;

    if (state != null) {
      state.push(
        PageTransition(
          type: PageTransitionType.rightToLeft,
          duration: const Duration(milliseconds: 100),
          reverseDuration: const Duration(milliseconds: 100),
          child: page,
        ),
      );
    } else {
      Navigator.of(context).push(
        PageTransition(
          type: PageTransitionType.rightToLeft,
          duration: const Duration(milliseconds: 100),
          reverseDuration: const Duration(milliseconds: 100),
          child: page,
        ),
      );
    }
  }

  Future<bool> onWillPop() async {
    final tabIndex = ref.read(tabIndexProvider);
    final currentKey = _navigatorKeys[tabIndex];
    final currentState = currentKey.currentState;
    if (currentState != null && currentState.canPop()) {
      currentState.pop();
      return false;
    }
    if (tabIndex != 0) {
      ref.read(tabIndexProvider.notifier).state = 0;
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final tabIndex = ref.watch(tabIndexProvider);
    final isKeyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final currentKey = _navigatorKeys[tabIndex];
        final currentState = currentKey.currentState;
        if (currentState != null && currentState.canPop()) {
          currentState.pop();
          return;
        }
        if (tabIndex != 0) {
          ref.read(tabIndexProvider.notifier).state = 0;
          return;
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        drawer: SideDrawer(
          onNavigate: (page) async {
            Navigator.of(context).pop();
            await Future.delayed(const Duration(microseconds: 300));
            await pushToActiveTab(page);
          },
        ),
        body: Stack(
          children: [
            IndexedStack(index: tabIndex, children: _navigators),
            if (!isKeyboardVisible)
              const Align(
                alignment: Alignment.bottomCenter,
                child: MiniPlayer(),
              ),
          ],
        ),
        bottomNavigationBar: _buildBottomNavBar(tabIndex),
      ),
    );
  }

  Widget _buildBottomNavBar(int tabIndex) {
    const items = <_NavItem>[
      _NavItem(IconlyBroken.home, 'Home'),
      _NavItem(IconlyLight.search, 'Search'),
      _NavItem(IconlyBroken.chart, 'Library'),
    ];

    // Floating liquid-glass bar. It still occupies the Scaffold's
    // bottomNavigationBar slot, so the body (and the untouched MiniPlayer
    // that is aligned to the bottom of the body) keeps sitting above it.
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 4, 22, 10),
        child: GlassCard(
          radius: 30,
          blur: 24,
          strong: true,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          child: Row(
            children: List.generate(items.length, (i) {
              final active = i == tabIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () async {
                    ref.read(tabIndexProvider.notifier).state = i;
                    final prefs = await SharedPreferences.getInstance();
                    prefs.setInt('last_index', i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    height: 46,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(23),
                      color:
                          active
                              ? AureColors.ink.withValues(alpha: 0.07)
                              : Colors.transparent,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          items[i].icon,
                          size: 24,
                          color: active ? AureColors.ink : AureColors.muted,
                        ),
                        if (active) ...[
                          const SizedBox(width: 6),
                          Text(
                            items[i].label,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AureColors.ink,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem(this.icon, this.label);
}
