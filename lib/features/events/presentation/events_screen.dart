import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/events_api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../shared/models/event_models.dart';
import '../../../shared/models/member_model.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';
import 'event_detail_screen.dart';
import 'ticket_detail_screen.dart';

class EventsScreen extends StatefulWidget {
  final MemberModel member;
  final EventsApiService eventsApi;
  final List<IlcklEvent> events;
  final bool eventsLoading;
  final String? eventsError;
  final List<MemberTicket> tickets;
  final bool ticketsLoading;
  final bool ticketsFromCache;
  final String? ticketsWarning;
  final String? ticketsError;
  final bool isStaffOrAdmin;
  final int initialSubTab;
  final ValueChanged<int> onSubTabChanged;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onRefreshTickets;
  final ValueChanged<MemberTicket> onTicketCreated;

  const EventsScreen({
    super.key,
    required this.member,
    required this.eventsApi,
    required this.events,
    required this.eventsLoading,
    required this.eventsError,
    required this.tickets,
    required this.ticketsLoading,
    required this.ticketsFromCache,
    required this.ticketsWarning,
    required this.ticketsError,
    required this.isStaffOrAdmin,
    required this.initialSubTab,
    required this.onSubTabChanged,
    required this.onRefresh,
    required this.onRefreshTickets,
    required this.onTicketCreated,
  });

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  String _phaseFilter = 'all'; // all | before | during | after
  String _search = '';
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, MemberTicket> get _ticketsByEventId {
    final map = <String, MemberTicket>{};
    for (final t in widget.tickets) {
      if (t.event.id.isNotEmpty) {
        map[t.event.id] = t;
      }
    }
    return map;
  }

  List<IlcklEvent> get _filteredEvents {
    final q = _search.trim().toLowerCase();
    return widget.events.where((e) {
      if (_phaseFilter != 'all' && e.phase != _phaseFilter) return false;
      if (q.isEmpty) return true;
      return e.title.toLowerCase().contains(q) ||
          e.venue.toLowerCase().contains(q) ||
          e.description.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final subTab = widget.initialSubTab;
    return RefreshIndicator(
      color: AppColors.teal,
      onRefresh: widget.onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header + segmented switcher
                LayoutBuilder(
                  builder: (context, c) {
                    final wide = c.maxWidth >= 680;
                    final titleBlock = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'DET Events & Workshops',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Browse ILCKL sessions, register in one tap, and keep your PAR-XXXXXX QR tickets ready offline.',
                          style: TextStyle(color: AppColors.inkMuted),
                        ),
                      ],
                    );

                    final switcher = SegmentedButton<int>(
                      segments: [
                        ButtonSegment(
                          value: 0,
                          icon: const Icon(Icons.event_outlined, size: 18),
                          label: Text('Events (${widget.events.length})'),
                        ),
                        ButtonSegment(
                          value: 1,
                          icon: const Icon(Icons.confirmation_number_outlined, size: 18),
                          label: Text('My Tickets (${widget.tickets.length})'),
                        ),
                      ],
                      selected: {subTab},
                      onSelectionChanged: (sel) {
                        if (sel.isNotEmpty) widget.onSubTabChanged(sel.first);
                      },
                    );

                    if (wide) {
                      return Row(
                        children: [
                          Expanded(child: titleBlock),
                          const SizedBox(width: 20),
                          switcher,
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        titleBlock,
                        const SizedBox(height: 16),
                        switcher,
                      ],
                    );
                  },
                ),

                if (widget.isStaffOrAdmin) ...[
                  const SizedBox(height: 12),
                  NoticeBanner(
                    message:
                        'You have staff/admin access on DET Events. Use the Events Portal to check in participants.',
                    tone: StatusTone.neutral,
                    icon: Icons.qr_code_scanner_rounded,
                    action: OutlinedButton.icon(
                      onPressed: () => AppConstants.openExternalUrl(
                        AppConstants.webMemberPortalUrl,
                      ),
                      icon: const Icon(Icons.open_in_new_rounded, size: 16),
                      label: const Text('Open Check-In Portal'),
                    ),
                  ),
                ],

                const SizedBox(height: 20),

                if (subTab == 0)
                  _buildBrowseTab(context)
                else
                  _buildTicketsTab(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBrowseTab(BuildContext context) {
    final ticketMap = _ticketsByEventId;
    final filtered = _filteredEvents;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Search + filter bar
        LayoutBuilder(
          builder: (context, c) {
            final searchBox = TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _search = v),
              decoration: InputDecoration(
                hintText: 'Search events or venue…',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _search.isNotEmpty
                    ? IconButton(
                        tooltip: 'Clear search',
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            );
            final chips = SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _filterChip('all', 'All'),
                  const SizedBox(width: 8),
                  _filterChip('before', 'Upcoming'),
                  const SizedBox(width: 8),
                  _filterChip('during', 'Today · Walk-In'),
                  const SizedBox(width: 8),
                  _filterChip('after', 'Concluded'),
                ],
              ),
            );

            if (c.maxWidth >= 780) {
              return Row(
                children: [
                  Expanded(flex: 5, child: searchBox),
                  const SizedBox(width: 16),
                  Expanded(flex: 6, child: Align(alignment: Alignment.centerRight, child: chips)),
                ],
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                searchBox,
                const SizedBox(height: 12),
                chips,
              ],
            );
          },
        ),
        const SizedBox(height: 18),

        if (widget.eventsLoading)
          const Card(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.teal),
                    SizedBox(height: 14),
                    Text('Loading active ILCKL events…'),
                  ],
                ),
              ),
            ),
          )
        else if (widget.eventsError != null)
          _EmptyErrorCard(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load events',
            message: widget.eventsError!,
            primaryLabel: 'Retry',
            onPrimary: widget.onRefresh,
            secondaryLabel: 'Open Events Portal',
            onSecondary: () =>
                AppConstants.openExternalUrl(AppConstants.webBrowseEventsUrl),
          )
        else if (filtered.isEmpty)
          _EmptyErrorCard(
            icon: Icons.event_busy_rounded,
            title: _search.isNotEmpty || _phaseFilter != 'all'
                ? 'No matching events'
                : 'No active events right now',
            message: _search.isNotEmpty || _phaseFilter != 'all'
                ? 'Try clearing your search or switching the phase filter.'
                : 'New DET workshops and ILCKL community sessions will appear here when published.',
            primaryLabel:
                _search.isNotEmpty || _phaseFilter != 'all' ? 'Reset filters' : 'Refresh',
            onPrimary: () {
              if (_search.isNotEmpty || _phaseFilter != 'all') {
                _searchController.clear();
                setState(() {
                  _search = '';
                  _phaseFilter = 'all';
                });
              } else {
                widget.onRefresh();
              }
            },
            secondaryLabel: 'Browse on Web',
            onSecondary: () =>
                AppConstants.openExternalUrl(AppConstants.webBrowseEventsUrl),
          )
        else
          LayoutBuilder(
            builder: (context, c) {
              final twoCol = c.maxWidth >= 780;
              if (!twoCol) {
                return Column(
                  children: [
                    for (final event in filtered) ...[
                      _EventCard(
                        event: event,
                        existingTicket: ticketMap[event.id],
                        onOpenDetails: () => _openEventDetail(
                          context,
                          event,
                          ticketMap[event.id],
                        ),
                        onViewTicket: ticketMap[event.id] == null
                            ? null
                            : () => _openTicketDetail(context, ticketMap[event.id]!),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                );
              }

              const spacing = 16.0;
              final cardWidth = (c.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final event in filtered)
                    SizedBox(
                      width: cardWidth,
                      child: _EventCard(
                        event: event,
                        existingTicket: ticketMap[event.id],
                        onOpenDetails: () => _openEventDetail(
                          context,
                          event,
                          ticketMap[event.id],
                        ),
                        onViewTicket: ticketMap[event.id] == null
                            ? null
                            : () => _openTicketDetail(context, ticketMap[event.id]!),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }

  Widget _buildTicketsTab(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.ticketsFromCache && widget.ticketsWarning != null) ...[
          NoticeBanner(
            message: widget.ticketsWarning!,
            tone: StatusTone.warning,
            icon: Icons.offline_pin_rounded,
            action: TextButton.icon(
              onPressed: widget.onRefreshTickets,
              icon: const Icon(Icons.refresh_rounded, size: 17),
              label: const Text('Try refreshing'),
            ),
          ),
          const SizedBox(height: 14),
        ],

        if (widget.ticketsLoading)
          const Card(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: AppColors.teal),
                    SizedBox(height: 14),
                    Text('Syncing your tickets…'),
                  ],
                ),
              ),
            ),
          )
        else if (widget.ticketsError != null && widget.tickets.isEmpty)
          _EmptyErrorCard(
            icon: Icons.cloud_off_rounded,
            title: 'Could not load your tickets',
            message: widget.ticketsError!,
            primaryLabel: 'Retry',
            onPrimary: widget.onRefreshTickets,
            secondaryLabel: 'Open My Tickets on Web',
            onSecondary: () =>
                AppConstants.openExternalUrl(AppConstants.webMyTicketsUrl),
          )
        else if (widget.tickets.isEmpty)
          _EmptyErrorCard(
            icon: Icons.confirmation_number_outlined,
            title: 'No event tickets yet',
            message:
                'Register for any ILCKL event using your account email (${widget.member.email}) and your PAR-XXXXXX ticket and QR code will appear here automatically.',
            primaryLabel: 'Browse Events',
            onPrimary: () => widget.onSubTabChanged(0),
            secondaryLabel: 'Check Web Portal',
            onSecondary: () =>
                AppConstants.openExternalUrl(AppConstants.webMyTicketsUrl),
          )
        else
          LayoutBuilder(
            builder: (context, c) {
              final twoCol = c.maxWidth >= 780;
              if (!twoCol) {
                return Column(
                  children: [
                    for (final ticket in widget.tickets) ...[
                      _TicketSummaryCard(
                        ticket: ticket,
                        onOpen: () => _openTicketDetail(context, ticket),
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                );
              }
              const spacing = 16.0;
              final width = (c.maxWidth - spacing) / 2;
              return Wrap(
                spacing: spacing,
                runSpacing: spacing,
                children: [
                  for (final ticket in widget.tickets)
                    SizedBox(
                      width: width,
                      child: _TicketSummaryCard(
                        ticket: ticket,
                        onOpen: () => _openTicketDetail(context, ticket),
                      ),
                    ),
                ],
              );
            },
          ),

        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 8,
          children: [
            TextButton.icon(
              onPressed: () =>
                  AppConstants.openExternalUrl(AppConstants.webMyTicketsUrl),
              icon: const Icon(Icons.open_in_new_rounded, size: 17),
              label: const Text('My Tickets Web'),
            ),
            TextButton.icon(
              onPressed: () =>
                  AppConstants.openExternalUrl(AppConstants.webMyCertsUrl),
              icon: const Icon(Icons.workspace_premium_outlined, size: 17),
              label: const Text('All My Certificates'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = _phaseFilter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      showCheckmark: false,
      onSelected: (_) => setState(() => _phaseFilter = value),
    );
  }

  void _openEventDetail(
    BuildContext context,
    IlcklEvent event,
    MemberTicket? existingTicket,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailScreen(
          event: event,
          member: widget.member,
          eventsApi: widget.eventsApi,
          existingTicket: existingTicket,
          onTicketCreated: widget.onTicketCreated,
          onRefreshTickets: widget.onRefreshTickets,
        ),
      ),
    );
  }

  void _openTicketDetail(BuildContext context, MemberTicket ticket) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TicketDetailScreen(ticket: ticket),
      ),
    );
  }
}

class _EventCard extends StatelessWidget {
  final IlcklEvent event;
  final MemberTicket? existingTicket;
  final VoidCallback onOpenDetails;
  final VoidCallback? onViewTicket;

  const _EventCard({
    required this.event,
    required this.existingTicket,
    required this.onOpenDetails,
    this.onViewTicket,
  });

  @override
  Widget build(BuildContext context) {
    final isRegistered = existingTicket != null;
    final dateAccentBg = event.isDuring
        ? AppColors.amberSoft
        : event.isAfter
            ? AppColors.surfaceMuted
            : AppColors.navySoft;
    final dateAccentFg = event.isDuring
        ? AppColors.amberDark
        : event.isAfter
            ? AppColors.inkMuted
            : AppColors.navyDark;

    return Card(
      child: InkWell(
        onTap: onOpenDetails,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: dateAccentBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: event.isDuring
                            ? AppColors.amber.withValues(alpha: 0.4)
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateFormatUtils.formatEventMonthShort(event.eventDate),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.9,
                            color: dateAccentFg,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormatUtils.formatEventDay(event.eventDate),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            color: dateAccentFg,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            StatusBadge.fromEventPhase(
                              event.phase,
                              open: event.isRegistrationOpen,
                            ),
                            if (isRegistered)
                              StatusBadge(
                                label: existingTicket!.isCheckedIn
                                    ? 'Attended'
                                    : existingTicket!.ticketCode,
                                tone: StatusTone.active,
                                icon: Icons.check_circle_rounded,
                                compact: true,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          event.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyDark,
                            height: 1.25,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (event.description.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  event.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.inkMuted,
                    height: 1.45,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 12),
              _metaRow(
                Icons.schedule_rounded,
                DateFormatUtils.formatEventTimeRange(
                  event.startTime,
                  event.endTime,
                ),
              ),
              const SizedBox(height: 6),
              _metaRow(Icons.location_on_outlined, event.venue),
              if (event.capacity != null) ...[
                const SizedBox(height: 6),
                _metaRow(Icons.groups_outlined, 'Capacity: ${event.capacity} seats'),
              ],
              if (event.groups.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final g in event.groups.take(4))
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          g.name,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              if (isRegistered)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onViewTicket ?? onOpenDetails,
                    icon: const Icon(Icons.qr_code_2_rounded, size: 19),
                    label: const Text('View Ticket'),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: event.isRegistrationOpen
                      ? ElevatedButton.icon(
                          onPressed: onOpenDetails,
                          icon: const Icon(Icons.how_to_reg_rounded, size: 19),
                          label: Text(event.actionLabel),
                        )
                      : OutlinedButton(
                          onPressed: onOpenDetails,
                          child: Text(event.actionLabel),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metaRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.tealDark),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
          ),
        ),
      ],
    );
  }
}

class _TicketSummaryCard extends StatelessWidget {
  final MemberTicket ticket;
  final VoidCallback onOpen;

  const _TicketSummaryCard({
    required this.ticket,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final checkedIn = ticket.isCheckedIn;
    return Card(
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: checkedIn ? AppColors.emeraldSoft : AppColors.navySoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ticket.ticketCode,
                      style: AppTheme.monoCode(
                        fontSize: 13.5,
                        color: checkedIn ? AppColors.emeraldDark : AppColors.navyDark,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                  const Spacer(),
                  StatusBadge(
                    label: checkedIn ? 'Attended' : ticket.sourceLabel,
                    tone: checkedIn ? StatusTone.active : StatusTone.info,
                    icon: checkedIn
                        ? Icons.check_circle_rounded
                        : Icons.confirmation_number_rounded,
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                ticket.event.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.navyDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${DateFormatUtils.formatDisplayDateString(ticket.event.eventDate)} · ${DateFormatUtils.formatEventTimeRange(ticket.event.startTime, ticket.event.endTime)}',
                style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
              ),
              const SizedBox(height: 4),
              Text(
                ticket.event.venue,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.inkMuted),
              ),
              if (checkedIn && ticket.checkedInAt != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Checked in: ${DateFormatUtils.formatMytTimestampString(ticket.checkedInAt)}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.emeraldDark,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Divider(),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: onOpen,
                    icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                    label: const Text('Show QR Ticket'),
                  ),
                  if (ticket.hasActiveCertificate)
                    OutlinedButton.icon(
                      onPressed: () => AppConstants.openExternalUrl(
                        ticket.certificateVerifyUrl!,
                      ),
                      icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                      label: const Text('View Certificate'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyErrorCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  const _EmptyErrorCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: AppColors.surfaceMuted,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: AppColors.navy),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.navyDark,
              ),
            ),
            const SizedBox(height: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.inkMuted, height: 1.45),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: onPrimary,
                  child: Text(primaryLabel),
                ),
                if (secondaryLabel != null && onSecondary != null)
                  OutlinedButton.icon(
                    onPressed: onSecondary,
                    icon: const Icon(Icons.open_in_new_rounded, size: 17),
                    label: Text(secondaryLabel!),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
