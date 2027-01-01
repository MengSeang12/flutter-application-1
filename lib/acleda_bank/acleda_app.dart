import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'screens/main_shell.dart';
import 'state/acleda_controller.dart';
import 'theme/acleda_theme.dart';

class AcledaBankApp extends StatefulWidget {
  const AcledaBankApp({super.key});

  @override
  State<AcledaBankApp> createState() => _AcledaBankAppState();
}

class _AcledaBankAppState extends State<AcledaBankApp> {
  final AcledaController _controller = AcledaController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AcledaScope(
      controller: _controller,
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => MaterialApp(
          title: 'ACLEDA Mobile',
          debugShowCheckedModeBanner: false,
          themeMode: _controller.themeMode,
          theme: AcledaTheme.light(),
          darkTheme: AcledaTheme.dark(),
          builder: (context, child) {
            if (child == null) return const SizedBox.shrink();
            return _ResponsivePhoneFrame(child: child);
          },
          home: const AcledaMainShell(),
        ),
      ),
    );
  }
}

/// On mobile screens, displays full-bleed. On wide desktop/browser screens,
/// centers the app inside a sleek mobile-proportioned viewport so cards and
/// grids never stretch across widescreen monitors.
class _ResponsivePhoneFrame extends StatelessWidget {
  const _ResponsivePhoneFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mq = MediaQuery.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 520) {
          return child;
        }

        const double phoneWidth = 412;
        final double phoneHeight = math.min(constraints.maxHeight - 32, 868);

        return ColoredBox(
          color: isDark ? const Color(0xFF020814) : const Color(0xFFDCE3F0),
          child: Center(
            child: Container(
              width: phoneWidth,
              height: phoneHeight,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(34),
                border: Border.all(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.14)
                      : const Color(0xFF9FB0CC),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.22),
                    blurRadius: 36,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: MediaQuery(
                  data: mq.copyWith(
                    size: Size(phoneWidth, phoneHeight),
                    padding: EdgeInsets.zero,
                    viewPadding: EdgeInsets.zero,
                  ),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
