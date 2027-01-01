import 'package:flutter/material.dart';

import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';
import 'main_shell.dart';

class AcledaLoginScreen extends StatefulWidget {
  const AcledaLoginScreen({super.key});

  @override
  State<AcledaLoginScreen> createState() => _AcledaLoginScreenState();
}

class _AcledaLoginScreenState extends State<AcledaLoginScreen> {
  bool _usePinMode = true;
  String _pin = '';
  String? _error;

  final _phoneCtrl = TextEditingController(text: '+855 12 889 456');
  final _passCtrl = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  void _enterMain() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AcledaMainShell()),
    );
  }

  void _tapDigit(String d) {
    if (_pin.length >= 6) return;
    setState(() {
      _error = null;
      _pin += d;
    });
    if (_pin.length == 6) {
      final ok = AcledaScope.read(context).loginWithPin(_pin);
      if (ok) {
        _enterMain();
      } else {
        setState(() {
          _error = 'Incorrect PIN. Demo PIN is ${AcledaScope.read(context).pinCode}';
          _pin = '';
        });
      }
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() => _pin = _pin.substring(0, _pin.length - 1));
  }

  void _submitCredentials() {
    final err = AcledaScope.read(context).loginWithCredentials(
      _phoneCtrl.text,
      _passCtrl.text,
    );
    if (err != null) {
      setState(() => _error = err);
      return;
    }
    _enterMain();
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);

    final content = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              children: [
                const AcledaLogo(scale: 1.2),
                const SizedBox(height: 22),
                CustomerAvatar(
                  name: app.userName,
                  radius: 38,
                  assetPath: app.avatarEmotion.assetPath,
                ),
                const SizedBox(height: 12),
                Text(
                  'Welcome back, ${app.userName}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                    const SizedBox(height: 4),
                    Text(
                      _usePinMode
                          ? 'Enter 6-digit PIN (Demo: ${app.pinCode})'
                          : 'Sign in with Phone & Password',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: true, label: Text('PIN Pad')),
                        ButtonSegment(value: false, label: Text('Password')),
                      ],
                      selected: {_usePinMode},
                      onSelectionChanged: (s) => setState(() {
                        _usePinMode = s.first;
                        _error = null;
                      }),
                    ),
                    const SizedBox(height: 22),
                    if (_error != null) ...[
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AcledaColors.khqrRed, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 12),
                    ],
                    if (_usePinMode) ...[
                      // 6 PIN dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(6, (i) {
                          final filled = i < _pin.length;
                          return Container(
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            width: 15,
                            height: 15,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: filled ? AcledaColors.gold : Colors.transparent,
                              border: Border.all(
                                color: filled ? AcledaColors.gold : Colors.white54,
                                width: 1.8,
                              ),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 24),
                      // Numeric keypad
                      for (final row in const [
                        ['1', '2', '3'],
                        ['4', '5', '6'],
                        ['7', '8', '9'],
                      ])
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: row.map((d) => _PinKey(label: d, onTap: () => _tapDigit(d))).toList(),
                          ),
                        ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _PinIconKey(
                            icon: Icons.fingerprint_rounded,
                            tooltip: 'Biometric Login',
                            onTap: () {
                              AcledaScope.read(context).quickDemoLogin();
                              _enterMain();
                            },
                          ),
                          _PinKey(label: '0', onTap: () => _tapDigit('0')),
                          _PinIconKey(
                            icon: Icons.backspace_outlined,
                            tooltip: 'Backspace',
                            onTap: _backspace,
                          ),
                        ],
                      ),
                    ] else ...[
                      TextField(
                        controller: _phoneCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(
                          labelText: 'Phone or Username',
                          prefixIcon: Icon(Icons.person_outline, color: Colors.white70),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _passCtrl,
                        obscureText: _obscure,
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          labelText: 'Password',
                          prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
                          suffixIcon: IconButton(
                            onPressed: () => setState(() => _obscure = !_obscure),
                            icon: Icon(
                              _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: _submitCredentials,
                          child: const Text('Sign In'),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    TextButton.icon(
                      onPressed: () {
                        AcledaScope.read(context).quickDemoLogin();
                        _enterMain();
                      },
                      icon: const Icon(Icons.flash_on_rounded, color: AcledaColors.gold),
                      label: const Text(
                        'Quick Demo Access',
                        style: TextStyle(color: AcledaColors.gold, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

    return Scaffold(
      body: app.useSkyTheme
          ? AcledaSkyBackdrop(
              darkened: true,
              animated: app.ambientMotion,
              child: content,
            )
          : AcledaBackdrop(child: content),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 68,
          height: 68,
          child: Center(
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PinIconKey extends StatelessWidget {
  const _PinIconKey({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onTap,
      iconSize: 28,
      color: AcledaColors.gold,
      style: IconButton.styleFrom(fixedSize: const Size(68, 68)),
      icon: Icon(icon),
    );
  }
}
