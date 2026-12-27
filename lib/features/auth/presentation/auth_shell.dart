import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';

/// Shared responsive authentication layout:
/// - Desktop / wide web (>= 920px): authoritative ILCKL Navy split panel + clean form panel
/// - Mobile / narrow: crisp branded header strip + form card
class AuthShell extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final bool showBackButton;
  final double formMaxWidth;
  final Widget? footer;

  const AuthShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.child,
    this.showBackButton = false,
    this.formMaxWidth = 460,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 920;
        if (wide) {
          return Scaffold(
            backgroundColor: AppColors.canvas,
            body: Row(
              children: [
                const Expanded(
                  flex: 5,
                  child: _BrandSidePanel(),
                ),
                Expanded(
                  flex: 6,
                  child: SafeArea(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              if (showBackButton)
                                TextButton.icon(
                                  onPressed: () => Navigator.maybePop(context),
                                  icon: const Icon(Icons.arrow_back_rounded, size: 18),
                                  label: const Text('Back'),
                                ),
                              const Spacer(),
                              const AccessibilityQuickButton(),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(32, 8, 32, 32),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: formMaxWidth),
                                child: _FormContainer(
                                  title: title,
                                  subtitle: subtitle,
                                  footer: footer,
                                  child: child,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile / narrow layout
        return Scaffold(
          backgroundColor: AppColors.canvas,
          body: SafeArea(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 18),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.navyDark, AppColors.navy],
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          if (showBackButton)
                            IconButton(
                              tooltip: 'Back',
                              onPressed: () => Navigator.maybePop(context),
                              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                            )
                          else
                            const SizedBox(width: 48),
                          const Spacer(),
                          const AccessibilityQuickButton(iconColor: Colors.white),
                        ],
                      ),
                      const SizedBox(height: 2),
                      const IlcklLogo(
                        height: 46,
                        framed: true,
                        framePadding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        AppConstants.orgMalayName,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(18, 22, 18, 28),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: formMaxWidth),
                        child: _FormContainer(
                          title: title,
                          subtitle: subtitle,
                          footer: footer,
                          child: child,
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
    );
  }
}

class _FormContainer extends StatelessWidget {
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? footer;

  const _FormContainer({
    required this.title,
    required this.subtitle,
    required this.child,
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(title, style: textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text(subtitle, style: textTheme.bodyMedium),
                const SizedBox(height: 24),
                child,
              ],
            ),
          ),
        ),
        if (footer != null) ...[
          const SizedBox(height: 16),
          footer!,
        ],
      ],
    );
  }
}

class _BrandSidePanel extends StatelessWidget {
  const _BrandSidePanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navyDark,
            AppColors.navy,
            Color(0xFF0A4D5E),
          ],
          stops: [0.0, 0.58, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -120,
            top: -100,
            child: Container(
              width: 340,
              height: 340,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.teal.withValues(alpha: 0.25),
                  width: 48,
                ),
              ),
            ),
          ),
          Positioned(
            left: -90,
            bottom: -110,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.gold.withValues(alpha: 0.16),
                  width: 2,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(44, 48, 44, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const IlcklLogo(
                    height: 58,
                    framed: true,
                    framePadding: EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  ),
                  const Spacer(),
                  const RosRegistrationTag(darkSurface: true),
                  const SizedBox(height: 18),
                  const Text(
                    'Independent living,\nconnected membership.',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.12,
                      letterSpacing: -0.8,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Access your digital ILCKL membership card, register for Disability Equality Training (DET) workshops, and keep your event QR tickets ready offline.',
                    style: TextStyle(
                      fontSize: 15.5,
                      height: 1.55,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                  const SizedBox(height: 32),
                  const _BenefitLine(
                    icon: Icons.badge_outlined,
                    title: 'Digital Membership Pass',
                    body: 'Instant QR verification and downloadable PDF card.',
                  ),
                  const SizedBox(height: 14),
                  const _BenefitLine(
                    icon: Icons.event_available_outlined,
                    title: 'DET Events & QR Tickets',
                    body: 'One-tap pre-registration and offline PAR-XXXXXX tickets.',
                  ),
                  const SizedBox(height: 14),
                  const _BenefitLine(
                    icon: Icons.workspace_premium_outlined,
                    title: 'Verified Certificates',
                    body: 'Track attendance in MYT and open issued DET certificates.',
                  ),
                  const Spacer(),
                  Text(
                    '${AppConstants.orgMalayName} · ${AppConstants.orgRegNo}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitLine extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;

  const _BenefitLine({
    required this.icon,
    required this.title,
    required this.body,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.goldLight.withValues(alpha: 0.3)),
          ),
          child: Icon(icon, color: AppColors.goldLight, size: 20),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                body,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
