import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/events_api_service.dart';
import '../../../core/services/member_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/event_models.dart';
import '../../../shared/models/member_model.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../events/presentation/events_screen.dart';
import '../../membership/presentation/membership_card_screen.dart';
import '../../profile/presentation/profile_screen.dart';

class MemberShell extends StatefulWidget {
  const MemberShell({super.key});

  @override
  State<MemberShell> createState() => _MemberShellState();
}

class _MemberShellState extends State<MemberShell> {
  final _memberService = MemberService();
  final _eventsApi = EventsApiService();

  int _selectedIndex = 0;
  int _eventsInitialSubTab = 0; // 0 = Browse, 1 = My Tickets

  MemberModel? _member;
  bool _memberLoading = true;
  String? _memberError;

  List<IlcklEvent> _events = const [];
  bool _eventsLoading = true;
  String? _eventsError;

  List<MemberTicket> _tickets = const [];
  bool _ticketsLoading = true;
  bool _ticketsFromCache = false;
  String? _ticketsWarning;
  String? _ticketsError;

  EventsMeProfile? _meProfile;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    await Future.wait([
      _loadMember(),
      _loadEventsAndTickets(),
    ]);
  }

  Future<void> _loadMember() async {
    if (mounted) {
      setState(() {
        _memberLoading = _member == null;
        _memberError = null;
      });
    }
    try {
      final m = await _memberService.getCurrentMember();
      if (!mounted) return;
      setState(() {
        _member = m;
        _memberLoading = false;
        _memberError = m == null ? 'Member record not found.' : null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _memberLoading = false;
        _memberError = e.toString();
      });
    }
  }

  Future<void> _loadEventsAndTickets() async {
    await Future.wait([
      _loadEvents(),
      _loadTickets(),
      _loadMeProfile(),
    ]);
  }

  Future<void> _loadEvents() async {
    if (mounted) {
      setState(() {
        _eventsLoading = true;
        _eventsError = null;
      });
    }
    try {
      final list = await _eventsApi.listActiveEvents();
      if (!mounted) return;
      setState(() {
        _events = list;
        _eventsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _eventsLoading = false;
        _eventsError = e.toString();
      });
    }
  }

  Future<void> _loadTickets() async {
    if (mounted) {
      setState(() {
        _ticketsLoading = true;
        _ticketsError = null;
        _ticketsWarning = null;
      });
    }
    try {
      final result = await _eventsApi.getMyTicketsWithCache();
      if (!mounted) return;
      setState(() {
        _tickets = result.tickets;
        _ticketsFromCache = result.fromCache;
        _ticketsWarning = result.warning;
        _ticketsLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _ticketsLoading = false;
        _ticketsError = e.toString();
      });
    }
  }

  Future<void> _loadMeProfile() async {
    try {
      final profile = await _eventsApi.getMeProfile();
      if (!mounted) return;
      setState(() => _meProfile = profile);
    } catch (_) {
      // Optional role metadata; ignore silently if unreachable (e.g. offline/CORS).
    }
  }

  void _onTicketCreated(MemberTicket ticket) {
    setState(() {
      _tickets = [
        ticket,
        ..._tickets.where(
          (t) => t.id != ticket.id && t.ticketCode != ticket.ticketCode,
        ),
      ];
    });
  }

  void _navigateToTab(int index, {int? eventsSubTab}) {
    setState(() {
      _selectedIndex = index;
      if (eventsSubTab != null) {
        _eventsInitialSubTab = eventsSubTab;
      }
    });
  }

  Future<void> _logout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'Your cached event tickets stay safe on this device until you sign out or refresh.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await AuthService().signOut();
    }
  }

  String get _pageTitle => switch (_selectedIndex) {
        0 => 'Member Dashboard',
        1 => 'Events & Tickets',
        2 => 'Membership Card',
        _ => 'My Profile',
      };

  bool get _isStaffOrAdmin =>
      (_meProfile?.isStaffOrAdmin ?? false) || (_member?.isAdmin ?? false);

  @override
  Widget build(BuildContext context) {
    if (_memberLoading) {
      return const Scaffold(
        backgroundColor: AppColors.canvas,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              IlcklMark(size: 60),
              SizedBox(height: 18),
              CircularProgressIndicator(color: AppColors.teal),
              SizedBox(height: 12),
              Text(
                'Loading your member portal…',
                style: TextStyle(color: AppColors.inkMuted, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      );
    }

    if (_memberError != null || _member == null) {
      return Scaffold(
        backgroundColor: AppColors.canvas,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          size: 48, color: AppColors.rose),
                      const SizedBox(height: 12),
                      const Text(
                        'Could not load member record',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _memberError ?? 'Please try again.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.inkMuted),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: AuthService().signOut,
                              child: const Text('Sign out'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _loadMember,
                              child: const Text('Retry'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final member = _member!;
    final body = IndexedStack(
      index: _selectedIndex,
      children: [
        DashboardTab(
          member: member,
          events: _events,
          eventsLoading: _eventsLoading,
          tickets: _tickets,
          ticketsLoading: _ticketsLoading,
          isStaffOrAdmin: _isStaffOrAdmin,
          onRefresh: _loadAll,
          onOpenEvents: () => _navigateToTab(1, eventsSubTab: 0),
          onOpenTickets: () => _navigateToTab(1, eventsSubTab: 1),
          onOpenCard: () => _navigateToTab(2),
          onOpenProfile: () => _navigateToTab(3),
          onTicketCreated: _onTicketCreated,
          eventsApi: _eventsApi,
        ),
        EventsScreen(
          member: member,
          eventsApi: _eventsApi,
          events: _events,
          eventsLoading: _eventsLoading,
          eventsError: _eventsError,
          tickets: _tickets,
          ticketsLoading: _ticketsLoading,
          ticketsFromCache: _ticketsFromCache,
          ticketsWarning: _ticketsWarning,
          ticketsError: _ticketsError,
          isStaffOrAdmin: _isStaffOrAdmin,
          initialSubTab: _eventsInitialSubTab,
          onSubTabChanged: (sub) => setState(() => _eventsInitialSubTab = sub),
          onRefresh: _loadEventsAndTickets,
          onRefreshTickets: _loadTickets,
          onTicketCreated: _onTicketCreated,
        ),
        MembershipCardScreen(
          member: member,
          embedded: true,
        ),
        ProfileScreen(
          member: member,
          embedded: true,
          isStaffOrAdmin: _isStaffOrAdmin,
          onProfileUpdated: _loadMember,
          onOpenTickets: () => _navigateToTab(1, eventsSubTab: 1),
          onSignOut: _logout,
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 880;
        if (isDesktop) {
          return Scaffold(
            backgroundColor: AppColors.canvas,
            body: Row(
              children: [
                _DesktopSidebar(
                  member: member,
                  selectedIndex: _selectedIndex,
                  ticketCount: _tickets.length,
                  isStaffOrAdmin: _isStaffOrAdmin,
                  onSelect: (i) => _navigateToTab(i),
                  onLogout: _logout,
                ),
                Expanded(
                  child: Column(
                    children: [
                      Container(
                        height: 68,
                        padding: const EdgeInsets.symmetric(horizontal: 28),
                        decoration: const BoxDecoration(
                          color: AppColors.surface,
                          border: Border(bottom: BorderSide(color: AppColors.border)),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _pageTitle,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppColors.navyDark,
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const Spacer(),
                            if (_isStaffOrAdmin)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: OutlinedButton.icon(
                                  onPressed: () => AppConstants.openExternalUrl(
                                    AppConstants.webMemberPortalUrl,
                                  ),
                                  icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                                  label: const Text('Staff Portal'),
                                ),
                              ),
                            const AccessibilityQuickButton(),
                          ],
                        ),
                      ),
                      Expanded(child: body),
                    ],
                  ),
                ),
              ],
            ),
          );
        }

        // Mobile / narrow tablet layout
        return Scaffold(
          backgroundColor: AppColors.canvas,
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                const IlcklMark(size: 34),
                const SizedBox(width: 10),
                Flexible(
                  child: Text(
                    _pageTitle,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              const AccessibilityQuickButton(),
              IconButton(
                tooltip: 'Sign out',
                onPressed: _logout,
                icon: const Icon(
                  Icons.logout_rounded,
                  semanticLabel: 'Sign out',
                ),
              ),
            ],
          ),
          body: body,
          bottomNavigationBar: DecoratedBox(
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => _navigateToTab(i),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: _tickets.isNotEmpty,
                    backgroundColor: AppColors.teal,
                    label: Text('${_tickets.length}'),
                    child: const Icon(Icons.event_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: _tickets.isNotEmpty,
                    backgroundColor: AppColors.teal,
                    label: Text('${_tickets.length}'),
                    child: const Icon(Icons.event_rounded),
                  ),
                  label: 'Events',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.badge_outlined),
                  selectedIcon: Icon(Icons.badge_rounded),
                  label: 'Card',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  final MemberModel member;
  final int selectedIndex;
  final int ticketCount;
  final bool isStaffOrAdmin;
  final ValueChanged<int> onSelect;
  final VoidCallback onLogout;

  const _DesktopSidebar({
    required this.member,
    required this.selectedIndex,
    required this.ticketCount,
    required this.isStaffOrAdmin,
    required this.onSelect,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 264,
      decoration: const BoxDecoration(
        color: AppColors.navyDark,
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const IlcklLogo(
                height: 44,
                framed: true,
                framePadding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                borderRadius: BorderRadius.all(Radius.circular(14)),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  AppConstants.orgMalayName,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.white.withValues(alpha: 0.7),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'MEMBER PORTAL',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: AppColors.goldLight.withValues(alpha: 0.85),
                ),
              ),
              const SizedBox(height: 10),
              _navItem(
                index: 0,
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: 'Dashboard',
              ),
              _navItem(
                index: 1,
                icon: Icons.event_outlined,
                selectedIcon: Icons.event_rounded,
                label: 'Events & Tickets',
                badgeCount: ticketCount,
              ),
              _navItem(
                index: 2,
                icon: Icons.badge_outlined,
                selectedIcon: Icons.badge_rounded,
                label: 'Membership Card',
              ),
              _navItem(
                index: 3,
                icon: Icons.person_outline_rounded,
                selectedIcon: Icons.person_rounded,
                label: 'My Profile',
              ),
              const SizedBox(height: 18),
              Divider(color: Colors.white.withValues(alpha: 0.14)),
              const SizedBox(height: 12),
              Text(
                'QUICK LINKS',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                  color: Colors.white.withValues(alpha: 0.52),
                ),
              ),
              const SizedBox(height: 8),
              _externalLink(
                icon: Icons.open_in_new_rounded,
                label: 'DET Events Portal',
                onTap: () => AppConstants.openExternalUrl(
                  AppConstants.webBrowseEventsUrl,
                ),
              ),
              _externalLink(
                icon: Icons.workspace_premium_outlined,
                label: 'My Certificates',
                onTap: () => AppConstants.openExternalUrl(
                  AppConstants.webMyCertsUrl,
                ),
              ),
              if (isStaffOrAdmin)
                _externalLink(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Staff Check-In',
                  onTap: () => AppConstants.openExternalUrl(
                    AppConstants.webMemberPortalUrl,
                  ),
                ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 19,
                      backgroundColor: AppColors.teal,
                      backgroundImage: member.profilePhoto != null &&
                              member.profilePhoto!.isNotEmpty
                          ? NetworkImage(member.profilePhoto!)
                          : null,
                      child: member.profilePhoto == null ||
                              member.profilePhoto!.isEmpty
                          ? Text(
                              member.initials,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                              ),
                            )
                          : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            member.membershipNo ?? member.membershipStatus,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.68),
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Sign out',
                      onPressed: onLogout,
                      icon: Icon(
                        Icons.logout_rounded,
                        size: 19,
                        color: Colors.white.withValues(alpha: 0.85),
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

  Widget _navItem({
    required int index,
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    int badgeCount = 0,
  }) {
    final active = selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: active ? AppColors.teal : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: () => onSelect(index),
          borderRadius: BorderRadius.circular(12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    active ? selectedIcon : icon,
                    size: 21,
                    color: active
                        ? Colors.white
                        : Colors.white.withValues(alpha: 0.78),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                        color: active
                            ? Colors.white
                            : Colors.white.withValues(alpha: 0.84),
                      ),
                    ),
                  ),
                  if (badgeCount > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: active
                            ? Colors.white.withValues(alpha: 0.24)
                            : AppColors.goldBadge.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$badgeCount',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: active ? Colors.white : AppColors.goldLight,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _externalLink({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 17, color: Colors.white.withValues(alpha: 0.65)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.78),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
