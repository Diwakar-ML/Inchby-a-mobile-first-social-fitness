import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import '../theme/inchby_theme.dart';

/// Standard Inchby card with dark-emerald gradient, hairline border, and generous padding.
class InchbyCard extends StatelessWidget {
  const InchbyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(InchbyDimens.cardPadding),
    this.radius = InchbyDimens.cardRadius,
    this.accentHighlight = false,
    this.borderColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool accentHighlight;
  final Color? borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      gradient: accentHighlight
          ? InchbyColors.accentSoftCardGradient
          : InchbyColors.cardGradient,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: borderColor ??
            (accentHighlight
                ? InchbyColors.accent.withValues(alpha: 0.36)
                : InchbyColors.cardBorder),
        width: 1.0,
      ),
    );

    final content = Container(
      decoration: decoration,
      padding: padding,
      child: child,
    );

    if (onTap == null) return content;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: content,
      ),
    );
  }
}

/// Strictly ONE per main screen: full-width solid #B7FF00 primary button with haptic press scale.
class InchbyPrimaryButton extends StatefulWidget {
  const InchbyPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = InchbyDimens.primaryButtonHeight,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;
  final bool enabled;

  @override
  State<InchbyPrimaryButton> createState() => _InchbyPrimaryButtonState();
}

class _InchbyPrimaryButtonState extends State<InchbyPrimaryButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onPressed != null;
    return GestureDetector(
      onTapDown: active ? (_) => setState(() => _pressed = true) : null,
      onTapUp: active ? (_) => setState(() => _pressed = false) : null,
      onTapCancel: active ? () => setState(() => _pressed = false) : null,
      onTap: active
          ? () {
              HapticFeedback.mediumImpact();
              widget.onPressed?.call();
            }
          : null,
      child: AnimatedScale(
        scale: _pressed ? 0.975 : 1.0,
        duration: const Duration(milliseconds: 110),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          width: double.infinity,
          height: widget.height,
          decoration: BoxDecoration(
            color: active
                ? InchbyColors.accent
                : InchbyColors.accent.withValues(alpha: 0.28),
            borderRadius: BorderRadius.circular(InchbyDimens.buttonRadius),
            boxShadow: active
                ? [
                    BoxShadow(
                      color: InchbyColors.accent.withValues(alpha: _pressed ? 0.14 : 0.22),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 19,
                  color: InchbyColors.accentInk.withValues(alpha: active ? 1.0 : 0.6),
                ),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  widget.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                        color: InchbyColors.accentInk.withValues(alpha: active ? 1.0 : 0.6),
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

/// Secondary translucent full-width button.
class InchbySecondaryButton extends StatelessWidget {
  const InchbySecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = InchbyDimens.secondaryButtonHeight,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: InchbyColors.secondaryButtonFill,
      borderRadius: BorderRadius.circular(InchbyDimens.buttonRadius),
      child: InkWell(
        onTap: onPressed == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onPressed?.call();
              },
        borderRadius: BorderRadius.circular(InchbyDimens.buttonRadius),
        child: Container(
          width: double.infinity,
          height: height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(InchbyDimens.buttonRadius),
            border: Border.all(color: InchbyColors.subtleBorder, width: 1.0),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: InchbyColors.textPrimary),
                const SizedBox(width: 7),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        color: InchbyColors.textPrimary,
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

/// Compact pill chip — solid lime for key micro-actions (`Invite`, `Quick Swap`, `+5 min`).
class InchbySmallPill extends StatelessWidget {
  const InchbySmallPill({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.outlined = false,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final bg = outlined
        ? Colors.white.withValues(alpha: 0.05)
        : InchbyColors.accent;
    final fg = outlined
        ? InchbyColors.textPrimary
        : InchbyColors.accentInk;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap == null
            ? null
            : () {
                HapticFeedback.selectionClick();
                onTap?.call();
              },
        borderRadius: BorderRadius.circular(999),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(999),
            border: outlined
                ? Border.all(color: InchbyColors.subtleBorder, width: 1.0)
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 13.5, color: fg),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: fg,
                      height: 1.0,
                      fontFeatures: InchbyTypography.tabular,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Floating frosted-glass bottom navigation bar with 4 tabs: Today, Move, Crew, Fuel.
class InchbyGlassBottomBar extends StatelessWidget {
  const InchbyGlassBottomBar({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  static const List<({String label, IconData icon, IconData activeIcon})> _items = [
    (label: 'Today', icon: Icons.wb_sunny_outlined, activeIcon: Icons.wb_sunny_rounded),
    (label: 'Move', icon: Icons.directions_run_rounded, activeIcon: Icons.directions_run_rounded),
    (label: 'Crew', icon: Icons.terrain_outlined, activeIcon: Icons.terrain_rounded),
    (label: 'Fuel', icon: Icons.local_dining_outlined, activeIcon: Icons.local_dining_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, bottomInset + 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(999),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 62,
            decoration: BoxDecoration(
              color: InchbyColors.glassFill,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: InchbyColors.glassBorder, width: 1.0),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
            child: Row(
              children: List.generate(_items.length, (i) {
                final item = _items[i];
                final active = i == currentIndex;
                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      if (i != currentIndex) {
                        HapticFeedback.selectionClick();
                        onSelected(i);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        color: active
                            ? InchbyColors.accent.withValues(alpha: 0.14)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            active ? item.activeIcon : item.icon,
                            size: 20,
                            color: active
                                ? InchbyColors.accent
                                : InchbyColors.textSecondary,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.label,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontSize: 10.5,
                                  fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                                  color: active
                                      ? InchbyColors.accent
                                      : InchbyColors.textSecondary,
                                  height: 1.1,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

/// Enforces true mobile UI everywhere:
/// - Phones / narrow viewports (width <= 480): full-bleed with SafeArea insets.
/// - Tablets / laptops / desktop web (width > 480): centered matte-black 396x844 phone shell
///   with 40px rounded bezel and subtle top status bar pill over #020302.
class MobileViewportShell extends StatelessWidget {
  const MobileViewportShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;
    final isWide = screen.width > InchbyDimens.phoneBreakpoint;

    if (!isWide) {
      return ColoredBox(
        color: InchbyColors.background,
        child: child,
      );
    }

    final targetHeight = (screen.height - 32).clamp(620.0, InchbyDimens.phoneFrameHeight);
    final targetWidth = InchbyDimens.phoneFrameWidth;

    return ColoredBox(
      color: InchbyColors.backdrop,
      child: Center(
        child: Container(
          width: targetWidth + 14,
          height: targetHeight + 14,
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0C0B),
            borderRadius: BorderRadius.circular(InchbyDimens.phoneCornerRadius + 6),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.72),
                blurRadius: 56,
                offset: const Offset(0, 26),
              ),
              BoxShadow(
                color: InchbyColors.accent.withValues(alpha: 0.045),
                blurRadius: 90,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(InchbyDimens.phoneCornerRadius),
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(
                size: Size(targetWidth, targetHeight),
                padding: const EdgeInsets.only(top: 34, bottom: 10),
                viewPadding: const EdgeInsets.only(top: 34, bottom: 10),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  child,
                  // Subtle top status bar pill for authentic phone presentation
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: IgnorePointer(
                      child: SizedBox(
                        height: 32,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 22),
                          child: Row(
                            children: [
                              Text(
                                '9:41',
                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                      color: InchbyColors.textPrimary.withValues(alpha: 0.85),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      fontFeatures: InchbyTypography.tabular,
                                    ),
                              ),
                              const Spacer(),
                              Container(
                                width: 88,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: Colors.black,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                              ),
                              const Spacer(),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.signal_cellular_alt_rounded,
                                    size: 13,
                                    color: InchbyColors.textPrimary.withValues(alpha: 0.82),
                                  ),
                                  const SizedBox(width: 4),
                                  Icon(
                                    Icons.battery_full_rounded,
                                    size: 14,
                                    color: InchbyColors.textPrimary.withValues(alpha: 0.82),
                                  ),
                                ],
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
          ),
        ),
      ),
    );
  }
}

/// Thin glowing progress bar used on Today and Crew cards.
class InchbyProgressBar extends StatelessWidget {
  const InchbyProgressBar({
    super.key,
    required this.progress,
    this.height = 7,
    this.trackColor,
    this.fillColor,
  });

  final double progress;
  final double height;
  final Color? trackColor;
  final Color? fillColor;

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: Container(
        height: height,
        width: double.infinity,
        color: trackColor ?? Colors.white.withValues(alpha: 0.08),
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: clamped,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 420),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: fillColor ?? InchbyColors.accent,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ),
    );
  }
}
