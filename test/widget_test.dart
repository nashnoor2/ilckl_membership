import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ilckl_membership/core/constants/app_constants.dart';
import 'package:ilckl_membership/core/theme/app_theme.dart';
import 'package:ilckl_membership/core/utils/date_format_utils.dart';
import 'package:ilckl_membership/shared/models/event_models.dart';
import 'package:ilckl_membership/shared/models/member_model.dart';
import 'package:ilckl_membership/shared/widgets/pass_card_widgets.dart';

void main() {
  group('MemberModel', () {
    test('parses schema fields and admin level safely', () {
      final m = MemberModel.fromJson({
        'id': 'm-1',
        'user_id': 'u-1',
        'membership_no': 'ILCKL-0042',
        'full_name': 'AINA BINTI HASSAN',
        'ic_number': '900101-14-5678',
        'email': 'aina@example.com',
        'phone_number': '012-3456789',
        'address': 'KUALA LUMPUR',
        'oku_category': 'PHYSICAL',
        'membership_types': {'name': 'Ahli Biasa'},
        'membership_status': 'Active',
        'registration_date': '2026-01-15',
        'expiry_date': '2027-01-15',
        'title': 'Ms',
        'gender': 'Female',
        'nationality': 'Malaysian',
        'date_of_birth': 'invalid-date',
        'is_admin': 2,
      });

      expect(m.membershipNo, 'ILCKL-0042');
      expect(m.membershipType, 'Ahli Biasa');
      expect(m.isActive, isTrue);
      expect(m.isAdmin, isTrue);
      expect(m.dateOfBirth, isNull);
      expect(m.initials, 'AB');
      expect(m.displayNameWithTitle, 'Ms AINA BINTI HASSAN');
    });
  });

  group('DET Event models & MYT formatting', () {
    test('computes registration states across event phases', () {
      final upcoming = IlcklEvent.fromJson({
        'id': 'evt-1',
        'slug': 'det-workshop-upcoming',
        'title': 'Disability Equality Training Workshop',
        'event_date': '2027-01-03',
        'start_time': '09:30',
        'end_time': '12:30',
        'venue': 'ILCKL Training Hall',
        'phase': 'before',
        'pre_reg_open': true,
        'walk_in_open': false,
        'capacity': 50,
      });
      expect(upcoming.isRegistrationOpen, isTrue);
      expect(upcoming.actionLabel, 'Pre-Register');
      expect(
        upcoming.webRegisterUrl,
        '${AppConstants.eventsBaseUrl}/events/det-workshop-upcoming/register',
      );

      final today = IlcklEvent.fromJson({
        'id': 'evt-2',
        'slug': 'det-today',
        'title': 'Walk-In Session',
        'phase': 'during',
        'pre_reg_open': false,
        'walk_in_open': true,
      });
      expect(today.isRegistrationOpen, isTrue);
      expect(today.actionLabel, 'Walk-In Register');

      final concluded = IlcklEvent.fromJson({
        'id': 'evt-3',
        'slug': 'det-past',
        'title': 'Past Session',
        'phase': 'after',
        'pre_reg_open': true,
        'walk_in_open': true,
      });
      expect(concluded.isRegistrationOpen, isFalse);
      expect(concluded.actionLabel, 'Concluded');
    });

    test('honeypot website field is always empty string', () {
      const req = EventRegistrationRequest(
        fullName: 'Aina Binti Hassan',
        email: 'AINA@Example.com',
        phone: '012-3456789',
        dietaryRequirements: 'Vegetarian',
      );
      final json = req.toJson();
      expect(json['website'], '');
      expect(json['email'], 'aina@example.com');
    });

    test('MemberTicket parses certificate & MYT timestamp correctly', () {
      final ticket = MemberTicket.fromJson({
        'id': 'reg-1',
        'ticket_code': 'PAR-7K3M9X',
        'qr_payload': 'v1.abc.def',
        'receipt_token': 'rcpt1.xyz.123',
        'source': 'pre_reg',
        'status': 'checked_in',
        'checked_in_at': '2027-01-03T01:42:10.000Z',
        'certificate_number': 'DET-2027-0001',
        'certificate_status': 'active',
        'event': {
          'id': 'evt-1',
          'slug': 'det-workshop-upcoming',
          'title': 'Disability Equality Training Workshop',
          'event_date': '2027-01-03',
          'start_time': '09:30',
          'end_time': '12:30',
          'venue': 'ILCKL Training Hall',
        },
      });

      expect(ticket.isCheckedIn, isTrue);
      expect(ticket.hasActiveCertificate, isTrue);
      expect(
        ticket.certificateVerifyUrl,
        'https://det.ilckl.org.my/verify/DET-2027-0001',
      );
      expect(
        DateFormatUtils.formatMytTimestampString(ticket.checkedInAt),
        contains('9:42 AM MYT'),
      );
    });
  });

  testWidgets('TicketStubCard renders ticket code, QR, and certificate CTA',
      (tester) async {
    final ticket = MemberTicket.fromJson({
      'id': 'reg-1',
      'ticket_code': 'PAR-7K3M9X',
      'qr_payload': 'v1.samplepayload.signature',
      'receipt_token': 'rcpt1.sample.token',
      'source': 'pre_reg',
      'status': 'checked_in',
      'checked_in_at': '2027-01-03T01:42:10.000Z',
      'certificate_number': 'DET-2027-0001',
      'certificate_status': 'active',
      'event': {
        'id': 'evt-1',
        'slug': 'det-workshop-upcoming',
        'title': 'Disability Equality Training Workshop',
        'event_date': '2027-01-03',
        'start_time': '09:30',
        'end_time': '12:30',
        'venue': 'ILCKL Training Hall',
      },
    });

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: TicketStubCard(
              ticket: ticket,
              onVerifyCert: () {},
              onOpenPrintable: () {},
            ),
          ),
        ),
      ),
    );

    expect(find.text('PAR-7K3M9X'), findsOneWidget);
    expect(find.text('ATTENDED / CHECKED IN'), findsOneWidget);
    expect(find.text('View Certificate'), findsOneWidget);
    expect(find.text('Open Printable Ticket'), findsOneWidget);
  });
}
