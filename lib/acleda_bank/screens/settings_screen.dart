import 'package:flutter/material.dart';

import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';
import 'profile_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _changePinDialog(BuildContext context, AcledaController app) async {
    final pinCtrl = TextEditingController();
    final newPin = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Change 6-Digit PIN'),
        content: TextField(
          controller: pinCtrl,
          autofocus: true,
          maxLength: 6,
          obscureText: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'New 6-digit PIN',
            hintText: '123456',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 40)),
            onPressed: () => Navigator.pop(ctx, pinCtrl.text.trim()),
            child: const Text('Update'),
          ),
        ],
      ),
    );
    pinCtrl.dispose();
    if (newPin != null && newPin.length == 6 && context.mounted) {
      app.updatePin(newPin);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Security PIN updated.')),
      );
    } else if (newPin != null && newPin.isNotEmpty && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('PIN must be exactly 6 digits.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: Text(app.isKhmer ? 'ការកំណត់' : 'Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SettingsLabel('APPEARANCE'),
          GlassCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                        color: AcledaColors.gold),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          Text('Switch between ACLEDA Midnight Dark and Classic Light',
                              style: TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<ThemeMode>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                    ],
                    selected: {app.themeMode},
                    onSelectionChanged: (s) => app.setThemeMode(s.first),
                  ),
                ),
                const Divider(height: 26),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(
                    Icons.wb_twilight_rounded,
                    color: AcledaColors.skySunsetPeach,
                  ),
                  title: const Text('Sky Super-App Theme',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Cloudscape wallpaper & frosted glass ring'),
                  value: app.useSkyTheme,
                  onChanged: app.setUseSkyTheme,
                ),
                const Divider(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  secondary: const Icon(
                    Icons.auto_awesome_rounded,
                    color: AcledaColors.aiCyan,
                  ),
                  title: const Text('Animated Sky & Avatar',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: const Text('Drifting clouds, sparkles & live character motion'),
                  value: app.ambientMotion,
                  onChanged: app.setAmbientMotion,
                ),
                const Divider(height: 18),
                const Text('Picture-Man Emotion',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<AvatarEmotion>(
                    showSelectedIcon: false,
                    segments: AvatarEmotion.values
                        .map((e) => ButtonSegment(
                              value: e,
                              label: Text(
                                e.label,
                                style: const TextStyle(fontSize: 12),
                              ),
                            ))
                        .toList(),
                    selected: {app.avatarEmotion},
                    onSelectionChanged: (s) => app.setAvatarEmotion(s.first),
                  ),
                ),
                const Divider(height: 20),
                Row(
                  children: [
                    const Icon(Icons.language_rounded, color: AcledaColors.usdBlue),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text('Language', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      style: const ButtonStyle(visualDensity: VisualDensity.compact),
                      segments: const [
                        ButtonSegment(value: false, label: Text('EN')),
                        ButtonSegment(value: true, label: Text('ខ្មែរ')),
                      ],
                      selected: {app.isKhmer},
                      onSelectionChanged: (s) => app.setKhmer(s.first),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SettingsLabel('PRIVACY & SECURITY'),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.visibility_off_outlined),
                  title: const Text('Hide Account Balances'),
                  subtitle: const Text('Mask USD and KHR totals on Home'),
                  value: app.hideBalances,
                  onChanged: (_) => app.toggleHideBalances(),
                ),
                const Divider(height: 1, indent: 56),
                SwitchListTile(
                  secondary: const Icon(Icons.fingerprint_rounded),
                  title: const Text('Biometric / Face ID Login'),
                  subtitle: const Text('Allow instant unlock on supported devices'),
                  value: app.biometricEnabled,
                  onChanged: app.setBiometricEnabled,
                ),
                const Divider(height: 1, indent: 56),
                ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: const Text('Change 6-Digit PIN'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _changePinDialog(context, app),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const _SettingsLabel('ALERTS & INFO'),
          GlassCard(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_none_rounded),
                  title: const Text('Transaction Notifications'),
                  subtitle: const Text('Instant alerts for transfers and QR payments'),
                  value: app.notificationsEnabled,
                  onChanged: app.setNotificationsEnabled,
                ),
                const Divider(height: 1, indent: 56),
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text('App Version'),
                  trailing: Text('1.1.0 (2)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 50),
              foregroundColor: AcledaColors.khqrRed,
              side: BorderSide(color: AcledaColors.khqrRed.withValues(alpha: 0.6)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => confirmAcledaLogout(context),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Log Out'),
          ),
        ],
      ),
    );
  }
}

class _SettingsLabel extends StatelessWidget {
  const _SettingsLabel(this.text);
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
          letterSpacing: 1.1,
          color: isDark ? Colors.white60 : Colors.grey[600],
        ),
      ),
    );
  }
}
