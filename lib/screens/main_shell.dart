import 'package:flutter/material.dart';
import '../core/localization/app_strings.dart';
import '../core/services/app_state.dart';
import '../widgets/ad_banner_slot.dart';
import 'gallery_screen.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'studio_screen.dart';

class MainShell extends StatefulWidget {
  final AppState state;
  const MainShell({super.key, required this.state});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  int _studioTab = 0;

  void _openTab(int index, {int? studioTab}) {
    setState(() {
      _index = index;
      if (studioTab != null) {
        _studioTab = studioTab;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.state,
      builder: (context, _) {
        final s = AppStrings.of(context, widget.state.languageCode);
        final isTablet = MediaQuery.sizeOf(context).width >= 640;

        final pages = [
          HomeScreen(
            state: widget.state,
            onOpenGallery: () => _openTab(1),
            onOpenStudio: (tab) => _openTab(2, studioTab: tab),
          ),
          GalleryScreen(
            state: widget.state,
            onOpenStudio: () => _openTab(2, studioTab: 0),
          ),
          StudioScreen(
            state: widget.state,
            initialTab: _studioTab,
          ),
          SettingsScreen(state: widget.state),
        ];

        final destinations = [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: s.tr('nav_home'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.grid_view_outlined),
            selectedIcon: const Icon(Icons.grid_view_rounded),
            label: s.tr('nav_gallery'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.tune_outlined),
            selectedIcon: const Icon(Icons.tune_rounded),
            label: s.tr('nav_studio'),
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings_rounded),
            label: s.tr('nav_settings'),
          ),
        ];

        final body = IndexedStack(index: _index, children: pages);

        if (isTablet) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: _index,
                  onDestinationSelected: (i) => setState(() => _index = i),
                  labelType: NavigationRailLabelType.all,
                  destinations: [
                    NavigationRailDestination(
                      icon: const Icon(Icons.home_outlined),
                      selectedIcon: const Icon(Icons.home_rounded),
                      label: Text(s.tr('nav_home')),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.grid_view_outlined),
                      selectedIcon: const Icon(Icons.grid_view_rounded),
                      label: Text(s.tr('nav_gallery')),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.tune_outlined),
                      selectedIcon: const Icon(Icons.tune_rounded),
                      label: Text(s.tr('nav_studio')),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings_rounded),
                      label: Text(s.tr('nav_settings')),
                    ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  child: Column(
                    children: [
                      Expanded(child: body),
                      SafeArea(top: false, child: AdBannerSlot(isPro: widget.state.isPro)),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          body: body,
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AdBannerSlot(isPro: widget.state.isPro),
              NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                destinations: destinations,
              ),
            ],
          ),
        );
      },
    );
  }
}
