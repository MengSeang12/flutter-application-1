import 'package:flutter/material.dart';

import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';
import 'banking_actions_screens.dart';
import 'profile_screen.dart';
import 'services_screens.dart';
import 'settings_screen.dart';

class AcledaMenuTab extends StatefulWidget {
  const AcledaMenuTab({super.key});

  @override
  State<AcledaMenuTab> createState() => _AcledaMenuTabState();
}

class _AcledaMenuTabState extends State<AcledaMenuTab> {
  final _promptCtrl = TextEditingController();
  String? _aiReply;

  @override
  void dispose() {
    _promptCtrl.dispose();
    super.dispose();
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _askAssistant(AcledaController app, [String? preset]) {
    final query = (preset ?? _promptCtrl.text).trim();
    if (preset != null) {
      _promptCtrl.text = preset;
    }
    setState(() {
      _aiReply = app.answerAssistantQuery(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final khmer = app.isKhmer;

    return Scaffold(
      appBar: AppBar(
        title: Text(khmer ? 'ម៉ឺនុយ និងជំនួយការ AI' : 'AI Assistant & Menu'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            onPressed: () => _push(context, const SettingsScreen()),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 114),
        children: [
          // Interactive ACLEDA AI Assistant Card (triggered by the bottom-right AI robot)
          GlassCard(
            padding: const EdgeInsets.all(16),
            borderColor: AcledaColors.aiCyan,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(
                      radius: 22,
                      backgroundColor: Color(0xFF0A1426),
                      child: AiBotCircleIcon(size: 32),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ACLEDA Smart Assistant',
                            style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800),
                          ),
                          Text(
                            'Ask about balances, KHQR, transfers or rates',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white70 : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final chip in const [
                      'My balances',
                      'USD/KHR rate',
                      'Toanchet services',
                    ])
                      ActionChip(
                        label: Text(chip, style: const TextStyle(fontSize: 12)),
                        onPressed: () => _askAssistant(app, chip),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promptCtrl,
                        onSubmitted: (_) => _askAssistant(app),
                        decoration: const InputDecoration(
                          hintText: 'Ask ACLEDA AI...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () => _askAssistant(app),
                      icon: const Icon(Icons.send_rounded, size: 19),
                    ),
                  ],
                ),
                if (_aiReply != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AcledaColors.aiCyan.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AcledaColors.aiCyan.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Text(
                      _aiReply!,
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          GlassCard(
            onTap: () => _push(context, const ProfileScreen()),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CustomerAvatar(
                  name: app.userName,
                  radius: 26,
                  assetPath: app.avatarEmotion.assetPath,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.fullName,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'CIF ${app.cifNumber} • ${app.phoneNumber}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _MenuHeader('BANKING'),
          GlassCard(
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'My Accounts',
                  onTap: () => _push(context, const AccountsScreen()),
                ),
                const Divider(height: 1, indent: 54),
                _MenuRow(
                  icon: Icons.history_rounded,
                  title: 'Transaction History',
                  onTap: () => _push(context, const TransactionHistoryScreen()),
                ),
                const Divider(height: 1, indent: 54),
                _MenuRow(
                  icon: Icons.qr_code_2_rounded,
                  title: 'My KHQR',
                  onTap: () => _push(context, const MyKhqrScreen()),
                ),
                const Divider(height: 1, indent: 54),
                _MenuRow(
                  icon: Icons.currency_exchange_rounded,
                  title: 'Exchange Rate & Converter',
                  onTap: () => _push(context, const ExchangeRateScreen()),
                ),
                const Divider(height: 1, indent: 54),
                _MenuRow(
                  icon: Icons.storefront_outlined,
                  title: 'Toanchet & Cambodia Market',
                  onTap: () => _push(context, const ToanchetHubScreen()),
                ),
                const Divider(height: 1, indent: 54),
                _MenuRow(
                  icon: Icons.location_on_outlined,
                  title: 'Branch & ATM Locator',
                  onTap: () => _push(context, const LocatorScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _MenuHeader('APPEARANCE & SETTINGS'),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(
                    Icons.wb_twilight_rounded,
                    color: AcledaColors.skySunsetPeach,
                  ),
                  title: const Text('Sky Super-App Theme',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    app.useSkyTheme ? 'Cloudscape & Frosted Glass' : 'Classic Navy Backdrop',
                  ),
                  value: app.useSkyTheme,
                  onChanged: app.setUseSkyTheme,
                ),
                const Divider(height: 1, indent: 54),
                SwitchListTile(
                  secondary: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AcledaColors.aiCyan,
                  ),
                  title: const Text('Animated Sky & Avatar',
                      style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    app.ambientMotion
                        ? 'Live clouds, sparkles & motion'
                        : 'Static background',
                  ),
                  value: app.ambientMotion,
                  onChanged: app.setAmbientMotion,
                ),
                const Divider(height: 1, indent: 54),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Picture-Man Emotion',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: SegmentedButton<AvatarEmotion>(
                          showSelectedIcon: false,
                          segments: AvatarEmotion.values
                              .map((e) => ButtonSegment(
                                    value: e,
                                    label: Text(
                                      e.label,
                                      style: const TextStyle(fontSize: 11.5),
                                    ),
                                  ))
                              .toList(),
                          selected: {app.avatarEmotion},
                          onSelectionChanged: (s) => app.setAvatarEmotion(s.first),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, indent: 54),
                SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AcledaColors.gold,
                  ),
                  title: const Text('Dark Mode', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(isDark ? 'ACLEDA Midnight Navy' : 'Classic Light Theme'),
                  value: isDark,
                  onChanged: (dark) =>
                      app.setThemeMode(dark ? ThemeMode.dark : ThemeMode.light),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: const Text('Language', style: TextStyle(fontWeight: FontWeight.w600)),
                  trailing: SegmentedButton<bool>(
                    showSelectedIcon: false,
                    style: const ButtonStyle(visualDensity: VisualDensity.compact),
                    segments: const [
                      ButtonSegment(value: false, label: Text('EN')),
                      ButtonSegment(value: true, label: Text('ខ្មែរ')),
                    ],
                    selected: {app.isKhmer},
                    onSelectionChanged: (s) => app.setKhmer(s.first),
                  ),
                ),
                const Divider(height: 1, indent: 54),
                _MenuRow(
                  icon: Icons.settings_outlined,
                  title: 'All Settings & Security',
                  onTap: () => _push(context, const SettingsScreen()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const _MenuHeader('SUPPORT'),
          GlassCard(
            child: Column(
              children: [
                _MenuRow(
                  icon: Icons.support_agent_rounded,
                  title: '24/7 Call Center & FAQ',
                  onTap: () => _push(context, const SupportScreen()),
                ),
                const Divider(height: 1, indent: 54),
                ListTile(
                  leading: const Icon(Icons.logout_rounded, color: AcledaColors.khqrRed),
                  title: const Text(
                    'Lock App / Log Out',
                    style: TextStyle(
                      color: AcledaColors.khqrRed,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onTap: () => confirmAcledaLogout(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'ACLEDA Mobile • Version 1.1.0 (2)',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white54 : Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuHeader extends StatelessWidget {
  const _MenuHeader(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.0,
          color: isDark ? Colors.white60 : Colors.grey[600],
        ),
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.title, required this.onTap});
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}
