import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/event_models.dart';
import '../../../shared/widgets/pass_card_widgets.dart';

class TicketDetailScreen extends StatelessWidget {
  final MemberTicket ticket;

  const TicketDetailScreen({
    super.key,
    required this.ticket,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Event Ticket & QR'),
        actions: [
          if (ticket.receiptToken.isNotEmpty)
            IconButton(
              tooltip: 'Open printable ticket',
              onPressed: () => AppConstants.openExternalUrl(
                ticket.printableTicketUrl,
              ),
              icon: const Icon(Icons.print_outlined),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TicketStubCard(
                  ticket: ticket,
                  onOpenPrintable: ticket.receiptToken.isNotEmpty
                      ? () => AppConstants.openExternalUrl(
                            ticket.printableTicketUrl,
                          )
                      : null,
                  onVerifyCert: ticket.hasActiveCertificate
                      ? () => AppConstants.openExternalUrl(
                            ticket.certificateVerifyUrl!,
                          )
                      : null,
                  onOpenAllCerts: () => AppConstants.openExternalUrl(
                    AppConstants.webMyCertsUrl,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Show this QR code or ticket code at the check-in desk. Your ticket is cached on this device for offline access.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12.5, color: AppColors.inkMuted, height: 1.45),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
