import 'package:flutter/material.dart';
import 'package:flutter_application_1/basic_mobile/lib/app_info.dart';

/// A single entry in the main menu.
class MainMenuItem {
  final String title;
  final String subtitle;
  final IconData icon;

  const MainMenuItem(this.title, this.icon, this.subtitle);
}

class _MenuSection {
  final String header;
  final List<MainMenuItem> items;
  const _MenuSection(this.header, this.items);
}

/// Side drawer main menu (opened from the hamburger icon on the home screen).
class MainMenuDrawer extends StatefulWidget {
  const MainMenuDrawer({super.key, required this.onItemSelected});

  /// Called after the drawer closes, with the menu item the user tapped.
  final void Function(MainMenuItem item) onItemSelected;

  static const Color navyDark = Color(0xFF1E3A63);
  static const Color navyDeep = Color(0xFF132644);
  static const Color goldAccent = Color(0xFFE5B128);

  @override
  State<MainMenuDrawer> createState() => _MainMenuDrawerState();
}

class _MainMenuDrawerState extends State<MainMenuDrawer> {
  bool _isKhmer = false;
  bool _notificationsOn = true;

  static const List<_MenuSection> _sections = [
    _MenuSection("MY BANKING", [
      MainMenuItem("Accounts", Icons.account_balance_wallet_outlined,
          "Check balances, account numbers, and statements."),
      MainMenuItem("Transaction History", Icons.history,
          "Review your recent transfers, payments, and deposits."),
      MainMenuItem("Transfers", Icons.swap_horiz,
          "Transfer funds between accounts or to other banks."),
      MainMenuItem("Favorites", Icons.favorite_border,
          "Save recipient information for quick transaction."),
    ]),
    _MenuSection("SERVICES", [
      MainMenuItem("Exchange Rates", Icons.currency_exchange,
          "Today's USD / KHR / THB exchange rates."),
      MainMenuItem("Branch & ATM Locator", Icons.location_on_outlined,
          "Find the nearest ACLEDA branch or ATM."),
      MainMenuItem("Promotions", Icons.campaign_outlined,
          "More discounts & special offer from ACLEDA's partners."),
    ]),
    _MenuSection("SETTINGS", [
      MainMenuItem("Security & PIN", Icons.lock_outline,
          "Change your PIN, password, and biometric login."),
      MainMenuItem("Profile", Icons.person_outline,
          "Update your personal information and contact details."),
    ]),
    _MenuSection("SUPPORT", [
      MainMenuItem("Help & FAQ", Icons.help_outline,
          "Answers to common questions about mobile banking."),
      MainMenuItem("Contact Us", Icons.support_agent,
          "Call center 023 994 444 / 015 999 233 (24/7)."),
      MainMenuItem("About", Icons.info_outline,
          "${AppInfo.name} • Version ${AppInfo.version}"),
    ]),
  ];

  void _select(MainMenuItem item) {
    Navigator.pop(context); // close the drawer first
    widget.onItemSelected(item);
  }

  Future<void> _confirmLogout() async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final bool? ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text("Log out"),
        content: const Text("Are you sure you want to log out?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cancel"),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Log out"),
          ),
        ],
      ),
    );
    if (ok == true) {
      navigator.pop(); // close drawer
      messenger.showSnackBar(
        const SnackBar(content: Text("You have been logged out.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: Colors.white,
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              physics: const BouncingScrollPhysics(),
              children: [
                for (final section in _sections) ...[
                  _buildSectionHeader(section.header),
                  for (final item in section.items) _buildTile(item),
                  if (section.header == "SETTINGS") ..._buildSettingToggles(),
                  const Divider(indent: 16, endIndent: 16),
                ],
                _buildLogoutTile(),
              ],
            ),
          ),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        20,
        MediaQuery.of(context).padding.top + 20,
        20,
        20,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [MainMenuDrawer.navyDeep, MainMenuDrawer.navyDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(2),
                decoration: const BoxDecoration(
                  color: MainMenuDrawer.goldAccent,
                  shape: BoxShape.circle,
                ),
                child: const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white,
                  child: Icon(Icons.person,
                      size: 36, color: MainMenuDrawer.navyDark),
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white70),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            _isKhmer ? "សួស្តី, អតិថិជន" : "Hello, Customer",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            "Savings USD •• 4821",
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _select(const MainMenuItem(
              "Profile",
              Icons.person_outline,
              "Update your personal information and contact details.",
            )),
            style: OutlinedButton.styleFrom(
              foregroundColor: MainMenuDrawer.goldAccent,
              side: const BorderSide(color: MainMenuDrawer.goldAccent),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              visualDensity: VisualDensity.compact,
            ),
            icon: const Icon(Icons.badge_outlined, size: 18),
            label: const Text("View Profile"),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
      child: Text(
        text,
        style: TextStyle(
          color: Colors.grey[600],
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildTile(MainMenuItem item) {
    return ListTile(
      dense: true,
      leading: Icon(item.icon, color: MainMenuDrawer.navyDark),
      title: Text(
        item.title,
        style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: () => _select(item),
    );
  }

  List<Widget> _buildSettingToggles() {
    return [
      ListTile(
        dense: true,
        leading: const Icon(Icons.language, color: MainMenuDrawer.navyDark),
        title: const Text(
          "Language",
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
        ),
        trailing: SegmentedButton<bool>(
          showSelectedIcon: false,
          style: const ButtonStyle(visualDensity: VisualDensity.compact),
          segments: const [
            ButtonSegment(value: false, label: Text("EN")),
            ButtonSegment(value: true, label: Text("ខ្មែរ")),
          ],
          selected: {_isKhmer},
          onSelectionChanged: (s) => setState(() => _isKhmer = s.first),
        ),
      ),
      SwitchListTile(
        dense: true,
        secondary: const Icon(Icons.notifications_none,
            color: MainMenuDrawer.navyDark),
        title: const Text(
          "Notifications",
          style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w500),
        ),
        activeColor: MainMenuDrawer.navyDark,
        value: _notificationsOn,
        onChanged: (v) => setState(() => _notificationsOn = v),
      ),
    ];
  }

  Widget _buildLogoutTile() {
    return ListTile(
      leading: const Icon(Icons.logout, color: Colors.red),
      title: const Text(
        "Log out",
        style: TextStyle(color: Colors.red, fontWeight: FontWeight.w600),
      ),
      onTap: _confirmLogout,
    );
  }

  Widget _buildFooter() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          AppInfo.fullVersion,
          style: TextStyle(color: Colors.grey[500], fontSize: 12),
        ),
      ),
    );
  }
}
