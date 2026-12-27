import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/events_api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../shared/models/event_models.dart';
import '../../../shared/models/member_model.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';
import 'ticket_detail_screen.dart';

class EventDetailScreen extends StatefulWidget {
  final IlcklEvent event;
  final MemberModel member;
  final EventsApiService eventsApi;
  final MemberTicket? existingTicket;
  final ValueChanged<MemberTicket> onTicketCreated;
  final Future<void> Function() onRefreshTickets;

  const EventDetailScreen({
    super.key,
    required this.event,
    required this.member,
    required this.eventsApi,
    required this.existingTicket,
    required this.onTicketCreated,
    required this.onRefreshTickets,
  });

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _orgController;
  late final TextEditingController _roleController;
  late final TextEditingController _accessibilityController;
  late final TextEditingController _dietaryController;

  bool _submitting = false;
  String? _bannerError;
  StatusTone _bannerTone = StatusTone.error;
  Map<String, String> _fieldErrors = const {};
  MemberTicket? _ticket;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    _ticket = widget.existingTicket;
    _nameController = TextEditingController(text: widget.member.fullName);
    _emailController = TextEditingController(text: widget.member.email.toLowerCase());
    _phoneController = TextEditingController(text: widget.member.phoneNumber ?? '');
    _orgController = TextEditingController(text: AppConstants.orgShortName);
    _roleController = TextEditingController(text: 'Member');
    _accessibilityController = TextEditingController();
    _dietaryController = TextEditingController();
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _orgController.dispose();
    _roleController.dispose();
    _accessibilityController.dispose();
    _dietaryController.dispose();
    super.dispose();
  }

  void _startCooldown(int seconds) {
    _cooldownTimer?.cancel();
    setState(() => _cooldownSeconds = seconds);
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_cooldownSeconds <= 1) {
        timer.cancel();
        setState(() => _cooldownSeconds = 0);
      } else {
        setState(() => _cooldownSeconds -= 1);
      }
    });
  }

  Future<void> _submitRegistration() async {
    if (_cooldownSeconds > 0) return;

    setState(() {
      _bannerError = null;
      _fieldErrors = const {};
    });

    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _submitting = true);

    try {
      final receipt = await widget.eventsApi.registerForEvent(
        widget.event.identifier,
        EventRegistrationRequest(
          fullName: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          organization: _orgController.text,
          roleTitle: _roleController.text,
          accessibilityNeeds: _accessibilityController.text,
          dietaryRequirements: _dietaryController.text,
        ),
      );

      final createdTicket = MemberTicket.fromReceipt(receipt, widget.event);
      await widget.eventsApi.upsertCachedTicket(createdTicket);
      widget.onTicketCreated(createdTicket);

      if (!mounted) return;
      setState(() {
        _ticket = createdTicket;
        _submitting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registered! Ticket ${createdTicket.ticketCode} ready.'),
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TicketDetailScreen(ticket: createdTicket),
        ),
      );
    } on EventsApiException catch (e) {
      if (!mounted) return;

      if (e.isDuplicate) {
        setState(() {
          _bannerTone = StatusTone.info;
          _bannerError =
              'You are already registered for this event. Checking your existing ticket…';
        });
        await _lookupExistingTicket();
      } else if (e.isRateLimited) {
        _startCooldown(e.retryAfterSeconds ?? 60);
        setState(() {
          _bannerTone = StatusTone.warning;
          _bannerError = e.message;
        });
      } else if (e.isValidationError) {
        setState(() {
          _bannerTone = StatusTone.error;
          _bannerError = 'Please review the highlighted fields below.';
          _fieldErrors = e.fieldErrors;
        });
      } else if (e.isFull) {
        setState(() {
          _bannerTone = StatusTone.warning;
          _bannerError = 'Event has reached full capacity.';
        });
      } else {
        setState(() {
          _bannerTone = StatusTone.error;
          _bannerError = e.message;
        });
      }
      setState(() => _submitting = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _bannerTone = StatusTone.error;
        _bannerError = e.toString();
        _submitting = false;
      });
    }
  }

  Future<void> _lookupExistingTicket() async {
    try {
      final result = await widget.eventsApi.getMyTicketsWithCache();
      await widget.onRefreshTickets();
      if (!mounted) return;
      MemberTicket? match;
      for (final t in result.tickets) {
        if (t.event.id == widget.event.id || t.event.slug == widget.event.slug) {
          match = t;
          break;
        }
      }
      if (match != null) {
        setState(() {
          _ticket = match;
          _bannerError = null;
        });
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TicketDetailScreen(ticket: match!)),
        );
      } else {
        setState(() {
          _bannerTone = StatusTone.info;
          _bannerError =
              'An existing registration was found. Visit My Tickets or open events.ilckl.org.my/my-ticket to view it.';
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final hasTicket = _ticket != null;

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            tooltip: 'Open on Events Portal',
            onPressed: () => AppConstants.openExternalUrl(event.webRegisterUrl),
            icon: const Icon(Icons.open_in_new_rounded),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Event Hero Summary Card
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.35),
                    ),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StatusBadge.fromEventPhase(
                            event.phase,
                            open: event.isRegistrationOpen,
                          ),
                          if (hasTicket)
                            StatusBadge(
                              label: _ticket!.isCheckedIn
                                  ? 'Attended'
                                  : 'Registered · ${_ticket!.ticketCode}',
                              tone: StatusTone.active,
                              icon: Icons.check_circle_rounded,
                              compact: true,
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        event.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _heroLine(
                        Icons.calendar_today_rounded,
                        DateFormatUtils.formatFullEventDate(event.eventDate),
                      ),
                      const SizedBox(height: 8),
                      _heroLine(
                        Icons.schedule_rounded,
                        DateFormatUtils.formatEventTimeRange(
                          event.startTime,
                          event.endTime,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _heroLine(Icons.location_on_outlined, event.venue),
                      if (event.capacity != null) ...[
                        const SizedBox(height: 8),
                        _heroLine(
                          Icons.groups_outlined,
                          'Capacity: ${event.capacity} participants',
                        ),
                      ],
                    ],
                  ),
                ),

                if (event.description.isNotEmpty || event.groups.isNotEmpty) ...[
                  const SizedBox(height: 18),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'About this event',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyDark,
                            ),
                          ),
                          if (event.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              event.description,
                              style: const TextStyle(
                                fontSize: 14.5,
                                height: 1.55,
                                color: AppColors.ink,
                              ),
                            ),
                          ],
                          if (event.groups.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final g in event.groups)
                                  Chip(
                                    label: Text(g.name),
                                    backgroundColor: AppColors.navySoft,
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                // Registration / Ticket Card
                if (hasTicket)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          NoticeBanner(
                            message:
                                'You are registered for this event. Ticket ${_ticket!.ticketCode} is ready for check-in.',
                            tone: StatusTone.active,
                            icon: Icons.check_circle_rounded,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TicketDetailScreen(ticket: _ticket!),
                                ),
                              );
                            },
                            icon: const Icon(Icons.qr_code_2_rounded, size: 20),
                            label: const Text('Open Ticket & QR Code'),
                          ),
                        ],
                      ),
                    ),
                  )
                else if (!event.isRegistrationOpen)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: NoticeBanner(
                        message: event.isAfter
                            ? 'This event has concluded and registration is closed.'
                            : event.isDuring
                                ? 'Walk-in registration is currently closed for this event.'
                                : 'Pre-registration is currently closed for this event.',
                        tone: StatusTone.neutral,
                        icon: Icons.lock_outline_rounded,
                      ),
                    ),
                  )
                else
                  _buildNativeRegistrationForm(event),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNativeRegistrationForm(IlcklEvent event) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                event.actionLabel,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyDark,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Prefilled from your ILCKL profile. Check your details and add any accessibility or dietary requirements.',
                style: TextStyle(fontSize: 13.5, color: AppColors.inkMuted),
              ),
              const SizedBox(height: 18),
              if (_bannerError != null) ...[
                NoticeBanner(
                  message: _bannerError!,
                  tone: _bannerTone,
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Full name *',
                  prefixIcon: const Icon(Icons.person_outline_rounded),
                  errorText: _fieldErrors['full_name'],
                ),
                validator: (v) {
                  final len = (v ?? '').trim().length;
                  if (len < 2 || len > 150) {
                    return 'Enter 2 to 150 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Member email (linked automatically) *',
                  prefixIcon: const Icon(Icons.email_outlined),
                  helperText:
                      'Synced to your account so your ticket appears in My Tickets.',
                  errorText: _fieldErrors['email'],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Phone number *',
                  hintText: '012-3456789',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  errorText: _fieldErrors['phone'],
                ),
                validator: (v) {
                  final len = (v ?? '').trim().length;
                  if (len < 7 || len > 40) {
                    return 'Enter a valid phone number (7–40 characters)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, c) {
                  final orgField = TextFormField(
                    controller: _orgController,
                    maxLength: 160,
                    decoration: InputDecoration(
                      labelText: 'Organization (optional)',
                      counterText: '',
                      errorText: _fieldErrors['organization'],
                    ),
                  );
                  final roleField = TextFormField(
                    controller: _roleController,
                    maxLength: 120,
                    decoration: InputDecoration(
                      labelText: 'Role / title (optional)',
                      counterText: '',
                      errorText: _fieldErrors['role_title'],
                    ),
                  );
                  if (c.maxWidth >= 520) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: orgField),
                        const SizedBox(width: 14),
                        Expanded(child: roleField),
                      ],
                    );
                  }
                  return Column(
                    children: [orgField, const SizedBox(height: 14), roleField],
                  );
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _accessibilityController,
                maxLines: 3,
                maxLength: 500,
                decoration: InputDecoration(
                  labelText: 'Accessibility needs (optional)',
                  hintText: 'e.g. Wheelchair space, BIM interpreter, large print handouts',
                  alignLabelWithHint: true,
                  prefixIcon: const Icon(Icons.accessibility_new_rounded),
                  errorText: _fieldErrors['accessibility_needs'],
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dietaryController,
                maxLength: 250,
                decoration: InputDecoration(
                  labelText: 'Dietary requirements (optional)',
                  hintText: 'e.g. Vegetarian, Halal, no nuts',
                  prefixIcon: const Icon(Icons.restaurant_outlined),
                  errorText: _fieldErrors['dietary_requirements'],
                ),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                onPressed:
                    (_submitting || _cooldownSeconds > 0) ? null : _submitRegistration,
                icon: _submitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.how_to_reg_rounded, size: 20),
                label: Text(
                  _cooldownSeconds > 0
                      ? 'Please wait ${_cooldownSeconds}s'
                      : _submitting
                          ? 'Registering…'
                          : event.actionLabel,
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () =>
                    AppConstants.openExternalUrl(event.webRegisterUrl),
                icon: const Icon(Icons.open_in_new_rounded, size: 16),
                label: const Text('Or register on events.ilckl.org.my'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _heroLine(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppColors.goldLight),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.92),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
