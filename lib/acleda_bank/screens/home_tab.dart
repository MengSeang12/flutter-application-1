import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/banking_models.dart';
import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';
import '../widgets/acleda_painters.dart';
import 'banking_actions_screens.dart';
import 'notifications_tab.dart';
import 'profile_screen.dart';
import 'services_screens.dart';

class AcledaHomeTab extends StatefulWidget {
  const AcledaHomeTab({
    super.key,
    this.onOpenNotifications,
  });

  final VoidCallback? onOpenNotifications;

  @override
  State<AcledaHomeTab> createState() => _AcledaHomeTabState();
}

class _AcledaHomeTabState extends State<AcledaHomeTab> {
  // Default to page 1 (middle dot active) so the signature orbital hero
  // matches the reference screen immediately on launch, while swiping left
  // reveals Balances & Transactions (page 0) and right reveals Services (page 2).
  late final PageController _pageController = PageController(initialPage: 1);
  int _currentPage = 1;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _jumpToPage(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final khmer = app.isKhmer;
    final unread = app.unreadNotificationCount;

    final body = SafeArea(
      bottom: false,
      child: Column(
        children: [
          // 1. Minimal Super-App Header (Circular Badge + Greeting/Name + Bell + KHQR)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _push(context, const ProfileScreen()),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const AcledaCircleBadgeLogo(size: 42),
                          const SizedBox(width: 11),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  app.greetingForNow(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: AcledaColors.skyWarmGold,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x88000000),
                                        blurRadius: 6,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  app.userName.toUpperCase(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                    height: 1.15,
                                    shadows: [
                                      Shadow(
                                        color: Color(0x99000000),
                                        blurRadius: 8,
                                        offset: Offset(0, 1),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Tooltip(
                  message: khmer ? 'ការជូនដំណឹង' : 'Notifications',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: widget.onOpenNotifications ??
                        () => _push(context, const AcledaNotificationsTab()),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(
                            Icons.notifications_none_rounded,
                            color: Colors.white,
                            size: 27,
                          ),
                          if (unread > 0)
                            Positioned(
                              top: 1,
                              right: 2,
                              child: Container(
                                width: 8.5,
                                height: 8.5,
                                decoration: BoxDecoration(
                                  color: AcledaColors.khqrRed,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.85),
                                    width: 1,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                KhqrHeaderBadge(
                  onTap: () => _push(context, const MyKhqrScreen()),
                ),
              ],
            ),
          ),

          // 2. Swipeable 3-Page Super-App Canvas
          Expanded(
            child: PageView(
              controller: _pageController,
              onPageChanged: (i) => setState(() => _currentPage = i),
              children: [
                _BalancesAndActivityPage(onPush: (page) => _push(context, page)),
                _OrbitalHeroPage(onPush: (page) => _push(context, page)),
                _ExploreServicesPage(onPush: (page) => _push(context, page)),
              ],
            ),
          ),

          // 3. Frosted Pagination Indicator Pill (sitting cleanly above floating dock)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FrostedGlassPill(
              borderRadius: 20,
              tintAlpha: 0.16,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(3, (i) {
                  final active = _currentPage == i;
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _jumpToPage(i),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        width: active ? 7.5 : 5.5,
                        height: active ? 7.5 : 5.5,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: active
                              ? Colors.white
                              : Colors.white.withValues(alpha: 0.44),
                          boxShadow: active
                              ? [
                                  BoxShadow(
                                    color: Colors.white.withValues(alpha: 0.55),
                                    blurRadius: 6,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),

          // Reserve vertical clearance for the transparent floating bottom dock
          const SizedBox(height: 92),
        ],
      ),
    );

    if (app.useSkyTheme) {
      return AcledaSkyBackdrop(
        animated: app.ambientMotion,
        child: body,
      );
    }
    return AcledaBackdrop(child: body);
  }
}

/// Center Page (index 1): Iconic animated orbital glass menu around the picture-man.
class _OrbitalHeroPage extends StatefulWidget {
  const _OrbitalHeroPage({required this.onPush});

  final void Function(Widget page) onPush;

  @override
  State<_OrbitalHeroPage> createState() => _OrbitalHeroPageState();
}

class _OrbitalHeroPageState extends State<_OrbitalHeroPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  bool _showMoodBadge = false;
  Timer? _badgeTimer;

  @override
  void initState() {
    super.initState();
    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  void _syncTicker() {
    final allowMotion = AcledaScope.read(context).ambientMotion &&
        !MediaQuery.disableAnimationsOf(context);
    if (allowMotion) {
      if (!_floatCtrl.isAnimating) {
        _floatCtrl.repeat();
      }
    } else {
      _floatCtrl.stop();
    }
  }

  @override
  void dispose() {
    _badgeTimer?.cancel();
    _floatCtrl.dispose();
    super.dispose();
  }

  void _cycleEmotion(AcledaController app) {
    app.cycleAvatarEmotion();
    _badgeTimer?.cancel();
    setState(() => _showMoodBadge = true);
    _badgeTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) {
        setState(() => _showMoodBadge = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final khmer = app.isKhmer;
    final allowMotion =
        app.ambientMotion && !MediaQuery.disableAnimationsOf(context);
    if (allowMotion && !_floatCtrl.isAnimating) {
      _floatCtrl.repeat();
    } else if (!allowMotion && _floatCtrl.isAnimating) {
      _floatCtrl.stop();
    }

    final nodes = [
      (
        angle: -math.pi / 2, // 12 o'clock
        label: khmer ? 'បញ្ចូលលុយ' : 'Mobile Top-up',
        icon: const _MobileTopUpGlyph(size: 30),
        darkTint: false,
        page: const MobileTopUpScreen(),
      ),
      (
        angle: -math.pi / 6, // 2 o'clock
        label: khmer ? 'គណនី' : 'Account',
        icon: const Icon(
          Icons.account_balance_wallet_outlined,
          color: Colors.white,
          size: 30,
        ),
        darkTint: false,
        page: const AccountsScreen(),
      ),
      (
        angle: math.pi / 6, // 4 o'clock
        label: khmer ? 'ទាន់ចិត្ត' : 'Toanchet',
        icon: const OrbitalToanchetIcon(size: 31),
        darkTint: false,
        page: const ToanchetHubScreen(),
      ),
      (
        angle: math.pi / 2, // 6 o'clock
        label: khmer ? 'ការទូទាត់' : 'Payment',
        icon: const _PaymentScrollGlyph(size: 29),
        darkTint: true,
        page: const PaymentsScreen(),
      ),
      (
        angle: 5 * math.pi / 6, // 8 o'clock
        label: khmer ? 'ទូទាត់មកខ្ញុំ' : 'Pay-Me',
        icon: const OrbitalPayMeIcon(size: 30),
        darkTint: true,
        page: const PayMeScreen(),
      ),
      (
        angle: -5 * math.pi / 6, // 10 o'clock
        label: khmer ? 'ផ្ទេរប្រាក់' : 'Transfer',
        icon: const OrbitalTransferIcon(size: 30),
        darkTint: false,
        page: const TransfersScreen(),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        final centerX = w / 2;
        final centerY = h * 0.49;

        final orbitRadius = math.min(w * 0.34, h * 0.31).clamp(96.0, 148.0);
        final avatarSize = (orbitRadius * 0.84).clamp(84.0, 118.0);
        final buttonSize = (orbitRadius * 0.50).clamp(54.0, 70.0);
        final nodeBoxWidth = buttonSize + 28;

        return AnimatedBuilder(
          animation: _floatCtrl,
          builder: (context, _) {
            final phase = allowMotion ? _floatCtrl.value * 2 * math.pi : 0.0;

            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Subtle luminous halo arc connecting the orbital constellation
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _OrbitalHaloPainter(
                        center: Offset(centerX, centerY),
                        radius: orbitRadius,
                      ),
                    ),
                  ),
                ),

                // Center Expressive Picture-Man inside Animated Frosted Glass Ring
                Positioned(
                  left: centerX - avatarSize / 2,
                  top: centerY - avatarSize / 2,
                  child: CenterOrbitalAvatarRing(
                    size: avatarSize,
                    emotion: app.avatarEmotion,
                    animated: app.ambientMotion,
                    onTap: () => _cycleEmotion(app),
                    onLongPress: () => widget.onPush(const ProfileScreen()),
                  ),
                ),

                // Transient mood pill when tapping the picture man
                Positioned(
                  left: centerX - 66,
                  top: centerY + avatarSize / 2 + 4,
                  width: 132,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: _showMoodBadge ? 1.0 : 0.0,
                      duration: const Duration(milliseconds: 220),
                      child: Center(
                        child: FrostedGlassPill(
                          borderRadius: 16,
                          tintAlpha: 0.28,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            app.avatarEmotion.label,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // 6 Orbital Glass Action Nodes with subtle staggered float
                for (var i = 0; i < nodes.length; i++)
                  Positioned(
                    left: centerX +
                        orbitRadius * math.cos(nodes[i].angle) -
                        nodeBoxWidth / 2,
                    top: centerY +
                        orbitRadius * math.sin(nodes[i].angle) -
                        buttonSize / 2 +
                        (allowMotion
                            ? math.sin(phase + i * (math.pi / 3)) * 2.8
                            : 0.0),
                    child: FrostedGlassCircleButton(
                      size: buttonSize,
                      label: nodes[i].label,
                      darkTint: nodes[i].darkTint,
                      icon: nodes[i].icon,
                      onTap: () => widget.onPush(nodes[i].page),
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _OrbitalHaloPainter extends CustomPainter {
  const _OrbitalHaloPainter({required this.center, required this.radius});
  final Offset center;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..shader = SweepGradient(
        colors: [
          Colors.white.withValues(alpha: 0.04),
          Colors.white.withValues(alpha: 0.22),
          Colors.white.withValues(alpha: 0.06),
          Colors.white.withValues(alpha: 0.20),
          Colors.white.withValues(alpha: 0.04),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawCircle(center, radius, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _OrbitalHaloPainter oldDelegate) =>
      oldDelegate.center != center || oldDelegate.radius != radius;
}

class _MobileTopUpGlyph extends StatelessWidget {
  const _MobileTopUpGlyph({this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _MobileTopUpPainter()),
    );
  }
}

class _MobileTopUpPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Phone outline
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w / 2, h / 2), width: w * 0.56, height: h * 0.80),
        Radius.circular(w * 0.11),
      ),
      stroke,
    );

    // Top speaker notch
    canvas.drawLine(
      Offset(w * 0.43, h * 0.19),
      Offset(w * 0.57, h * 0.19),
      stroke,
    );

    // Downward arrow inside screen
    canvas.drawLine(Offset(w * 0.50, h * 0.34), Offset(w * 0.50, h * 0.64), stroke);
    final arrowHead = Path()
      ..moveTo(w * 0.38, h * 0.54)
      ..lineTo(w * 0.50, h * 0.66)
      ..lineTo(w * 0.62, h * 0.54);
    canvas.drawPath(arrowHead, stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PaymentScrollGlyph extends StatelessWidget {
  const _PaymentScrollGlyph({this.size = 29});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PaymentScrollPainter()),
    );
  }
}

class _PaymentScrollPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.078
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Main document body
    final body = Path()
      ..moveTo(w * 0.24, h * 0.16)
      ..lineTo(w * 0.78, h * 0.16)
      ..lineTo(w * 0.78, h * 0.70)
      ..arcToPoint(
        Offset(w * 0.66, h * 0.84),
        radius: Radius.circular(w * 0.14),
        clockwise: true,
      )
      ..lineTo(w * 0.24, h * 0.84)
      ..arcToPoint(
        Offset(w * 0.14, h * 0.72),
        radius: Radius.circular(w * 0.10),
        clockwise: true,
      )
      ..lineTo(w * 0.14, h * 0.62)
      ..lineTo(w * 0.24, h * 0.62)
      ..close();
    canvas.drawPath(body, stroke);

    // Content lines
    canvas.drawLine(Offset(w * 0.36, h * 0.34), Offset(w * 0.64, h * 0.34), stroke);
    canvas.drawLine(Offset(w * 0.36, h * 0.50), Offset(w * 0.64, h * 0.50), stroke);
    canvas.drawLine(Offset(w * 0.36, h * 0.66), Offset(w * 0.54, h * 0.66), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Left Page (index 0): Balances, Accounts, Quick Dock & Recent Transactions.
class _BalancesAndActivityPage extends StatelessWidget {
  const _BalancesAndActivityPage({required this.onPush});
  final void Function(Widget page) onPush;

  @override
  Widget build(BuildContext context) {
    final app = AcledaScope.of(context);
    final khmer = app.isKhmer;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      children: [
        // Total Balances Card
        FrostedGlassPill(
          borderRadius: 24,
          tintAlpha: 0.22,
          padding: EdgeInsets.zero,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              InkWell(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                onTap: () => onPush(const AccountsScreen()),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          AccountsGaugeRing(
                            label: khmer ? 'គណនី' : 'Accounts',
                            size: 56,
                            onTap: () => onPush(const AccountsScreen()),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  khmer ? 'សមតុល្យសរុប' : 'Total Balances',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  '${app.accounts.length} active accounts',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.78),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: app.hideBalances ? 'Show balances' : 'Hide balances',
                            onPressed: app.toggleHideBalances,
                            icon: Icon(
                              app.hideBalances
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: Colors.white,
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0A162F).withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                const Text(
                                  '\$',
                                  style: TextStyle(
                                    color: AcledaColors.usdBlue,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'USD',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.75),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      app.hideBalances
                                          ? '••,•••.••'
                                          : formatUsdNumber(app.totalUsdBalance),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Divider(height: 16, color: Colors.white.withValues(alpha: 0.14)),
                            Row(
                              children: [
                                const Text(
                                  '៛',
                                  style: TextStyle(
                                    color: AcledaColors.gold,
                                    fontSize: 19,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'KHR',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.75),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      app.hideBalances
                                          ? '•••,•••,•••'
                                          : formatKhrNumber(app.totalKhrBalance),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF0A162F).withValues(alpha: 0.35),
                  border: Border(top: BorderSide(color: Colors.white.withValues(alpha: 0.16))),
                ),
                child: Row(
                  children: [
                    _QuickGlassAction(
                      icon: Icons.qr_code_scanner_rounded,
                      label: khmer ? 'ស្កេន QR' : 'Scan QR',
                      onTap: () => onPush(const ScanQrScreen()),
                    ),
                    _QuickGlassAction(
                      icon: Icons.swap_horiz_rounded,
                      label: khmer ? 'ផ្ទេរប្រាក់' : 'Transfers',
                      onTap: () => onPush(const TransfersScreen()),
                    ),
                    _QuickGlassAction(
                      icon: Icons.payments_outlined,
                      label: khmer ? 'ដកប្រាក់រហ័ស' : 'Quick Cash',
                      onTap: () => onPush(const QuickCashScreen()),
                    ),
                    _QuickGlassAction(
                      icon: Icons.trending_up_rounded,
                      label: khmer ? 'ប្រាក់បញ្ញើ' : 'Deposits',
                      onTap: () => onPush(const DepositsScreen()),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        // Wealth & Loans Row
        Row(
          children: [
            Expanded(
              child: _GlassActionCard(
                icon: Icons.show_chart_rounded,
                title: khmer ? 'ប្រាក់បញ្ញើ' : 'Deposits',
                subtitle: 'Up to 5.50% p.a.',
                onTap: () => onPush(const DepositsScreen()),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _GlassActionCard(
                icon: Icons.volunteer_activism_outlined,
                title: khmer ? 'ឥណទាន' : 'Loans',
                subtitle: 'EMI calculator',
                onTap: () => onPush(const LoansScreen()),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Recent Transactions Glass Panel
        FrostedGlassPill(
          borderRadius: 22,
          tintAlpha: 0.22,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      khmer ? 'ប្រតិបត្តិការថ្មីៗ' : 'Recent Transactions',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => onPush(const TransactionHistoryScreen()),
                    child: Text(
                      khmer ? 'មើលទាំងអស់' : 'See all',
                      style: const TextStyle(color: AcledaColors.goldBright),
                    ),
                  ),
                ],
              ),
              for (var i = 0; i < app.transactions.take(4).length; i++) ...[
                if (i > 0) Divider(height: 1, color: Colors.white.withValues(alpha: 0.14)),
                _SkyTxnRow(txn: app.transactions[i]),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Right Page (index 2): Toanchet & Explore Super-App Services.
class _ExploreServicesPage extends StatelessWidget {
  const _ExploreServicesPage({required this.onPush});
  final void Function(Widget page) onPush;

  @override
  Widget build(BuildContext context) {
    final khmer = AcledaScope.of(context).isKhmer;

    final services = [
      (
        khmer ? 'ផ្សារកម្ពុជា' : 'Cambodia Market',
        'Local artisan goods & Toanchet Shop',
        Icons.storefront_rounded,
        const CambodiaMarketScreen(),
      ),
      (
        khmer ? 'អត្រាប្តូរប្រាក់' : 'Exchange Rate',
        'Live USD 4,010 ៛ • Currency converter',
        Icons.currency_exchange_rounded,
        const ExchangeRateScreen(),
      ),
      (
        'CSX Trade',
        'Cambodia Securities Exchange quotes',
        Icons.candlestick_chart_outlined,
        const CsxTradeScreen(),
      ),
      (
        khmer ? 'សេវាសាធារណៈ' : 'Public Services',
        'Tax, NSSF & Ministry fee payments',
        Icons.account_balance_outlined,
        const PublicServicesScreen(),
      ),
      (
        khmer ? 'ទីតាំង' : 'Branch & ATM Locator',
        'Nearby branches, 24/7 ATMs & VTMs',
        Icons.location_on_outlined,
        const LocatorScreen(),
      ),
      (
        khmer ? 'ជំនួយ ២៤/៧' : '24/7 Support',
        'Call center & instant banking FAQs',
        Icons.support_agent_rounded,
        const SupportScreen(),
      ),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
      children: [
        FrostedGlassPill(
          borderRadius: 22,
          tintAlpha: 0.24,
          padding: const EdgeInsets.all(16),
          child: InkWell(
            onTap: () => onPush(const ToanchetHubScreen()),
            child: const Row(
              children: [
                OrbitalToanchetIcon(size: 38),
                SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Toanchet Super App',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Tap to explore KHQR merchants, Cambodia Market & daily deals',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        for (final item in services) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _GlassActionCard(
              icon: item.$3,
              title: item.$1,
              subtitle: item.$2,
              onTap: () => onPush(item.$4),
            ),
          ),
        ],
      ],
    );
  }
}

class _QuickGlassAction extends StatelessWidget {
  const _QuickGlassAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: Colors.white, size: 21),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassActionCard extends StatelessWidget {
  const _GlassActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return FrostedGlassPill(
      borderRadius: 18,
      tintAlpha: 0.22,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.26)),
                ),
                child: Icon(icon, color: Colors.white, size: 21),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.76),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white70, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SkyTxnRow extends StatelessWidget {
  const _SkyTxnRow({required this.txn});
  final BankTransaction txn;

  @override
  Widget build(BuildContext context) {
    final sign = txn.isCredit ? '+' : '-';
    final amountColor = txn.isCredit ? const Color(0xFF6EE7B7) : Colors.white;

    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => showTransactionReceiptSheet(context, txn),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.white.withValues(alpha: 0.16),
              child: Icon(txn.icon, size: 17, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txn.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13.5,
                    ),
                  ),
                  Text(
                    '${txn.subtitle} • ${formatShortDateTime(txn.date)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: Colors.white.withValues(alpha: 0.74),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$sign${formatCurrency(txn.amount, txn.currency)}',
              style: TextStyle(
                color: amountColor,
                fontWeight: FontWeight.w800,
                fontSize: 13.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
