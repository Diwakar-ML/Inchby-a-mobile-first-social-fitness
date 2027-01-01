import 'package:material_ui/material_ui.dart';
import '../theme/inchby_theme.dart';

/// Vector brand mark for Inchby — Concept A:
/// Ascending geometric trail-ribbon lowercase "i" with floating #B7FF00 summit dot
/// and a subtle trailing micro-step symbolizing "Every rep moves you forward".
class InchbyMark extends StatelessWidget {
  const InchbyMark({
    super.key,
    this.size = 28,
    this.showGlow = true,
  });

  final double size;
  final bool showGlow;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _InchbyMarkPainter(showGlow: showGlow),
      ),
    );
  }
}

class _InchbyMarkPainter extends CustomPainter {
  const _InchbyMarkPainter({required this.showGlow});

  final bool showGlow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final ox = (size.width - s) / 2;
    final oy = (size.height - s) / 2;

    Offset p(double x, double y) => Offset(ox + x * s, oy + y * s);

    // Subtle lime aura around the summit dot
    final dotCenter = p(0.60, 0.21);
    final dotRadius = s * 0.132;
    if (showGlow) {
      final auraPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            InchbyColors.accent.withValues(alpha: 0.36),
            InchbyColors.accent.withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: dotCenter, radius: dotRadius * 2.5));
      canvas.drawCircle(dotCenter, dotRadius * 2.5, auraPaint);
    }

    // Trailing micro-step (muted lime plinth echoing forward progression)
    final stepPath = Path()
      ..moveTo(p(0.24, 0.72).dx, p(0.24, 0.72).dy)
      ..lineTo(p(0.365, 0.67).dx, p(0.365, 0.67).dy)
      ..lineTo(p(0.325, 0.87).dx, p(0.325, 0.87).dy)
      ..lineTo(p(0.20, 0.87).dx, p(0.20, 0.87).dy)
      ..close();
    canvas.drawPath(
      stepPath,
      Paint()
        ..color = InchbyColors.accent.withValues(alpha: 0.52)
        ..style = PaintingStyle.fill
        ..strokeJoin = StrokeJoin.round,
    );

    // Ascending forward-leaning geometric "i" trail ribbon
    final stemPath = Path()
      ..moveTo(p(0.455, 0.43).dx, p(0.455, 0.43).dy)
      ..lineTo(p(0.655, 0.365).dx, p(0.655, 0.365).dy)
      ..lineTo(p(0.535, 0.87).dx, p(0.535, 0.87).dy)
      ..lineTo(p(0.335, 0.87).dx, p(0.335, 0.87).dy)
      ..close();
    canvas.drawPath(
      stemPath,
      Paint()
        ..color = InchbyColors.textPrimary
        ..style = PaintingStyle.fill
        ..strokeJoin = StrokeJoin.round,
    );

    // Electric-lime summit dot
    canvas.drawCircle(
      dotCenter,
      dotRadius,
      Paint()..color = InchbyColors.accent,
    );
  }

  @override
  bool shouldRepaint(covariant _InchbyMarkPainter oldDelegate) =>
      oldDelegate.showGlow != showGlow;
}

/// Lowercase editorial wordmark: `<InchbyMark /> inchby.` with `#B7FF00` terminal dot.
class InchbyWordmark extends StatelessWidget {
  const InchbyWordmark({
    super.key,
    this.fontSize = 22,
    this.showMark = true,
    this.markSize,
  });

  final double fontSize;
  final bool showMark;
  final double? markSize;

  @override
  Widget build(BuildContext context) {
    final resolvedMark = markSize ?? fontSize * 1.12;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (showMark) ...[
          InchbyMark(size: resolvedMark),
          SizedBox(width: fontSize * 0.28),
        ],
        RichText(
          text: TextSpan(
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.9,
                  height: 1.0,
                  color: InchbyColors.textPrimary,
                ),
            children: const [
              TextSpan(text: 'inchby'),
              TextSpan(
                text: '.',
                style: TextStyle(color: InchbyColors.accent),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fast 600ms launch transition fading & scaling cleanly from #050706 with #101A10 glow.
class SplashReveal extends StatefulWidget {
  const SplashReveal({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 600),
  });

  final Widget child;
  final Duration duration;

  @override
  State<SplashReveal> createState() => _SplashRevealState();
}

class _SplashRevealState extends State<SplashReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _contentOpacity;
  late final Animation<double> _contentScale;
  late final Animation<double> _splashOpacity;
  bool _dismissed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _contentOpacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.30, 1.0, curve: Curves.easeOutCubic),
    );
    _contentScale = Tween<double>(begin: 0.965, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.25, 1.0, curve: Curves.easeOutCubic),
      ),
    );
    _splashOpacity = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.42, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        setState(() => _dismissed = true);
      }
    });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            if (_dismissed) return child!;
            return Opacity(
              opacity: _contentOpacity.value,
              child: Transform.scale(
                scale: _contentScale.value,
                child: child,
              ),
            );
          },
          child: widget.child,
        ),
        if (!_dismissed)
          IgnorePointer(
            child: FadeTransition(
              opacity: _splashOpacity,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: InchbyColors.topAmbientGradient,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const InchbyMark(size: 72),
                      const SizedBox(height: 16),
                      const InchbyWordmark(fontSize: 32, showMark: false),
                      const SizedBox(height: 8),
                      Text(
                        'Every rep moves you forward',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: InchbyColors.textSecondary,
                              letterSpacing: 0.2,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
