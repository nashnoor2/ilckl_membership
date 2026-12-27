import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';

class IlcklLogo extends StatelessWidget {
  final double height;
  final bool framed;
  final EdgeInsetsGeometry framePadding;
  final BorderRadius? borderRadius;

  const IlcklLogo({
    super.key,
    this.height = 48,
    this.framed = false,
    this.framePadding = const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final img = Semantics(
      image: true,
      label: '${AppConstants.orgShortName} — ${AppConstants.orgFullName}, ${AppConstants.orgRegNo}',
      child: Image.asset(
        AppConstants.logoAsset,
        height: height,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.accessibility_new_rounded, color: AppColors.teal, size: 28),
            const SizedBox(width: 8),
            Text(
              AppConstants.orgShortName,
              style: TextStyle(
                fontSize: height * 0.55,
                fontWeight: FontWeight.w900,
                color: AppColors.teal,
              ),
            ),
          ],
        ),
      ),
    );

    if (!framed) return img;

    return Container(
      padding: framePadding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: borderRadius ?? BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.9)),
      ),
      child: img,
    );
  }
}

class IlcklMark extends StatelessWidget {
  final double size;
  final bool framed;

  const IlcklMark({
    super.key,
    this.size = 40,
    this.framed = true,
  });

  @override
  Widget build(BuildContext context) {
    final image = Semantics(
      image: true,
      label: '${AppConstants.orgShortName} emblem',
      child: Image.asset(
        AppConstants.markAsset,
        width: framed ? size * 0.82 : size,
        height: framed ? size * 0.82 : size,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => Icon(
          Icons.accessibility_new_rounded,
          color: AppColors.teal,
          size: size * 0.65,
        ),
      ),
    );

    if (!framed) return image;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: ClipOval(child: image),
    );
  }
}

class RosRegistrationTag extends StatelessWidget {
  final bool darkSurface;

  const RosRegistrationTag({
    super.key,
    this.darkSurface = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: darkSurface
            ? AppColors.goldBadge.withValues(alpha: 0.2)
            : AppColors.goldSoft,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: darkSurface
              ? AppColors.goldLight.withValues(alpha: 0.55)
              : AppColors.gold.withValues(alpha: 0.6),
        ),
      ),
      child: Text(
        AppConstants.orgRegNo,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.9,
          color: darkSurface ? AppColors.goldLight : const Color(0xFF5A3E00),
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

enum StatusTone { active, pending, warning, error, info, neutral }

class StatusBadge extends StatelessWidget {
  final String label;
  final StatusTone tone;
  final IconData? icon;
  final bool compact;

  const StatusBadge({
    super.key,
    required this.label,
    required this.tone,
    this.icon,
    this.compact = false,
  });

  factory StatusBadge.fromMembershipStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':
        return StatusBadge(
          label: status,
          tone: StatusTone.active,
          icon: Icons.verified_rounded,
        );
      case 'pending':
        return StatusBadge(
          label: status,
          tone: StatusTone.pending,
          icon: Icons.schedule_rounded,
        );
      case 'rejected':
      case 'expired':
      case 'deactivated':
        return StatusBadge(
          label: status,
          tone: StatusTone.error,
          icon: Icons.error_outline_rounded,
        );
      default:
        return StatusBadge(
          label: status,
          tone: StatusTone.neutral,
          icon: Icons.info_outline_rounded,
        );
    }
  }

  factory StatusBadge.fromEventPhase(String phase, {required bool open}) {
    switch (phase.toLowerCase()) {
      case 'during':
        return StatusBadge(
          label: open ? 'Today · Walk-In' : 'Today · Closed',
          tone: open ? StatusTone.pending : StatusTone.error,
          icon: open ? Icons.directions_walk_rounded : Icons.block_rounded,
          compact: true,
        );
      case 'after':
        return const StatusBadge(
          label: 'Concluded',
          tone: StatusTone.neutral,
          icon: Icons.event_available_rounded,
          compact: true,
        );
      default:
        return StatusBadge(
          label: open ? 'Upcoming' : 'Closed',
          tone: open ? StatusTone.info : StatusTone.error,
          icon: open ? Icons.event_rounded : Icons.lock_outline_rounded,
          compact: true,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color border) = switch (tone) {
      StatusTone.active => (
          AppColors.emeraldSoft,
          AppColors.emeraldDark,
          AppColors.emerald.withValues(alpha: 0.35),
        ),
      StatusTone.pending || StatusTone.warning => (
          AppColors.amberSoft,
          AppColors.amberDark,
          AppColors.amber.withValues(alpha: 0.35),
        ),
      StatusTone.error => (
          AppColors.roseSoft,
          AppColors.roseDark,
          AppColors.rose.withValues(alpha: 0.35),
        ),
      StatusTone.info => (
          AppColors.tealSoft,
          AppColors.tealDark,
          AppColors.teal.withValues(alpha: 0.35),
        ),
      StatusTone.neutral => (
          AppColors.surfaceMuted,
          AppColors.inkMuted,
          AppColors.border,
        ),
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 10 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: compact ? 13 : 15, color: fg),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: compact ? 11.5 : 12.5,
                fontWeight: FontWeight.w700,
                color: fg,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;

  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.titleLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: textTheme.bodyMedium),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class AccessibilityQuickButton extends StatelessWidget {
  final Color? iconColor;

  const AccessibilityQuickButton({super.key, this.iconColor});

  @override
  Widget build(BuildContext context) {
    final controller = AccessibilityScope.maybeOf(context);
    if (controller == null) return const SizedBox.shrink();

    return IconButton(
      tooltip: 'Accessibility settings',
      onPressed: () => showAccessibilitySheet(context, controller),
      icon: Icon(
        Icons.accessibility_new_rounded,
        color: iconColor ?? (controller.highContrast ? AppColors.tealDark : AppColors.navy),
        semanticLabel: 'Accessibility settings',
      ),
    );
  }
}

Future<void> showAccessibilitySheet(
  BuildContext context,
  AccessibilityController controller,
) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetCtx) {
      return ListenableBuilder(
        listenable: controller,
        builder: (_, _) {
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Display & Accessibility',
                    style: Theme.of(sheetCtx).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Adjust contrast and text size across your membership portal.',
                    style: Theme.of(sheetCtx).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: controller.highContrast,
                    onChanged: controller.setHighContrast,
                    activeThumbColor: AppColors.navyDark,
                    title: const Text(
                      'High contrast mode',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Stronger borders, sharper text ink, and clearer focus rings.',
                    ),
                  ),
                  const Divider(height: 28),
                  const Text(
                    'Text size',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<double>(
                    segments: const [
                      ButtonSegment(
                        value: 1.0,
                        label: Text('Default'),
                      ),
                      ButtonSegment(
                        value: 1.15,
                        label: Text('Large'),
                      ),
                      ButtonSegment(
                        value: 1.3,
                        label: Text('Larger'),
                      ),
                    ],
                    selected: {_closestScale(controller.textScale)},
                    onSelectionChanged: (sel) {
                      if (sel.isNotEmpty) controller.setTextScale(sel.first);
                    },
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(sheetCtx),
                      child: const Text('Done'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

double _closestScale(double value) {
  if (value >= 1.23) return 1.3;
  if (value >= 1.08) return 1.15;
  return 1.0;
}

class NoticeBanner extends StatelessWidget {
  final String message;
  final StatusTone tone;
  final IconData? icon;
  final Widget? action;

  const NoticeBanner({
    super.key,
    required this.message,
    this.tone = StatusTone.info,
    this.icon,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color border, IconData defaultIcon) = switch (tone) {
      StatusTone.active => (
          AppColors.emeraldSoft,
          AppColors.emeraldDark,
          AppColors.emerald.withValues(alpha: 0.4),
          Icons.check_circle_outline_rounded,
        ),
      StatusTone.pending || StatusTone.warning => (
          AppColors.amberSoft,
          AppColors.amberDark,
          AppColors.amber.withValues(alpha: 0.4),
          Icons.warning_amber_rounded,
        ),
      StatusTone.error => (
          AppColors.roseSoft,
          AppColors.roseDark,
          AppColors.rose.withValues(alpha: 0.4),
          Icons.error_outline_rounded,
        ),
      StatusTone.info => (
          AppColors.tealSoft,
          AppColors.tealDark,
          AppColors.teal.withValues(alpha: 0.35),
          Icons.info_outline_rounded,
        ),
      StatusTone.neutral => (
          AppColors.surfaceMuted,
          AppColors.ink,
          AppColors.border,
          Icons.info_outline_rounded,
        ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon ?? defaultIcon, color: fg, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    color: fg,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
                if (action != null) ...[
                  const SizedBox(height: 8),
                  action!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final bool monospace;
  final Widget? trailing;

  const KeyValueRow({
    super.key,
    required this.label,
    required this.value,
    this.monospace = false,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final narrow = constraints.maxWidth < 300;
          final labelWidget = Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
          );
          final valueWidget = Text(
            value,
            textAlign: narrow ? TextAlign.left : TextAlign.right,
            style: monospace
                ? AppTheme.monoCode(fontSize: 14, color: AppColors.navyDark)
                : const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
          );

          if (narrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                labelWidget,
                const SizedBox(height: 3),
                Row(
                  children: [
                    Expanded(child: valueWidget),
                    ?trailing,
                  ],
                ),
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 148, child: labelWidget),
              const SizedBox(width: 12),
              Expanded(child: valueWidget),
              if (trailing != null) ...[
                const SizedBox(width: 6),
                trailing!,
              ],
            ],
          );
        },
      ),
    );
  }
}
