import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../shared/models/member_model.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';
import '../../../shared/widgets/pass_card_widgets.dart';
import '../services/membership_card_service.dart';

class MembershipCardScreen extends StatefulWidget {
  final MemberModel member;
  final bool embedded;

  const MembershipCardScreen({
    super.key,
    required this.member,
    this.embedded = false,
  });

  @override
  State<MembershipCardScreen> createState() => _MembershipCardScreenState();
}

class _MembershipCardScreenState extends State<MembershipCardScreen> {
  bool generatingPdf = false;

  Future<void> generatePdf() async {
    try {
      setState(() => generatingPdf = true);
      await MembershipCardService().printCard(widget.member);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not generate PDF: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => generatingPdf = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final member = widget.member;
    final membershipNo = member.membershipNo ?? 'PENDING APPROVAL';

    final content = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 780;

              final passWidget = ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: MembershipDigitalCard(
                  member: member,
                  showQr: true,
                ),
              );

              final infoPanel = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Card credentials',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(height: 12),
                          const Divider(),
                          KeyValueRow(
                            label: 'Full name',
                            value: member.displayNameWithTitle,
                          ),
                          const Divider(),
                          KeyValueRow(
                            label: 'Membership no',
                            value: membershipNo,
                            monospace: member.membershipNo != null,
                          ),
                          const Divider(),
                          KeyValueRow(
                            label: 'IC number',
                            value: member.icNumber ?? '—',
                          ),
                          const Divider(),
                          KeyValueRow(
                            label: 'Type',
                            value: member.membershipType ?? 'Ahli Biasa',
                          ),
                          const Divider(),
                          KeyValueRow(
                            label: 'OKU category',
                            value: member.okuCategory ?? '—',
                          ),
                          const Divider(),
                          KeyValueRow(
                            label: 'Registered',
                            value: DateFormatUtils.formatDisplayDate(
                              member.registrationDate,
                            ),
                          ),
                          const Divider(),
                          KeyValueRow(
                            label: 'Valid until',
                            value: DateFormatUtils.formatDisplayDate(
                              member.expiryDate,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => showQrScanModal(
                            context,
                            title: 'Membership QR',
                            subtitle: member.fullName,
                            qrData: member.qrData,
                            codeLabel: membershipNo,
                            semanticLabel:
                                'Membership QR code for $membershipNo',
                          ),
                          icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                          label: const Text('Enlarge QR'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: generatingPdf ? null : generatePdf,
                          icon: generatingPdf
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.picture_as_pdf_outlined, size: 20),
                          label: Text(
                            generatingPdf ? 'Preparing…' : 'Print / PDF',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const NoticeBanner(
                    message:
                        'Present this membership pass for ILCKL member verification. For DET events, use your event ticket QR inside the Events tab.',
                    tone: StatusTone.info,
                  ),
                ],
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 5, child: Center(child: passWidget)),
                    const SizedBox(width: 28),
                    Expanded(flex: 6, child: infoPanel),
                  ],
                );
              }

              return Column(
                children: [
                  passWidget,
                  const SizedBox(height: 22),
                  infoPanel,
                ],
              );
            },
          ),
        ),
      ),
    );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(title: const Text('Membership Card')),
      body: content,
    );
  }
}
