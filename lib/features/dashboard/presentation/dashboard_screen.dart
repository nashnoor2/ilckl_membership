import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/events_api_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../shared/models/event_models.dart';
import '../../../shared/models/member_model.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';
import '../../events/presentation/event_detail_screen.dart';
import '../../events/presentation/ticket_detail_screen.dart';
import '../../shell/presentation/member_shell.dart';

/// Backward-compatible wrapper pointing directly to the new responsive MemberShell.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) => const MemberShell();
}

class DashboardTab extends StatelessWidget {
  final MemberModel member;
  final List<IlcklEvent> events;
  final bool eventsLoading;
  final List<MemberTicket> tickets;
  final bool ticketsLoading;
  final bool isStaffOrAdmin;
  final Future<void> Function() onRefresh;
  final VoidCallback onOpenEvents;
  final VoidCallback onOpenTickets;
  final VoidCallback onOpenCard;
  final VoidCallback onOpenProfile;
  final ValueChanged<MemberTicket> onTicketCreated;
  final EventsApiService eventsApi;

  const DashboardTab({
    super.key,
    required this.member,
    required this.events,
    required this.eventsLoading,
    required this.tickets,
    required this.ticketsLoading,
    required this.isStaffOrAdmin,
    required this.onRefresh,
    required this.onOpenEvents,
    required this.onOpenTickets,
    required this.onOpenCard,
    required this.onOpenProfile,
    required this.onTicketCreated,
    required this.eventsApi,
  });

  IlcklEvent? get _spotlightEvent {
    final active = events.where((e) => !e.isAfter).toList();
    if (active.isEmpty) return null;
    final today = active.where((e) => e.isDuring).toList();
    if (today.isNotEmpty) return today.first;
    final defaultEvent = active.where((e) => e.isDefault).toList();
    if (defaultEvent.isNotEmpty) return defaultEvent.first;
    return active.first;
  }

  MemberTicket? _ticketForEvent(String eventId) {
    for (final t in tickets) {
      if (t.event.id == eventId) return t;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final spotlight = _spotlightEvent;
    final spotlightTicket = spotlight != null ? _ticketForEvent(spotlight.id) : null;
    final certCount = tickets.where((t) => t.hasActiveCertificate).length;

    return RefreshIndicator(
      color: AppColors.teal,
      onRefresh: onRefresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _HeroWelcomeCard(
                  member: member,
                  ticketCount: tickets.length,
                  certCount: certCount,
                  onOpenCard: onOpenCard,
                  onOpenEvents: onOpenEvents,
                ),
                const SizedBox(height: 22),

                // Quick actions grid
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 760 ? 4 : 2;
                    const spacing = 14.0;
                    final width = (c.maxWidth - spacing * (cols - 1)) / cols;
                    final actions = [
                      _QuickActionItem(
                        icon: Icons.event_available_rounded,
                        color: AppColors.teal,
                        bg: AppColors.tealSoft,
                        title: 'Browse Events',
                        subtitle: eventsLoading
                            ? 'Loading…'
                            : '${events.where((e) => !e.isAfter).length} open or upcoming',
                        onTap: onOpenEvents,
                      ),
                      _QuickActionItem(
                        icon: Icons.confirmation_number_rounded,
                        color: AppColors.navy,
                        bg: AppColors.navySoft,
                        title: 'My Tickets',
                        subtitle: ticketsLoading
                            ? 'Syncing…'
                            : '${tickets.length} ticket${tickets.length == 1 ? '' : 's'}',
                        onTap: onOpenTickets,
                      ),
                      _QuickActionItem(
                        icon: Icons.badge_rounded,
                        color: const Color(0xFF7A5800),
                        bg: AppColors.goldSoft,
                        title: 'Digital Card',
                        subtitle: member.membershipNo ?? 'Pending approval',
                        onTap: onOpenCard,
                      ),
                      _QuickActionItem(
                        icon: Icons.manage_accounts_rounded,
                        color: AppColors.emeraldDark,
                        bg: AppColors.emeraldSoft,
                        title: 'Edit Profile',
                        subtitle: 'Update info & photo',
                        onTap: onOpenProfile,
                      ),
                    ];
                    return Wrap(
                      spacing: spacing,
                      runSpacing: spacing,
                      children: actions
                          .map((a) => SizedBox(width: width, child: a))
                          .toList(),
                    );
                  },
                ),

                const SizedBox(height: 24),

                // Spotlight Event / Ticket + Membership Overview side-by-side on wide screens
                LayoutBuilder(
                  builder: (context, c) {
                    final wide = c.maxWidth >= 820;
                    final spotlightCard = _EventSpotlightCard(
                      event: spotlight,
                      existingTicket: spotlightTicket,
                      loading: eventsLoading,
                      onBrowseAll: onOpenEvents,
                      onOpenEvent: spotlight == null
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EventDetailScreen(
                                    event: spotlight,
                                    member: member,
                                    eventsApi: eventsApi,
                                    existingTicket: spotlightTicket,
                                    onTicketCreated: onTicketCreated,
                                    onRefreshTickets: onRefresh,
                                  ),
                                ),
                              );
                            },
                      onViewTicket: spotlightTicket == null
                          ? null
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => TicketDetailScreen(
                                    ticket: spotlightTicket,
                                  ),
                                ),
                              );
                            },
                    );

                    final membershipCard = Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Membership summary',
                                    style: Theme.of(context).textTheme.titleLarge,
                                  ),
                                ),
                                StatusBadge.fromMembershipStatus(
                                  member.membershipStatus,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            KeyValueRow(
                              label: 'Membership No',
                              value: member.membershipNo ?? 'Pending Approval',
                              monospace: member.membershipNo != null,
                            ),
                            const Divider(),
                            KeyValueRow(
                              label: 'Type',
                              value: member.membershipType ?? 'Ahli Biasa',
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
                    );

                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 6, child: spotlightCard),
                          const SizedBox(width: 20),
                          Expanded(flex: 5, child: membershipCard),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        spotlightCard,
                        const SizedBox(height: 18),
                        membershipCard,
                      ],
                    );
                  },
                ),

                if (isStaffOrAdmin) ...[
                  const SizedBox(height: 20),
                  NoticeBanner(
                    message:
                        'Staff / Admin access detected. Open the DET Event Check-In Portal to scan member tickets.',
                    tone: StatusTone.info,
                    icon: Icons.qr_code_scanner_rounded,
                    action: OutlinedButton.icon(
                      onPressed: () => AppConstants.openExternalUrl(
                        AppConstants.webMemberPortalUrl,
                      ),
                      icon: const Icon(Icons.open_in_new_rounded, size: 17),
                      label: const Text('Open Staff Portal'),
                    ),
                  ),
                ],

                const SizedBox(height: 22),

                // Member Details card (aligned to exact Supabase schema)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SectionHeader(
                          title: 'Member details',
                          subtitle: 'Synced with your ILCKL membership record.',
                          trailing: TextButton.icon(
                            onPressed: onOpenProfile,
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit'),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Divider(),
                        LayoutBuilder(
                          builder: (context, c) {
                            final items = [
                              ('Title', member.title ?? '—'),
                              ('Gender', member.gender ?? '—'),
                              ('Nationality', member.nationality ?? '—'),
                              (
                                'Date of birth',
                                DateFormatUtils.formatDisplayDate(
                                  member.dateOfBirth,
                                ),
                              ),
                              ('IC number', member.icNumber ?? '—'),
                              ('Email', member.email),
                              ('Phone number', member.phoneNumber ?? '—'),
                              ('OKU category', member.okuCategory ?? '—'),
                              ('Address', member.address ?? '—'),
                            ];
                            if (c.maxWidth >= 700) {
                              final half = (items.length / 2).ceil();
                              final left = items.sublist(0, half);
                              final right = items.sublist(half);
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      children: [
                                        for (var i = 0; i < left.length; i++) ...[
                                          KeyValueRow(
                                            label: left[i].$1,
                                            value: left[i].$2,
                                          ),
                                          if (i != left.length - 1) const Divider(),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 28),
                                  Expanded(
                                    child: Column(
                                      children: [
                                        for (var i = 0; i < right.length; i++) ...[
                                          KeyValueRow(
                                            label: right[i].$1,
                                            value: right[i].$2,
                                          ),
                                          if (i != right.length - 1) const Divider(),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                for (var i = 0; i < items.length; i++) ...[
                                  KeyValueRow(
                                    label: items[i].$1,
                                    value: items[i].$2,
                                  ),
                                  if (i != items.length - 1) const Divider(),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 18),

                // Certificates / external portal footer row
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () =>
                          AppConstants.openExternalUrl(AppConstants.webMyCertsUrl),
                      icon: const Icon(Icons.workspace_premium_outlined, size: 18),
                      label: const Text('My Certificates (det.ilckl.org.my)'),
                    ),
                    TextButton.icon(
                      onPressed: () => AppConstants.openExternalUrl(
                        AppConstants.webBrowseEventsUrl,
                      ),
                      icon: const Icon(Icons.open_in_new_rounded, size: 18),
                      label: const Text('Events Portal'),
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

class _HeroWelcomeCard extends StatelessWidget {
  final MemberModel member;
  final int ticketCount;
  final int certCount;
  final VoidCallback onOpenCard;
  final VoidCallback onOpenEvents;

  const _HeroWelcomeCard({
    required this.member,
    required this.ticketCount,
    required this.certCount,
    required this.onOpenCard,
    required this.onOpenEvents,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navyDark,
            AppColors.navy,
            Color(0xFF0A4D5E),
          ],
          stops: [0.0, 0.56, 1.0],
        ),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: LayoutBuilder(
          builder: (context, c) {
            final wide = c.maxWidth >= 680;
            final identity = Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.goldLight, width: 2.2),
                    color: AppColors.tealDark,
                  ),
                  child: ClipOval(
                    child: member.profilePhoto != null &&
                            member.profilePhoto!.isNotEmpty
                        ? Image.network(
                            member.profilePhoto!,
                            fit: BoxFit.cover,
                            semanticLabel: '${member.fullName} profile photo',
                            errorBuilder: (_, _, _) => Center(
                              child: Text(
                                member.initials,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          )
                        : Center(
                            child: Text(
                              member.initials,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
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
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          StatusBadge.fromMembershipStatus(
                            member.membershipStatus,
                          ),
                          if (member.membershipNo != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                member.membershipNo!,
                                style: AppTheme.monoCode(
                                  fontSize: 12,
                                  color: AppColors.goldLight,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        member.fullName,
                        style: const TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${member.membershipType ?? 'Ahli Biasa'} · ${member.email}',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: Colors.white.withValues(alpha: 0.82),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );

            final actions = Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: onOpenEvents,
                  icon: const Icon(Icons.event_rounded, size: 19),
                  label: const Text('Register for Events'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: BorderSide(color: AppColors.goldLight.withValues(alpha: 0.7)),
                  ),
                  onPressed: onOpenCard,
                  icon: const Icon(Icons.qr_code_2_rounded, size: 19),
                  label: const Text('Show Card'),
                ),
              ],
            );

            final metaStrip = Wrap(
              spacing: 22,
              runSpacing: 8,
              children: [
                _heroStat(Icons.confirmation_number_outlined, '$ticketCount tickets'),
                _heroStat(Icons.workspace_premium_outlined, '$certCount certificates'),
                _heroStat(Icons.verified_user_outlined, AppConstants.orgRegNo),
              ],
            );

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (wide)
                  Row(
                    children: [
                      Expanded(child: identity),
                      const SizedBox(width: 20),
                      actions,
                    ],
                  )
                else ...[
                  identity,
                  const SizedBox(height: 18),
                  actions,
                ],
                const SizedBox(height: 18),
                Divider(color: Colors.white.withValues(alpha: 0.14)),
                const SizedBox(height: 12),
                metaStrip,
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _heroStat(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.goldLight),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.88),
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _QuickActionItem extends StatelessWidget {
  final IconData icon;
  final Color color;
  final Color bg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickActionItem({
    required this.icon,
    required this.color,
    required this.bg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navyDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EventSpotlightCard extends StatelessWidget {
  final IlcklEvent? event;
  final MemberTicket? existingTicket;
  final bool loading;
  final VoidCallback onBrowseAll;
  final VoidCallback? onOpenEvent;
  final VoidCallback? onViewTicket;

  const _EventSpotlightCard({
    required this.event,
    required this.existingTicket,
    required this.loading,
    required this.onBrowseAll,
    this.onOpenEvent,
    this.onViewTicket,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Featured event',
              trailing: TextButton(
                onPressed: onBrowseAll,
                child: const Text('See all'),
              ),
            ),
            const SizedBox(height: 12),
            const Divider(),
            const SizedBox(height: 14),
            if (loading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator(color: AppColors.teal)),
              )
            else if (event == null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'No upcoming DET events published yet.',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Check the Events tab or visit events.ilckl.org.my for new sessions and your past tickets.',
                    style: TextStyle(color: AppColors.inkMuted),
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: onBrowseAll,
                    icon: const Icon(Icons.event_outlined, size: 18),
                    label: const Text('Open Events & Tickets'),
                  ),
                ],
              )
            else ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 60,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: event!.isDuring ? AppColors.amberSoft : AppColors.navySoft,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: event!.isDuring
                            ? AppColors.amber.withValues(alpha: 0.45)
                            : AppColors.navy.withValues(alpha: 0.16),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          DateFormatUtils.formatEventMonthShort(event!.eventDate),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: event!.isDuring
                                ? AppColors.amberDark
                                : AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          DateFormatUtils.formatEventDay(event!.eventDate),
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            height: 1.0,
                            color: event!.isDuring
                                ? AppColors.amberDark
                                : AppColors.navyDark,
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
                              event!.phase,
                              open: event!.isRegistrationOpen,
                            ),
                            if (existingTicket != null)
                              StatusBadge(
                                label: existingTicket!.isCheckedIn
                                    ? 'Attended'
                                    : 'Registered',
                                tone: StatusTone.active,
                                icon: Icons.check_circle_rounded,
                                compact: true,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          event!.title,
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navyDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${DateFormatUtils.formatEventTimeRange(event!.startTime, event!.endTime)} · ${event!.venue}',
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (existingTicket != null)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: onViewTicket,
                    icon: const Icon(Icons.qr_code_2_rounded, size: 19),
                    label: Text('View Ticket · ${existingTicket!.ticketCode}'),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onOpenEvent,
                    icon: Icon(
                      event!.isRegistrationOpen
                          ? Icons.how_to_reg_rounded
                          : Icons.info_outline_rounded,
                      size: 19,
                    ),
                    label: Text(
                      event!.isRegistrationOpen
                          ? event!.actionLabel
                          : 'View Details',
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
