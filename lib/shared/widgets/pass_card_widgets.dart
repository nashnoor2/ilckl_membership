import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_format_utils.dart';
import '../models/event_models.dart';
import '../models/member_model.dart';
import 'ilckl_brand_widgets.dart';

Future<void> showQrScanModal(
  BuildContext context, {
  required String title,
  required String subtitle,
  required String qrData,
  required String codeLabel,
  required String semanticLabel,
}) {
  return showDialog<void>(
    context: context,
    barrierColor: Colors.black.withValues(alpha: 0.78),
    builder: (ctx) {
      return Dialog(
        backgroundColor: Colors.white,
        insetPadding: const EdgeInsets.all(20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.inkMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close QR code',
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close_rounded, color: AppColors.navyDark),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.navyDark, width: 2),
                  ),
                  child: Semantics(
                    image: true,
                    label: semanticLabel,
                    child: QrImageView(
                      data: qrData,
                      version: QrVersions.auto,
                      size: 240,
                      backgroundColor: Colors.white,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.navyDark,
                      ),
                      dataModuleStyle: const QrDataModuleStyle(
                        dataModuleShape: QrDataModuleShape.square,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SelectableText(
                  codeLabel,
                  style: AppTheme.monoCode(fontSize: 20, color: AppColors.navyDark),
                ),
                const SizedBox(height: 8),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.light_mode_outlined, size: 15, color: AppColors.inkMuted),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Turn up screen brightness for faster scanning at the desk.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: AppColors.inkMuted),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: codeLabel));
                          if (ctx.mounted) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              SnackBar(content: Text('Copied $codeLabel')),
                            );
                          }
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy code'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(ctx),
                        child: const Text('Close'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// Signature Digital ILCKL Membership Card with custom-painted emblem arc texture.
class MembershipDigitalCard extends StatelessWidget {
  final MemberModel member;
  final bool showQr;
  final VoidCallback? onQrTap;

  const MembershipDigitalCard({
    super.key,
    required this.member,
    this.showQr = true,
    this.onQrTap,
  });

  @override
  Widget build(BuildContext context) {
    final membershipNo = member.membershipNo ?? 'PENDING APPROVAL';
    final statusColor = member.isActive
        ? AppColors.emerald
        : member.membershipStatus.toLowerCase() == 'pending'
            ? AppColors.amber
            : AppColors.rose;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navyDark,
            AppColors.navy,
            Color(0xFF0A4B5C),
          ],
          stops: [0.0, 0.58, 1.0],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.45),
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDark.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: CustomPaint(
          painter: _CardArcPainter(),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header strip
                Row(
                  children: [
                    const IlcklMark(size: 46),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'ILCKL MEMBERSHIP',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                              color: AppColors.goldLight,
                            ),
                          ),
                          Text(
                            AppConstants.orgFullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: statusColor.withValues(alpha: 0.7)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: statusColor == AppColors.emerald
                                  ? const Color(0xFF34D399)
                                  : statusColor == AppColors.amber
                                      ? AppColors.goldLight
                                      : const Color(0xFFFB7185),
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            member.membershipStatus.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Identity row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.goldLight, width: 2.2),
                        color: AppColors.navyDark,
                      ),
                      child: ClipOval(
                        child: member.profilePhoto != null &&
                                member.profilePhoto!.isNotEmpty
                            ? Image.network(
                                member.profilePhoto!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => Center(
                                  child: Text(
                                    member.initials,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                              )
                            : Center(
                                child: Text(
                                  member.initials,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.displayNameWithTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            member.membershipType ?? 'Ahli Biasa',
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 22),

                // Gold rule
                Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.gold.withValues(alpha: 0.65),
                        Colors.white.withValues(alpha: 0.12),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Membership number & expiry
                Wrap(
                  spacing: 24,
                  runSpacing: 12,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'MEMBER NUMBER',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: Colors.white.withValues(alpha: 0.68),
                          ),
                        ),
                        const SizedBox(height: 3),
                        SelectableText(
                          membershipNo,
                          style: AppTheme.monoCode(
                            fontSize: 16,
                            color: AppColors.goldLight,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'VALID UNTIL',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.1,
                            color: Colors.white.withValues(alpha: 0.68),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          DateFormatUtils.formatDisplayDate(member.expiryDate),
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                if (showQr) ...[
                  const SizedBox(height: 22),
                  Center(
                    child: InkWell(
                      onTap: onQrTap ??
                          () => showQrScanModal(
                                context,
                                title: 'Membership QR',
                                subtitle: member.fullName,
                                qrData: member.qrData,
                                codeLabel: membershipNo,
                                semanticLabel:
                                    'Membership QR code for $membershipNo',
                              ),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.gold.withValues(alpha: 0.55),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Semantics(
                              image: true,
                              label: 'Membership QR code for $membershipNo',
                              child: QrImageView(
                                data: member.qrData,
                                version: QrVersions.auto,
                                size: 170,
                                backgroundColor: Colors.white,
                                eyeStyle: const QrEyeStyle(
                                  eyeShape: QrEyeShape.square,
                                  color: AppColors.navyDark,
                                ),
                                dataModuleStyle: const QrDataModuleStyle(
                                  dataModuleShape: QrDataModuleShape.square,
                                  color: Colors.black,
                                ),
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.zoom_out_map_rounded,
                                    size: 13, color: AppColors.inkMuted),
                                SizedBox(width: 4),
                                Text(
                                  'Tap to enlarge',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.inkMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppConstants.orgRegNo,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                        color: Colors.white.withValues(alpha: 0.72),
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    Text(
                      member.okuCategory != null && member.okuCategory!.isNotEmpty
                          ? 'OKU · ${member.okuCategory!.toUpperCase()}'
                          : 'ILCKL MEMBER',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                        color: AppColors.goldLight.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CardArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 36
      ..color = const Color(0xFF00A8AD).withValues(alpha: 0.14);

    canvas.drawCircle(
      Offset(size.width * 0.92, size.height * 0.14),
      size.width * 0.42,
      arcPaint,
    );

    final goldArc = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = AppColors.gold.withValues(alpha: 0.22);

    canvas.drawCircle(
      Offset(size.width * 0.08, size.height * 0.96),
      size.width * 0.34,
      goldArc,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Signature DET Event Ticket Pass with perforated tear-line and white QR quiet zone.
class TicketStubCard extends StatelessWidget {
  final MemberTicket ticket;
  final VoidCallback? onOpenPrintable;
  final VoidCallback? onVerifyCert;
  final VoidCallback? onOpenAllCerts;

  const TicketStubCard({
    super.key,
    required this.ticket,
    this.onOpenPrintable,
    this.onVerifyCert,
    this.onOpenAllCerts,
  });

  @override
  Widget build(BuildContext context) {
    final checkedIn = ticket.isCheckedIn;
    final headerColor = checkedIn ? AppColors.emeraldDark : AppColors.navy;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: checkedIn
              ? AppColors.emerald.withValues(alpha: 0.45)
              : AppColors.border,
          width: 1.4,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navyDark.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Top dark band
          Container(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            checkedIn
                                ? Icons.check_circle_rounded
                                : Icons.confirmation_number_rounded,
                            size: 14,
                            color: checkedIn
                                ? const Color(0xFFA7F3D0)
                                : AppColors.goldLight,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            checkedIn ? 'ATTENDED / CHECKED IN' : ticket.sourceLabel.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.7,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'DET EVENT',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                        color: Colors.white.withValues(alpha: 0.75),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  ticket.event.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 12),
                _darkInfoLine(
                  Icons.calendar_today_rounded,
                  DateFormatUtils.formatFullEventDate(ticket.event.eventDate),
                ),
                const SizedBox(height: 6),
                _darkInfoLine(
                  Icons.schedule_rounded,
                  DateFormatUtils.formatEventTimeRange(
                    ticket.event.startTime,
                    ticket.event.endTime,
                  ),
                ),
                const SizedBox(height: 6),
                _darkInfoLine(
                  Icons.location_on_outlined,
                  ticket.event.venue,
                ),
              ],
            ),
          ),

          // Perforated tear divider
          SizedBox(
            height: 28,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: CustomPaint(
                    size: const Size(double.infinity, 2),
                    painter: _DashedLinePainter(color: AppColors.border),
                  ),
                ),
                Positioned(
                  left: -14,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                  ),
                ),
                Positioned(
                  right: -14,
                  child: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: Theme.of(context).scaffoldBackgroundColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // QR + Ticket Code section
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 6, 22, 22),
            child: Column(
              children: [
                if (ticket.qrPayload.isNotEmpty)
                  InkWell(
                    onTap: () => showQrScanModal(
                      context,
                      title: 'Event Check-In QR',
                      subtitle: ticket.event.title,
                      qrData: ticket.qrPayload,
                      codeLabel: ticket.ticketCode,
                      semanticLabel:
                          'Event ticket QR code for ${ticket.ticketCode}',
                    ),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.navyDark, width: 1.8),
                      ),
                      child: Semantics(
                        image: true,
                        label: 'Event ticket QR code for ${ticket.ticketCode}',
                        child: QrImageView(
                          data: ticket.qrPayload,
                          version: QrVersions.auto,
                          size: 204,
                          backgroundColor: Colors.white,
                          eyeStyle: const QrEyeStyle(
                            eyeShape: QrEyeShape.square,
                            color: AppColors.navyDark,
                          ),
                          dataModuleStyle: const QrDataModuleStyle(
                            dataModuleShape: QrDataModuleShape.square,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  const NoticeBanner(
                    message: 'QR payload unavailable. Use your ticket code below at the desk.',
                    tone: StatusTone.warning,
                  ),
                const SizedBox(height: 10),
                const Text(
                  'Tap QR code to enlarge for scanning',
                  style: TextStyle(fontSize: 12.5, color: AppColors.inkMuted),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.canvas,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TICKET CODE',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                                color: AppColors.inkMuted,
                              ),
                            ),
                            const SizedBox(height: 2),
                            SelectableText(
                              ticket.ticketCode,
                              style: AppTheme.monoCode(
                                fontSize: 22,
                                color: AppColors.navyDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: 'Copy ticket code',
                        onPressed: () async {
                          await Clipboard.setData(
                            ClipboardData(text: ticket.ticketCode),
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Copied ${ticket.ticketCode}'),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.copy_rounded, size: 20),
                      ),
                    ],
                  ),
                ),

                if (checkedIn && ticket.checkedInAt != null) ...[
                  const SizedBox(height: 14),
                  NoticeBanner(
                    message:
                        'Checked in on ${DateFormatUtils.formatMytTimestampString(ticket.checkedInAt)}',
                    tone: StatusTone.active,
                    icon: Icons.verified_rounded,
                  ),
                ],

                if (ticket.hasActiveCertificate) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.goldSoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.workspace_premium_rounded,
                              color: Color(0xFF785800),
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Certificate Issued',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF5A3E00),
                              ),
                            ),
                            const Spacer(),
                            SelectableText(
                              ticket.certificateNumber!,
                              style: AppTheme.monoCode(
                                fontSize: 12,
                                color: const Color(0xFF5A3E00),
                                letterSpacing: 0.6,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 10,
                          runSpacing: 8,
                          children: [
                            if (onVerifyCert != null)
                              FilledButton.icon(
                                onPressed: onVerifyCert,
                                icon: const Icon(Icons.open_in_new_rounded, size: 17),
                                label: const Text('View Certificate'),
                              ),
                            if (onOpenAllCerts != null)
                              OutlinedButton(
                                onPressed: onOpenAllCerts,
                                child: const Text('All Certificates'),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],

                if (onOpenPrintable != null && ticket.receiptToken.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onOpenPrintable,
                      icon: const Icon(Icons.print_outlined, size: 19),
                      label: const Text('Open Printable Ticket'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _darkInfoLine(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.goldLight),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.white.withValues(alpha: 0.92),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  final Color color;

  const _DashedLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5;
    const dashWidth = 7.0;
    const dashGap = 6.0;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(x + dashWidth, 0), paint);
      x += dashWidth + dashGap;
    }
  }

  @override
  bool shouldRepaint(covariant _DashedLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
