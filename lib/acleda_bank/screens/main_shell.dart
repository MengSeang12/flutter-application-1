import 'package:flutter/material.dart';

import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';
import 'favorites_tab.dart';
import 'home_tab.dart';
import 'menu_tab.dart';
import 'notifications_tab.dart';

/// Main ACLEDA Mobile shell featuring the floating frosted-glass 4-button dock:
/// [Favorites] • [Home] • [Notifications] • [AI Assistant / Menu].
class AcledaMainShell extends StatefulWidget {
  const AcledaMainShell({super.key});

  @override
  State<AcledaMainShell> createState() => _AcledaMainShellState();
}

class _AcledaMainShellState extends State<AcledaMainShell> {
  // Index 1 is Home so the dock highlights the 2nd circular icon like the screenshot.
  int _index = 1;

  void _selectTab(int idx) {
    if (_index == idx) return;
    setState(() => _index = idx);
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final unread = app.unreadNotificationCount;
    final khmer = app.isKhmer;

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: [
          const AcledaFavoritesTab(),
          AcledaHomeTab(onOpenNotifications: () => _selectTab(2)),
          const AcledaNotificationsTab(),
          const AcledaMenuTab(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: FrostedGlassPill(
            borderRadius: 40,
            height: 74,
            tintAlpha: 0.22,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                // 1. Favorites (Heart)
                FrostedGlassCircleButton(
                  size: 54,
                  tooltip: khmer ? 'ចំណូលចិត្ត' : 'Favorites',
                  activeGlow: _index == 0,
                  icon: Icon(
                    _index == 0 ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                  onTap: () => _selectTab(0),
                ),

                // 2. Home (Active central-left bright glass circle)
                FrostedGlassCircleButton(
                  size: 54,
                  tooltip: khmer ? 'ទំព័រដើម' : 'Home',
                  activeGlow: _index == 1,
                  icon: Icon(
                    _index == 1 ? Icons.home_rounded : Icons.home_outlined,
                    color: Colors.white,
                    size: 27,
                  ),
                  onTap: () => _selectTab(1),
                ),

                // 3. Notifications / Updates card with unread red dot
                FrostedGlassCircleButton(
                  size: 54,
                  tooltip: khmer ? 'ជូនដំណឹង' : 'Notifications',
                  activeGlow: _index == 2,
                  icon: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Icon(
                        _index == 2 ? Icons.article_rounded : Icons.article_outlined,
                        color: Colors.white,
                        size: 25,
                      ),
                      if (unread > 0)
                        Positioned(
                          top: -3,
                          right: -4,
                          child: Container(
                            width: 9.5,
                            height: 9.5,
                            decoration: BoxDecoration(
                              color: AcledaColors.khqrRed,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.2),
                            ),
                          ),
                        ),
                    ],
                  ),
                  onTap: () => _selectTab(2),
                ),

                // 4. AI Chatbot & Menu Hub
                FrostedGlassCircleButton(
                  size: 54,
                  tooltip: khmer ? 'ម៉ឺនុយ' : 'Menu',
                  darkTint: true,
                  activeGlow: _index == 3,
                  icon: const AiBotCircleIcon(size: 38),
                  onTap: () => _selectTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
