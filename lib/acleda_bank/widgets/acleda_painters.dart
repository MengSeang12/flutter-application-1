import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';

import '../state/acleda_controller.dart';
import '../theme/acleda_theme.dart';

/// Full-bleed animated sunset cloudscape & carrot-biplane illustration
/// with drifting cloud wisps, pulsing golden sunbeams, and floating sparkles.
class AcledaSkyBackdrop extends StatefulWidget {
  const AcledaSkyBackdrop({
    super.key,
    required this.child,
    this.darkened = false,
    this.animated = true,
  });

  final Widget child;
  final bool darkened;
  final bool animated;

  @override
  State<AcledaSkyBackdrop> createState() => _AcledaSkyBackdropState();
}

class _AcledaSkyBackdropState extends State<AcledaSkyBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _skyCtrl;

  @override
  void initState() {
    super.initState();
    _skyCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant AcledaSkyBackdrop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated ||
        oldWidget.darkened != widget.darkened) {
      _syncTicker();
    }
  }

  void _syncTicker() {
    final allowMotion =
        widget.animated && !MediaQuery.disableAnimationsOf(context);
    if (allowMotion) {
      if (!_skyCtrl.isAnimating) {
        _skyCtrl.repeat();
      }
    } else {
      _skyCtrl.stop();
    }
  }

  @override
  void dispose() {
    _skyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allowMotion =
        widget.animated && !MediaQuery.disableAnimationsOf(context);

    return Stack(
      fit: StackFit.expand,
      children: [
        // Animated looping sky GIF (with static JPG fallback when motion is off)
        Image.asset(
          allowMotion
              ? 'assets/images/hero_sky_bg.gif'
              : 'assets/images/hero_sky_bg.jpg',
          fit: BoxFit.cover,
          alignment: const Alignment(0.0, 0.08),
          gaplessPlayback: true,
          errorBuilder: (_, __, ___) => Image.asset(
            'assets/images/hero_sky_bg.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0.0, 0.08),
            errorBuilder: (_, __, ___) => const CustomPaint(
              painter: _FallbackSkyPainter(),
            ),
          ),
        ),

        if (widget.darkened)
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: ColoredBox(
              color: const Color(0xFF0A1429).withValues(alpha: 0.62),
            ),
          )
        else ...[
          // Live drifting clouds, sun-ray shimmer, and sky sparkles
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _skyCtrl,
                builder: (context, _) => CustomPaint(
                  painter: _SkyAtmospherePainter(
                    progress: allowMotion ? _skyCtrl.value : 0.25,
                  ),
                ),
              ),
            ),
          ),
          // Gentle top vignette for crisp greeting & bell legibility
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 150,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x520B1325), Color(0x000B1325)],
                  ),
                ),
              ),
            ),
          ),
          // Gentle bottom scrim behind the floating glass dock
          const Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 150,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [Color(0x4A081022), Color(0x00081022)],
                  ),
                ),
              ),
            ),
          ),
        ],
        widget.child,
      ],
    );
  }
}

class _SkyAtmospherePainter extends CustomPainter {
  const _SkyAtmospherePainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress * 2 * math.pi;

    // 1. Pulsing golden sunset beams from upper-right
    final rayAlpha = 0.08 + 0.05 * math.sin(t * 2);
    final rayPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.centerLeft,
        colors: [
          const Color(0xFFFFDF9E).withValues(alpha: rayAlpha),
          const Color(0xFFFFD180).withValues(alpha: rayAlpha * 0.4),
          Colors.transparent,
        ],
      ).createShader(Rect.fromLTWH(size.width * 0.25, 0, size.width * 0.75, size.height * 0.65));

    final rayPath = Path()
      ..moveTo(size.width, 0)
      ..lineTo(size.width * 0.42, 0)
      ..lineTo(size.width * 0.14, size.height * 0.56)
      ..lineTo(size.width, size.height * 0.34)
      ..close();
    canvas.drawPath(rayPath, rayPaint);

    // 2. Drifting translucent cloud wisps across upper and lower sky
    final cloudConfigs = [
      (0.18, 0.22, 0.48, 0.10, 0.09),
      (0.65, 0.32, 0.42, 0.08, 0.07),
      (0.35, 0.78, 0.54, 0.11, 0.08),
    ];
    for (var i = 0; i < cloudConfigs.length; i++) {
      final cfg = cloudConfigs[i];
      final drift = ((progress + i * 0.33) % 1.0) * 1.4 - 0.2;
      final cx = size.width * drift;
      final cy = size.height * (cfg.$2 + 0.015 * math.sin(t + i));
      final rx = size.width * cfg.$3;
      final ry = size.height * cfg.$4;
      final rect = Rect.fromCenter(center: Offset(cx, cy), width: rx, height: ry);
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [
              Colors.white.withValues(alpha: cfg.$5),
              Colors.white.withValues(alpha: 0.0),
            ],
          ).createShader(rect),
      );
    }

    // 3. Floating golden & pearl sky sparkles drifting gently upward
    const sparkleCount = 18;
    for (var i = 0; i < sparkleCount; i++) {
      final seed = (i * 0.6180339887) % 1.0;
      final xRatio = (seed + 0.04 * math.sin(t + i * 1.7)) % 1.0;
      final yRatio = 1.0 - ((progress * (0.45 + (i % 3) * 0.18) + i * 0.13) % 1.0);
      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * 3 + i * 2.1));
      final pos = Offset(size.width * xRatio, size.height * yRatio);
      final radius = 1.4 + (i % 3) * 0.9;
      final color = i.isEven
          ? const Color(0xFFFFEAB6).withValues(alpha: 0.55 * twinkle)
          : Colors.white.withValues(alpha: 0.45 * twinkle);

      canvas.drawCircle(pos, radius, Paint()..color = color);

      if (i % 4 == 0) {
        final starSize = radius * 2.6;
        final starPaint = Paint()
          ..color = color
          ..strokeWidth = 1.1
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(pos.dx - starSize, pos.dy),
          Offset(pos.dx + starSize, pos.dy),
          starPaint,
        );
        canvas.drawLine(
          Offset(pos.dx, pos.dy - starSize),
          Offset(pos.dx, pos.dy + starSize),
          starPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SkyAtmospherePainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _FallbackSkyPainter extends CustomPainter {
  const _FallbackSkyPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF566B8B),
            Color(0xFFD5A68C),
            Color(0xFFE7B68A),
            Color(0xFF424E6C),
          ],
          stops: [0.0, 0.35, 0.68, 1.0],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Deep midnight navy background with subtle sweeping curved blue arcs
/// for classic mode or secondary screens.
class AcledaBackdrop extends StatelessWidget {
  const AcledaBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fill(
          child: CustomPaint(
            painter: _BackdropPainter(isDark: isDark),
          ),
        ),
        child,
      ],
    );
  }
}

class _BackdropPainter extends CustomPainter {
  const _BackdropPainter({required this.isDark});
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    if (!isDark) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()..color = AcledaColors.lightBg,
      );
      final topRect = Rect.fromLTWH(0, 0, size.width, 250);
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          topRect,
          bottomLeft: const Radius.circular(32),
          bottomRight: const Radius.circular(32),
        ),
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF13294B), AcledaColors.lightNavy],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(topRect),
      );
      return;
    }

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFF040D20),
          Color(0xFF081736),
          Color(0xFF061129),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Offset.zero & size);
    canvas.drawRect(Offset.zero & size, bgPaint);

    final bigArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 54
      ..shader = RadialGradient(
        colors: [
          AcledaColors.swooshBlue.withValues(alpha: 0.45),
          const Color(0xFF0B224E).withValues(alpha: 0.14),
        ],
      ).createShader(Rect.fromLTWH(0, 40, size.width, size.height * 0.7));

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.72, size.height * 0.34),
        width: size.width * 0.98,
        height: size.width * 0.98,
      ),
      -math.pi * 0.65,
      math.pi * 1.45,
      false,
      bigArcPaint,
    );

    final innerArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 34
      ..color = const Color(0xFF1C4694).withValues(alpha: 0.25);

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.22, size.height * 0.52),
        width: size.width * 0.85,
        height: size.width * 0.85,
      ),
      -math.pi * 0.35,
      math.pi * 1.1,
      false,
      innerArcPaint,
    );

    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF1A469B).withValues(alpha: 0.32),
          Colors.transparent,
        ],
      ).createShader(
        Rect.fromCircle(
          center: Offset(size.width * 0.5, size.height * 0.92),
          radius: size.width * 0.7,
        ),
      );
    canvas.drawRect(Offset.zero & size, glowPaint);
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) =>
      oldDelegate.isDark != isDark;
}

/// Frosted pill container matching the floating bottom dock & pagination bar.
class FrostedGlassPill extends StatelessWidget {
  const FrostedGlassPill({
    super.key,
    required this.child,
    this.borderRadius = 38,
    this.padding,
    this.height,
    this.tintAlpha = 0.18,
  });

  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double? height;
  final double tintAlpha;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          height: height,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: tintAlpha + 0.08),
                Colors.white.withValues(alpha: tintAlpha * 0.45),
                const Color(0xFF1B2438).withValues(alpha: 0.22),
              ],
            ),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.36),
              width: 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Circular frosted glass button used around the orbital menu & bottom dock.
class FrostedGlassCircleButton extends StatelessWidget {
  const FrostedGlassCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.label,
    this.size = 66,
    this.darkTint = false,
    this.activeGlow = false,
    this.tooltip,
  });

  final Widget icon;
  final VoidCallback onTap;
  final String? label;
  final double size;
  final bool darkTint;
  final bool activeGlow;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final circle = ClipOval(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 11, sigmaY: 11),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            splashColor: Colors.white.withValues(alpha: 0.24),
            child: Ink(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: activeGlow
                      ? [
                          Colors.white.withValues(alpha: 0.56),
                          const Color(0xFFF3CFA4).withValues(alpha: 0.34),
                        ]
                      : darkTint
                          ? [
                              Colors.white.withValues(alpha: 0.18),
                              const Color(0xFF1A1412).withValues(alpha: 0.36),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.34),
                              Colors.white.withValues(alpha: 0.12),
                            ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: activeGlow ? 0.85 : 0.48),
                  width: activeGlow ? 1.6 : 1.2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (activeGlow ? Colors.white : Colors.black)
                        .withValues(alpha: activeGlow ? 0.22 : 0.20),
                    blurRadius: activeGlow ? 14 : 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(child: icon),
            ),
          ),
        ),
      ),
    );

    final wrapped = tooltip == null
        ? circle
        : Tooltip(message: tooltip!, child: circle);

    if (label == null) {
      return wrapped;
    }

    return SizedBox(
      width: size + 28,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          wrapped,
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.only(top: 5, left: 4, right: 4, bottom: 2),
              child: Text(
                label!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.1,
                  shadows: [
                    Shadow(
                      color: Color(0xB3000000),
                      blurRadius: 6,
                      offset: Offset(0, 1),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated frosted glass avatar halo framing the expressive 3D picture-man
/// with floating confetti shards, sparkles, breathing motion, and tap burst.
class CenterOrbitalAvatarRing extends StatefulWidget {
  const CenterOrbitalAvatarRing({
    super.key,
    required this.onTap,
    this.onLongPress,
    this.emotion = AvatarEmotion.wink,
    this.size = 114,
    this.animated = true,
  });

  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final AvatarEmotion emotion;
  final double size;
  final bool animated;

  @override
  State<CenterOrbitalAvatarRing> createState() =>
      _CenterOrbitalAvatarRingState();
}

class _CenterOrbitalAvatarRingState extends State<CenterOrbitalAvatarRing>
    with TickerProviderStateMixin {
  late final AnimationController _ambientCtrl;
  late final AnimationController _burstCtrl;

  @override
  void initState() {
    super.initState();
    _ambientCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    );
    _burstCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 680),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAmbient();
  }

  @override
  void didUpdateWidget(covariant CenterOrbitalAvatarRing oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animated != widget.animated) {
      _syncAmbient();
    }
    if (oldWidget.emotion != widget.emotion) {
      _burstCtrl.forward(from: 0);
    }
  }

  void _syncAmbient() {
    final allowMotion =
        widget.animated && !MediaQuery.disableAnimationsOf(context);
    if (allowMotion) {
      if (!_ambientCtrl.isAnimating) {
        _ambientCtrl.repeat();
      }
    } else {
      _ambientCtrl.stop();
    }
  }

  @override
  void dispose() {
    _ambientCtrl.dispose();
    _burstCtrl.dispose();
    super.dispose();
  }

  void _handleTap() {
    _burstCtrl.forward(from: 0);
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final innerSize = widget.size - 12;
    final allowMotion =
        widget.animated && !MediaQuery.disableAnimationsOf(context);

    return Semantics(
      label: 'Profile & Emotion Avatar (${widget.emotion.label})',
      button: true,
      child: GestureDetector(
        onTap: _handleTap,
        onLongPress: widget.onLongPress,
        child: AnimatedBuilder(
          animation: Listenable.merge([_ambientCtrl, _burstCtrl]),
          builder: (context, _) {
            final t = allowMotion ? _ambientCtrl.value * 2 * math.pi : 0.0;
            final burst = _burstCtrl.isAnimating ? _burstCtrl.value : 0.0;
            final burstPop = burst > 0
                ? math.sin(burst * math.pi) * 0.08
                : 0.0;
            final breathScale =
                (allowMotion ? 1.0 + 0.022 * math.sin(t) : 1.0) + burstPop;
            final microTilt = allowMotion ? 0.024 * math.sin(t * 0.5) : 0.0;
            final bobY = allowMotion ? math.cos(t) * 2.2 : 0.0;

            return Transform.scale(
              scale: 1.0 + burstPop * 0.65,
              child: SizedBox(
                width: widget.size,
                height: widget.size,
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    // Frosted glass bubble + rotating shimmer border
                    ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          width: widget.size,
                          height: widget.size,
                          padding: const EdgeInsets.all(5.5),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SweepGradient(
                              transform: GradientRotation(t),
                              colors: [
                                Colors.white.withValues(alpha: 0.62),
                                Colors.white.withValues(alpha: 0.16),
                                AcledaColors.skyWarmGold.withValues(alpha: 0.45),
                                Colors.white.withValues(alpha: 0.22),
                                Colors.white.withValues(alpha: 0.62),
                              ],
                            ),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.66),
                              width: 1.4,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.28),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: ClipOval(
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                // Expressive Picture Man with breathing & switching motion
                                Transform.translate(
                                  offset: Offset(0, bobY),
                                  child: Transform.rotate(
                                    angle: microTilt,
                                    child: Transform.scale(
                                      scale: breathScale,
                                      child: AnimatedSwitcher(
                                        duration:
                                            const Duration(milliseconds: 300),
                                        switchInCurve: Curves.easeOutBack,
                                        switchOutCurve: Curves.easeIn,
                                        transitionBuilder: (child, anim) =>
                                            FadeTransition(
                                          opacity: anim,
                                          child: ScaleTransition(
                                            scale: Tween<double>(
                                              begin: 0.9,
                                              end: 1.0,
                                            ).animate(anim),
                                            child: child,
                                          ),
                                        ),
                                        child: Image.asset(
                                          widget.emotion.assetPath,
                                          key: ValueKey(widget.emotion),
                                          width: innerSize,
                                          height: innerSize,
                                          fit: BoxFit.cover,
                                          alignment: const Alignment(0, -0.15),
                                          errorBuilder: (_, __, ___) =>
                                              const CustomerAvatar(
                                            name: 'SOPANHA',
                                            radius: 48,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                // Animated floating confetti, sparkles & bokeh inside the bubble
                                IgnorePointer(
                                  child: CustomPaint(
                                    painter: _AvatarConfettiPainter(
                                      progress: allowMotion
                                          ? _ambientCtrl.value
                                          : 0.15,
                                      burst: burst,
                                      emotion: widget.emotion,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AvatarConfettiPainter extends CustomPainter {
  const _AvatarConfettiPainter({
    required this.progress,
    required this.burst,
    required this.emotion,
  });

  final double progress;
  final double burst;
  final AvatarEmotion emotion;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);
    final t = progress * 2 * math.pi;

    // 10 floating particles positioned around the perimeter of the portrait
    // (matching the festive confetti/sparkles in the user's reference crop)
    const specs = [
      (0.16, 0.28, 0, 5.5),
      (0.84, 0.26, 1, 5.0),
      (0.14, 0.56, 2, 6.2),
      (0.86, 0.44, 3, 5.8),
      (0.22, 0.72, 1, 4.6),
      (0.78, 0.72, 0, 4.8),
      (0.30, 0.16, 2, 4.2),
      (0.72, 0.16, 3, 4.4),
      (0.18, 0.42, 3, 3.8),
      (0.85, 0.60, 2, 4.0),
    ];

    for (var i = 0; i < specs.length; i++) {
      final s = specs[i];
      final bobX = math.sin(t + i * 1.3) * 3.0;
      final bobY = math.cos(t * 1.2 + i * 0.9) * 3.5;
      var px = w * s.$1 + bobX;
      var py = h * s.$2 + bobY;

      if (burst > 0) {
        final dir = Offset(px - center.dx, py - center.dy);
        final len = dir.distance == 0 ? 1.0 : dir.distance;
        final push = math.sin(burst * math.pi) * 10.0;
        px += (dir.dx / len) * push;
        py += (dir.dy / len) * push;
      }

      final shimmer = 0.55 + 0.45 * math.sin(t * 2 + i * 1.9);
      final color = switch (s.$3) {
        0 => const Color(0xFF102446).withValues(alpha: 0.78 * shimmer),
        1 => (emotion == AvatarEmotion.love
                ? const Color(0xFFFF6B8B)
                : const Color(0xFF60A5FA))
            .withValues(alpha: 0.85 * shimmer),
        2 => AcledaColors.goldBright.withValues(alpha: 0.88 * shimmer),
        _ => Colors.white.withValues(alpha: 0.85 * shimmer),
      };

      canvas.save();
      canvas.translate(px, py);
      canvas.rotate(t * 0.8 + i);

      final sz = s.$4;
      if (s.$3 == 3) {
        canvas.drawCircle(Offset.zero, sz * 0.45, Paint()..color = color);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: sz * 1.3, height: sz * 0.58),
            const Radius.circular(1.5),
          ),
          Paint()..color = color,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _AvatarConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.burst != burst ||
      oldDelegate.emotion != emotion;
}

/// Top-left circular navy + gold ACLEDA bird badge from the screenshot.
class AcledaCircleBadgeLogo extends StatelessWidget {
  const AcledaCircleBadgeLogo({super.key, this.size = 42});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.18),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1A2A52), Color(0xFF0A142D)],
        ),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.38),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.26),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: CustomPaint(
        painter: _AcledaBirdPainter(),
      ),
    );
  }
}

/// Top-right red KHQR square icon matching the screenshot.
class KhqrHeaderBadge extends StatelessWidget {
  const KhqrHeaderBadge({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'My KHQR',
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AcledaColors.khqrRed,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.24),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: const Center(
            child: Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 20),
          ),
        ),
      ),
    );
  }
}

/// Bottom-right glossy AI Chatbot circle matching the screenshot.
class AiBotCircleIcon extends StatelessWidget {
  const AiBotCircleIcon({super.key, this.size = 44});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AiBotPainter(),
      ),
    );
  }
}

class _AiBotPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w / 2, h / 2);

    final earPaint = Paint()..color = AcledaColors.aiCyan;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.12, h * 0.50), width: w * 0.12, height: h * 0.30),
        Radius.circular(w * 0.06),
      ),
      earPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.88, h * 0.50), width: w * 0.12, height: h * 0.30),
        Radius.circular(w * 0.06),
      ),
      earPaint,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: w * 0.68, height: h * 0.58),
        Radius.circular(w * 0.18),
      ),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, Color(0xFFD0DDF0)],
        ).createShader(Rect.fromLTWH(0, 0, w, h)),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: center, width: w * 0.54, height: h * 0.44),
        Radius.circular(w * 0.12),
      ),
      Paint()..color = const Color(0xFF0A1426),
    );

    final glowEye = Paint()..color = AcledaColors.aiCyan;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.39, h * 0.46), width: w * 0.10, height: h * 0.14),
        Radius.circular(w * 0.05),
      ),
      glowEye,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.61, h * 0.46), width: w * 0.10, height: h * 0.14),
        Radius.circular(w * 0.05),
      ),
      glowEye,
    );

    final smilePath = Path()
      ..moveTo(w * 0.43, h * 0.59)
      ..quadraticBezierTo(w * 0.50, h * 0.66, w * 0.57, h * 0.59);
    canvas.drawPath(
      smilePath,
      Paint()
        ..color = AcledaColors.aiCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Striped navy/white awning storefront matching the Toanchet orbital icon.
class OrbitalToanchetIcon extends StatelessWidget {
  const OrbitalToanchetIcon({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _ToanchetStorePainter()),
    );
  }
}

class _ToanchetStorePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.42, w * 0.72, h * 0.48),
        Radius.circular(w * 0.08),
      ),
      Paint()..color = const Color(0xFFFFD87A).withValues(alpha: 0.92),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.54, w * 0.24, h * 0.36),
        Radius.circular(w * 0.05),
      ),
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.55, h * 0.54, w * 0.22, h * 0.20),
        Radius.circular(w * 0.04),
      ),
      Paint()..color = const Color(0xFF173672),
    );

    const stripes = 5;
    final awningLeft = w * 0.08;
    final awningWidth = w * 0.84;
    final stripeW = awningWidth / stripes;
    for (var i = 0; i < stripes; i++) {
      final isNavy = i.isEven;
      final r = RRect.fromRectAndCorners(
        Rect.fromLTWH(awningLeft + i * stripeW, h * 0.14, stripeW + 0.5, h * 0.30),
        topLeft: i == 0 ? Radius.circular(w * 0.08) : Radius.zero,
        topRight: i == stripes - 1 ? Radius.circular(w * 0.08) : Radius.zero,
        bottomLeft: Radius.circular(w * 0.08),
        bottomRight: Radius.circular(w * 0.08),
      );
      canvas.drawRRect(
        r,
        Paint()..color = isNavy ? const Color(0xFF0E295E) : Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Crisp Pay-Me receipt with speed motion dashes matching the screenshot.
class OrbitalPayMeIcon extends StatelessWidget {
  const OrbitalPayMeIcon({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _PayMeIconPainter()),
    );
  }
}

class _PayMeIconPainter extends CustomPainter {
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

    final path = Path()
      ..moveTo(w * 0.16, h * 0.14)
      ..lineTo(w * 0.64, h * 0.14)
      ..lineTo(w * 0.64, h * 0.86)
      ..lineTo(w * 0.52, h * 0.78)
      ..lineTo(w * 0.40, h * 0.86)
      ..lineTo(w * 0.28, h * 0.78)
      ..lineTo(w * 0.16, h * 0.86)
      ..close();
    canvas.drawPath(path, stroke);

    canvas.drawLine(Offset(w * 0.27, h * 0.34), Offset(w * 0.53, h * 0.34), stroke);
    canvas.drawLine(Offset(w * 0.27, h * 0.49), Offset(w * 0.53, h * 0.49), stroke);
    canvas.drawLine(Offset(w * 0.27, h * 0.64), Offset(w * 0.44, h * 0.64), stroke);

    canvas.drawLine(Offset(w * 0.74, h * 0.34), Offset(w * 0.90, h * 0.34), stroke);
    canvas.drawLine(Offset(w * 0.78, h * 0.49), Offset(w * 0.92, h * 0.49), stroke);
    canvas.drawLine(Offset(w * 0.72, h * 0.64), Offset(w * 0.86, h * 0.64), stroke);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Crisp opposing transfer arrows (solid left, outline right) matching screenshot.
class OrbitalTransferIcon extends StatelessWidget {
  const OrbitalTransferIcon({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _TransferIconPainter()),
    );
  }
}

class _TransferIconPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final topArrow = Path()
      ..moveTo(w * 0.12, h * 0.32)
      ..lineTo(w * 0.38, h * 0.14)
      ..lineTo(w * 0.38, h * 0.25)
      ..lineTo(w * 0.82, h * 0.25)
      ..lineTo(w * 0.82, h * 0.39)
      ..lineTo(w * 0.38, h * 0.39)
      ..lineTo(w * 0.38, h * 0.50)
      ..close();
    canvas.drawPath(topArrow, Paint()..color = Colors.white);

    final botArrow = Path()
      ..moveTo(w * 0.88, h * 0.68)
      ..lineTo(w * 0.62, h * 0.50)
      ..lineTo(w * 0.62, h * 0.61)
      ..lineTo(w * 0.18, h * 0.61)
      ..lineTo(w * 0.18, h * 0.75)
      ..lineTo(w * 0.62, h * 0.75)
      ..lineTo(w * 0.62, h * 0.86)
      ..close();
    canvas.drawPath(
      botArrow,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Translucent dark glass card that adapts cleanly to sky, dark, and light modes.
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 18,
    this.onTap,
    this.borderColor,
    this.fillColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorder = isDark ? AcledaColors.glassBorder : AcledaColors.lightBorder;
    final decoration = BoxDecoration(
      borderRadius: BorderRadius.circular(borderRadius),
      gradient: fillColor != null
          ? null
          : (isDark
              ? LinearGradient(
                  colors: [
                    const Color(0xFF0F244D).withValues(alpha: 0.78),
                    const Color(0xFF081530).withValues(alpha: 0.86),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null),
      color: fillColor ?? (isDark ? null : Colors.white),
      border: Border.all(
        color: (borderColor ?? defaultBorder).withValues(alpha: isDark ? 0.82 : 1),
        width: 1,
      ),
      boxShadow: isDark
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.22),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ]
          : [
              BoxShadow(
                color: const Color(0xFF101D36).withValues(alpha: 0.05),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
    );

    final inner = padding == null ? child : Padding(padding: padding!, child: child);

    if (onTap == null) {
      return DecoratedBox(
        decoration: decoration,
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(borderRadius),
          clipBehavior: Clip.antiAlias,
          child: inner,
        ),
      );
    }

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(borderRadius),
      child: Ink(
        decoration: decoration,
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          splashColor: (isDark ? Colors.white : AcledaColors.lightNavy).withValues(alpha: 0.12),
          onTap: onTap,
          child: inner,
        ),
      ),
    );
  }
}

/// ACLEDA Bank Khmer wordmark + English sub-label + golden wing/bird emblem.
class AcledaLogo extends StatelessWidget {
  const AcledaLogo({super.key, this.scale = 1.0});

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'អេស៊ីលីដា',
              style: TextStyle(
                color: Colors.white,
                fontSize: 21 * scale,
                fontWeight: FontWeight.w800,
                height: 1.05,
                letterSpacing: 0.2,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 2 * scale),
              child: Text(
                'ACLEDA BANK',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 7.5 * scale,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                ),
              ),
            ),
          ],
        ),
        SizedBox(width: 6 * scale),
        CustomPaint(
          size: Size(26 * scale, 26 * scale),
          painter: _AcledaBirdPainter(),
        ),
      ],
    );
  }
}

class _AcledaBirdPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final wingGrad = const LinearGradient(
      colors: [Color(0xFFF9D45C), Color(0xFFCE9216)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, w, h));

    final paint = Paint()
      ..shader = wingGrad
      ..style = PaintingStyle.fill;

    final mainWing = Path()
      ..moveTo(w * 0.10, h * 0.20)
      ..quadraticBezierTo(w * 0.42, h * 0.25, w * 0.56, h * 0.56)
      ..quadraticBezierTo(w * 0.74, h * 0.22, w * 0.94, h * 0.16)
      ..quadraticBezierTo(w * 0.86, h * 0.62, w * 0.60, h * 0.90)
      ..quadraticBezierTo(w * 0.28, h * 0.72, w * 0.10, h * 0.20)
      ..close();

    canvas.drawPath(mainWing, paint);

    final highlight = Path()
      ..moveTo(w * 0.64, h * 0.44)
      ..quadraticBezierTo(w * 0.78, h * 0.12, w * 0.95, h * 0.08)
      ..quadraticBezierTo(w * 0.84, h * 0.34, w * 0.68, h * 0.52)
      ..close();

    canvas.drawPath(
      highlight,
      Paint()..color = const Color(0xFFFFE588).withValues(alpha: 0.9),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Circular multi-segment Accounts gauge (gold + blue segments).
class AccountsGaugeRing extends StatelessWidget {
  const AccountsGaugeRing({
    super.key,
    required this.label,
    this.size = 96,
    this.onTap,
  });

  final String label;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : AcledaColors.lightNavy;
    final compact = size < 74;

    return InkWell(
      borderRadius: BorderRadius.circular(size),
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _AccountsRingPainter(
            isDark: isDark,
            strokeWidth: compact ? 4.8 : 6.5,
          ),
          child: compact
              ? Center(
                  child: Icon(
                    Icons.account_balance_wallet_outlined,
                    color: textColor,
                    size: size * 0.42,
                  ),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_outlined,
                      color: textColor,
                      size: 26,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      label,
                      style: TextStyle(
                        color: textColor.withValues(alpha: 0.9),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _AccountsRingPainter extends CustomPainter {
  const _AccountsRingPainter({required this.isDark, this.strokeWidth = 6.5});
  final bool isDark;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - strokeWidth;
    final rect = Rect.fromCircle(center: center, radius: radius);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..color = (isDark ? Colors.white : AcledaColors.lightNavy).withValues(alpha: 0.08),
    );

    final goldPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [AcledaColors.goldBright, Color(0xFFD19415)],
      ).createShader(rect);

    canvas.drawArc(
      rect,
      -math.pi * 0.42,
      math.pi * 1.18,
      false,
      goldPaint,
    );

    final bluePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = const LinearGradient(
        colors: [Color(0xFF60A5FA), AcledaColors.usdBlue],
      ).createShader(rect);

    canvas.drawArc(
      rect,
      math.pi * 0.84,
      math.pi * 0.65,
      false,
      bluePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _AccountsRingPainter oldDelegate) =>
      oldDelegate.isDark != isDark || oldDelegate.strokeWidth != strokeWidth;
}

/// Crisp avatar widget for the customer using the active 3D emotion portrait.
class CustomerAvatar extends StatelessWidget {
  const CustomerAvatar({
    super.key,
    required this.name,
    this.radius = 21,
    this.assetPath = 'assets/images/user_avatar.jpg',
  });

  final String name;
  final double radius;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? 'S' : name.trim()[0].toUpperCase();
    return Container(
      padding: const EdgeInsets.all(1.5),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [AcledaColors.goldBright, AcledaColors.usdBlue],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: ClipOval(
        child: SizedBox(
          width: radius * 2,
          height: radius * 2,
          child: Image.asset(
            assetPath,
            fit: BoxFit.cover,
            alignment: const Alignment(0, -0.15),
            errorBuilder: (_, __, ___) => CircleAvatar(
              radius: radius,
              backgroundColor: const Color(0xFFE7ECF5),
              child: Text(
                initial,
                style: TextStyle(
                  fontSize: radius * 0.8,
                  fontWeight: FontWeight.w800,
                  color: AcledaColors.navyDeep,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Deterministic vector QR / KHQR matrix painter (zero external assets needed).
class KhqrMatrixWidget extends StatelessWidget {
  const KhqrMatrixWidget({
    super.key,
    required this.data,
    this.size = 180,
    this.centerCurrencyLabel = '\$',
  });

  final String data;
  final double size;
  final String centerCurrencyLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size - 20),
            painter: _QrPainter(seed: data.hashCode),
          ),
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 3),
            ),
            child: Text(
              centerCurrencyLabel,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  const _QrPainter({required this.seed});
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const grid = 21;
    final cell = size.width / grid;
    final paint = Paint()..color = const Color(0xFF0A1426);

    bool isFinder(int r, int c) {
      if (r < 7 && c < 7) return true;
      if (r < 7 && c >= grid - 7) return true;
      if (r >= grid - 7 && c < 7) return true;
      return false;
    }

    void drawFinder(int top, int left) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(left * cell, top * cell, 7 * cell, 7 * cell),
          const Radius.circular(4),
        ),
        paint,
      );
      canvas.drawRect(
        Rect.fromLTWH((left + 1) * cell, (top + 1) * cell, 5 * cell, 5 * cell),
        Paint()..color = Colors.white,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH((left + 2) * cell, (top + 2) * cell, 3 * cell, 3 * cell),
          const Radius.circular(2),
        ),
        paint,
      );
    }

    drawFinder(0, 0);
    drawFinder(0, grid - 7);
    drawFinder(grid - 7, 0);

    var state = seed ^ 0x5F3759DF;
    for (var r = 0; r < grid; r++) {
      for (var c = 0; c < grid; c++) {
        if (isFinder(r, c)) continue;
        if (r >= 8 && r <= 12 && c >= 8 && c <= 12) continue;
        state = (state * 1103515245 + 12345) & 0x7fffffff;
        if ((state >> 16) % 2 == 0) {
          canvas.drawRect(
            Rect.fromLTWH(c * cell + 0.3, r * cell + 0.3, cell - 0.6, cell - 0.6),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) => oldDelegate.seed != seed;
}
