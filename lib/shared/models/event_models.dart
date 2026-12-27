import '../../core/constants/app_constants.dart';

class EventGroup {
  final String id;
  final String name;
  final String color;
  final int sortOrder;

  const EventGroup({
    required this.id,
    required this.name,
    required this.color,
    required this.sortOrder,
  });

  factory EventGroup.fromJson(Map<String, dynamic> json) {
    return EventGroup(
      id: (json['id'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      color: (json['color'] ?? 'navy').toString(),
      sortOrder: json['sort_order'] is int
          ? json['sort_order'] as int
          : int.tryParse('${json['sort_order']}') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'color': color,
        'sort_order': sortOrder,
      };
}

class IlcklEvent {
  final String id;
  final String slug;
  final String title;
  final String description;
  final String eventDate;
  final String startTime;
  final String endTime;
  final String venue;
  final bool isDefault;
  final String phase; // "before" | "during" | "after"
  final bool preRegOpen;
  final bool walkInOpen;
  final int? capacity;
  final List<EventGroup> groups;

  const IlcklEvent({
    required this.id,
    required this.slug,
    required this.title,
    required this.description,
    required this.eventDate,
    required this.startTime,
    required this.endTime,
    required this.venue,
    required this.isDefault,
    required this.phase,
    required this.preRegOpen,
    required this.walkInOpen,
    required this.capacity,
    required this.groups,
  });

  factory IlcklEvent.fromJson(Map<String, dynamic> json) {
    final rawGroups = json['groups'];
    final groups = rawGroups is List
        ? rawGroups
            .whereType<Map>()
            .map((g) => EventGroup.fromJson(Map<String, dynamic>.from(g)))
            .toList()
        : <EventGroup>[];
    groups.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return IlcklEvent(
      id: (json['id'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? 'ILCKL Event').toString(),
      description: (json['description'] ?? '').toString(),
      eventDate: (json['event_date'] ?? '').toString(),
      startTime: (json['start_time'] ?? '').toString(),
      endTime: (json['end_time'] ?? '').toString(),
      venue: (json['venue'] ?? 'ILCKL').toString(),
      isDefault: json['is_default'] == true,
      phase: (json['phase'] ?? 'before').toString().toLowerCase(),
      preRegOpen: json['pre_reg_open'] == true,
      walkInOpen: json['walk_in_open'] == true,
      capacity: json['capacity'] == null
          ? null
          : (json['capacity'] is int
              ? json['capacity'] as int
              : int.tryParse('${json['capacity']}')),
      groups: groups,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'description': description,
        'event_date': eventDate,
        'start_time': startTime,
        'end_time': endTime,
        'venue': venue,
        'is_default': isDefault,
        'phase': phase,
        'pre_reg_open': preRegOpen,
        'walk_in_open': walkInOpen,
        'capacity': capacity,
        'groups': groups.map((g) => g.toJson()).toList(),
      };

  String get identifier => slug.isNotEmpty ? slug : id;

  bool get isBefore => phase == 'before';
  bool get isDuring => phase == 'during';
  bool get isAfter => phase == 'after';

  bool get isRegistrationOpen {
    if (isBefore) return preRegOpen;
    if (isDuring) return walkInOpen;
    return false;
  }

  String get phaseLabel {
    if (isDuring) return 'Today — Walk-In';
    if (isAfter) return 'Concluded';
    return 'Upcoming';
  }

  String get actionLabel {
    if (isBefore) return preRegOpen ? 'Pre-Register' : 'Registration Closed';
    if (isDuring) return walkInOpen ? 'Walk-In Register' : 'Walk-In Closed';
    return 'Concluded';
  }

  String get webRegisterUrl => AppConstants.webEventRegisterUrl(identifier);
}

class TicketEventSummary {
  final String id;
  final String slug;
  final String title;
  final String eventDate;
  final String startTime;
  final String endTime;
  final String venue;

  const TicketEventSummary({
    required this.id,
    required this.slug,
    required this.title,
    required this.eventDate,
    required this.startTime,
    required this.endTime,
    required this.venue,
  });

  factory TicketEventSummary.fromJson(Map<String, dynamic> json) {
    return TicketEventSummary(
      id: (json['id'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      title: (json['title'] ?? 'ILCKL Event').toString(),
      eventDate: (json['event_date'] ?? '').toString(),
      startTime: (json['start_time'] ?? '').toString(),
      endTime: (json['end_time'] ?? '').toString(),
      venue: (json['venue'] ?? 'ILCKL').toString(),
    );
  }

  factory TicketEventSummary.fromEvent(IlcklEvent e) {
    return TicketEventSummary(
      id: e.id,
      slug: e.slug,
      title: e.title,
      eventDate: e.eventDate,
      startTime: e.startTime,
      endTime: e.endTime,
      venue: e.venue,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'title': title,
        'event_date': eventDate,
        'start_time': startTime,
        'end_time': endTime,
        'venue': venue,
      };
}

class MemberTicket {
  final String id;
  final String ticketCode;
  final String qrPayload;
  final String receiptToken;
  final String source; // "pre_reg" | "walk_in"
  final String status; // "registered" | "checked_in" | ...
  final String? checkedInAt;
  final String? certificateNumber;
  final String? certificateStatus;
  final TicketEventSummary event;

  const MemberTicket({
    required this.id,
    required this.ticketCode,
    required this.qrPayload,
    required this.receiptToken,
    required this.source,
    required this.status,
    required this.checkedInAt,
    required this.certificateNumber,
    required this.certificateStatus,
    required this.event,
  });

  factory MemberTicket.fromJson(Map<String, dynamic> json) {
    final eventRaw = json['event'];
    final eventMap = eventRaw is Map
        ? Map<String, dynamic>.from(eventRaw)
        : <String, dynamic>{};

    return MemberTicket(
      id: (json['id'] ?? '').toString(),
      ticketCode: (json['ticket_code'] ?? '').toString(),
      qrPayload: (json['qr_payload'] ?? '').toString(),
      receiptToken: (json['receipt_token'] ?? '').toString(),
      source: (json['source'] ?? 'pre_reg').toString(),
      status: (json['status'] ?? 'registered').toString(),
      checkedInAt: json['checked_in_at']?.toString(),
      certificateNumber: json['certificate_number']?.toString(),
      certificateStatus: json['certificate_status']?.toString(),
      event: TicketEventSummary.fromJson(eventMap),
    );
  }

  factory MemberTicket.fromReceipt(
    RegistrationReceipt receipt,
    IlcklEvent event,
  ) {
    return MemberTicket(
      id: receipt.id,
      ticketCode: receipt.ticketCode,
      qrPayload: receipt.qrPayload,
      receiptToken: receipt.receiptToken,
      source: receipt.source,
      status: receipt.status,
      checkedInAt: null,
      certificateNumber: null,
      certificateStatus: null,
      event: TicketEventSummary.fromEvent(event),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'ticket_code': ticketCode,
        'qr_payload': qrPayload,
        'receipt_token': receiptToken,
        'source': source,
        'status': status,
        'checked_in_at': checkedInAt,
        'certificate_number': certificateNumber,
        'certificate_status': certificateStatus,
        'event': event.toJson(),
      };

  bool get isCheckedIn => status.toLowerCase() == 'checked_in';

  bool get hasActiveCertificate =>
      certificateNumber != null &&
      certificateNumber!.trim().isNotEmpty &&
      (certificateStatus ?? '').toLowerCase() == 'active';

  String get sourceLabel => source == 'walk_in' ? 'Walk-In' : 'Pre-Registered';

  String get printableTicketUrl =>
      AppConstants.webPrintableTicketUrl(receiptToken);

  String? get certificateVerifyUrl =>
      hasActiveCertificate ? AppConstants.certVerifyUrl(certificateNumber!) : null;
}

class RegistrationReceipt {
  final String id;
  final String eventId;
  final String ticketCode;
  final String qrPayload;
  final String receiptToken;
  final String ticketUrl;
  final String source;
  final String status;

  const RegistrationReceipt({
    required this.id,
    required this.eventId,
    required this.ticketCode,
    required this.qrPayload,
    required this.receiptToken,
    required this.ticketUrl,
    required this.source,
    required this.status,
  });

  factory RegistrationReceipt.fromJson(Map<String, dynamic> json) {
    return RegistrationReceipt(
      id: (json['id'] ?? '').toString(),
      eventId: (json['event_id'] ?? '').toString(),
      ticketCode: (json['ticket_code'] ?? '').toString(),
      qrPayload: (json['qr_payload'] ?? '').toString(),
      receiptToken: (json['receipt_token'] ?? '').toString(),
      ticketUrl: (json['ticket_url'] ?? '').toString(),
      source: (json['source'] ?? 'pre_reg').toString(),
      status: (json['status'] ?? 'registered').toString(),
    );
  }
}

class EventsMeProfile {
  final String provider;
  final String userId;
  final String? email;
  final String? displayName;
  final String role;
  final String? roleSource;
  final int? supabaseAdminLevel;
  final bool isSupabaseAdmin;

  const EventsMeProfile({
    required this.provider,
    required this.userId,
    required this.email,
    required this.displayName,
    required this.role,
    required this.roleSource,
    required this.supabaseAdminLevel,
    required this.isSupabaseAdmin,
  });

  factory EventsMeProfile.fromJson(Map<String, dynamic> json) {
    return EventsMeProfile(
      provider: (json['provider'] ?? 'supabase').toString(),
      userId: (json['user_id'] ?? '').toString(),
      email: json['email']?.toString(),
      displayName: json['display_name']?.toString(),
      role: (json['role'] ?? 'member').toString().toLowerCase(),
      roleSource: json['role_source']?.toString(),
      supabaseAdminLevel: json['supabase_admin_level'] is int
          ? json['supabase_admin_level'] as int
          : int.tryParse('${json['supabase_admin_level'] ?? ''}'),
      isSupabaseAdmin: json['is_supabase_admin'] == true,
    );
  }

  bool get isStaffOrAdmin =>
      role == 'admin' || role == 'staff' || isSupabaseAdmin;
}

class EventRegistrationRequest {
  final String fullName;
  final String email;
  final String phone;
  final String organization;
  final String roleTitle;
  final String accessibilityNeeds;
  final String dietaryRequirements;

  const EventRegistrationRequest({
    required this.fullName,
    required this.email,
    required this.phone,
    this.organization = '',
    this.roleTitle = 'Member',
    this.accessibilityNeeds = '',
    this.dietaryRequirements = '',
  });

  Map<String, dynamic> toJson() => {
        'full_name': fullName.trim(),
        'email': email.trim().toLowerCase(),
        'phone': phone.trim(),
        'organization': organization.trim(),
        'role_title': roleTitle.trim(),
        'accessibility_needs': accessibilityNeeds.trim(),
        'dietary_requirements': dietaryRequirements.trim(),
        'website': '', // Honeypot MUST remain empty
      };
}
