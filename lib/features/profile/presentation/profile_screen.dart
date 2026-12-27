import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/member_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../shared/models/member_model.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';

class ProfileScreen extends StatefulWidget {
  final MemberModel member;
  final bool embedded;
  final Future<void> Function()? onProfileUpdated;
  final VoidCallback? onOpenTickets;
  final VoidCallback? onOpenCertificates;
  final VoidCallback? onSignOut;

  const ProfileScreen({
    super.key,
    required this.member,
    this.embedded = false,
    this.onProfileUpdated,
    this.onOpenTickets,
    this.onOpenCertificates,
    this.onSignOut,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController phoneController;
  late TextEditingController addressController;

  bool loading = false;
  bool uploadingPhoto = false;
  String? formError;

  String? selectedOku;
  String? selectedTitle;
  String? selectedGender;
  String? selectedNationality;
  DateTime? selectedDateOfBirth;
  String? profilePhotoUrl;

  static const List<String> titles = [
    'Mr',
    'Mrs',
    'Ms',
    'Miss',
    'Dr',
    'Prof',
    'Dato',
    'Datin',
  ];
  static const List<String> genders = ['Male', 'Female'];
  static const List<String> nationalities = ['Malaysian', 'Non-Malaysian'];
  static const List<String> okuCategories = [
    'PHYSICAL',
    'VISION',
    'HEARING',
    'LEARNING',
    'MULTIPLE DISABILITIES',
    'MENTAL',
    'SPEECH',
  ];

  @override
  void initState() {
    super.initState();
    _syncFromMember(widget.member);
  }

  @override
  void didUpdateWidget(covariant ProfileScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.member.profilePhoto != widget.member.profilePhoto) {
      profilePhotoUrl = widget.member.profilePhoto;
    }
  }

  void _syncFromMember(MemberModel m) {
    phoneController = TextEditingController(text: m.phoneNumber ?? '');
    addressController = TextEditingController(text: m.address ?? '');
    selectedOku = _matchOption(m.okuCategory, okuCategories);
    selectedTitle = _matchOption(m.title, titles);
    selectedGender = _matchOption(m.gender, genders);
    selectedNationality = _matchOption(m.nationality, nationalities);
    selectedDateOfBirth = m.dateOfBirth;
    profilePhotoUrl = m.profilePhoto;
  }

  /// Safely matches DB values case-insensitively so DropdownButtonFormField
  /// never crashes with an assertion if casing differs.
  String? _matchOption(String? raw, List<String> options) {
    if (raw == null || raw.trim().isEmpty) return null;
    final clean = raw.trim().toLowerCase().replaceAll('.', '');
    for (final opt in options) {
      if (opt.toLowerCase() == clean) return opt;
    }
    return null;
  }

  @override
  void dispose() {
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Future<void> _pickDob() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDateOfBirth ??
          DateTime.now().subtract(const Duration(days: 365 * 22)),
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      helpText: 'Select date of birth',
    );
    if (date != null) {
      setState(() => selectedDateOfBirth = date);
    }
  }

  Future<void> saveProfile() async {
    setState(() => formError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (selectedTitle == null ||
        selectedGender == null ||
        selectedNationality == null ||
        selectedDateOfBirth == null) {
      setState(() {
        formError =
            'Please fill all required fields (Title, Gender, Nationality, Date of Birth).';
      });
      return;
    }

    try {
      setState(() => loading = true);

      await MemberService().updateProfile(
        phoneNumber: phoneController.text.trim(),
        address: addressController.text.trim(),
        okuCategory: selectedOku ?? '',
        title: selectedTitle!,
        gender: selectedGender!,
        nationality: selectedNationality!,
        dateOfBirth: selectedDateOfBirth!,
      );

      await widget.onProfileUpdated?.call();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile updated successfully.')),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => formError = e.toString());
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<void> uploadPhoto() async {
    try {
      setState(() => uploadingPhoto = true);
      final url = await MemberService().uploadProfilePhoto();
      if (url == null) return;

      setState(() => profilePhotoUrl = url);
      await widget.onProfileUpdated?.call();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo updated.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Photo upload failed: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => uploadingPhoto = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final a11y = AccessibilityScope.maybeOf(context);

    final content = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1020),
          child: LayoutBuilder(
            builder: (context, c) {
              final wide = c.maxWidth >= 820;

              final identitySidebar = Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 52,
                            backgroundColor: AppColors.navy,
                            backgroundImage: profilePhotoUrl != null &&
                                    profilePhotoUrl!.isNotEmpty
                                ? NetworkImage(profilePhotoUrl!)
                                : null,
                            child: profilePhotoUrl == null ||
                                    profilePhotoUrl!.isEmpty
                                ? Text(
                                    widget.member.initials,
                                    style: const TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 14),
                          Text(
                            widget.member.displayNameWithTitle,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.navyDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.member.email,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.inkMuted,
                            ),
                          ),
                          const SizedBox(height: 10),
                          StatusBadge.fromMembershipStatus(
                            widget.member.membershipStatus,
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: uploadingPhoto ? null : uploadPhoto,
                              icon: uploadingPhoto
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.upload_rounded, size: 18),
                              label: Text(
                                uploadingPhoto ? 'Uploading…' : 'Upload Photo',
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Divider(),
                          KeyValueRow(
                            label: 'Member No',
                            value: widget.member.membershipNo ?? 'Pending',
                            monospace: widget.member.membershipNo != null,
                          ),
                          const Divider(),
                          KeyValueRow(
                            label: 'IC Number',
                            value: widget.member.icNumber ?? '—',
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (a11y != null) ...[
                    const SizedBox(height: 16),
                    Card(
                      child: ListenableBuilder(
                        listenable: a11y,
                        builder: (_, _) => Padding(
                          padding: const EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.accessibility_new_rounded,
                                      color: AppColors.tealDark, size: 20),
                                  SizedBox(width: 8),
                                  Text(
                                    'Accessibility',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navyDark,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              SwitchListTile(
                                contentPadding: EdgeInsets.zero,
                                value: a11y.highContrast,
                                onChanged: a11y.setHighContrast,
                                activeThumbColor: AppColors.navyDark,
                                title: const Text(
                                  'High contrast',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              SegmentedButton<double>(
                                segments: const [
                                  ButtonSegment(value: 1.0, label: Text('100%')),
                                  ButtonSegment(value: 1.15, label: Text('115%')),
                                  ButtonSegment(value: 1.3, label: Text('130%')),
                                ],
                                selected: {
                                  a11y.textScale >= 1.23
                                      ? 1.3
                                      : a11y.textScale >= 1.08
                                          ? 1.15
                                          : 1.0,
                                },
                                onSelectionChanged: (sel) {
                                  if (sel.isNotEmpty) {
                                    a11y.setTextScale(sel.first);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Card(
                    child: Column(
                      children: [
                        if (widget.onOpenTickets != null)
                          ListTile(
                            leading: const Icon(
                              Icons.confirmation_number_outlined,
                              color: AppColors.tealDark,
                            ),
                            title: const Text('My Event Tickets'),
                            trailing: const Icon(Icons.chevron_right_rounded),
                            onTap: widget.onOpenTickets,
                          ),
                        if (widget.onOpenTickets != null) const Divider(),
                        ListTile(
                          leading: const Icon(
                            Icons.workspace_premium_outlined,
                            color: AppColors.tealDark,
                          ),
                          title: const Text('My Certificates'),
                          subtitle: const Text('View issued DET certificates'),
                          trailing: Icon(
                            widget.onOpenCertificates != null
                                ? Icons.chevron_right_rounded
                                : Icons.open_in_new_rounded,
                            size: 18,
                          ),
                          onTap: widget.onOpenCertificates ??
                              () => AppConstants.openExternalUrl(
                                    AppConstants.webMyCertsUrl,
                                  ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: const Icon(
                            Icons.event_outlined,
                            color: AppColors.tealDark,
                          ),
                          title: const Text('Events Portal'),
                          subtitle: const Text('events.ilckl.org.my'),
                          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
                          onTap: () => AppConstants.openExternalUrl(
                            AppConstants.webBrowseEventsUrl,
                          ),
                        ),
                        if (widget.onSignOut != null) ...[
                          const Divider(),
                          ListTile(
                            leading: const Icon(
                              Icons.logout_rounded,
                              color: AppColors.roseDark,
                            ),
                            title: const Text(
                              'Sign out',
                              style: TextStyle(
                                color: AppColors.roseDark,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            onTap: widget.onSignOut,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              );

              final formCard = Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Edit profile details',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Name, email, IC number, and membership status are verified by ILCKL admin.',
                          style: TextStyle(fontSize: 13.5, color: AppColors.inkMuted),
                        ),
                        const SizedBox(height: 20),
                        if (formError != null) ...[
                          NoticeBanner(message: formError!, tone: StatusTone.error),
                          const SizedBox(height: 16),
                        ],
                        LayoutBuilder(
                          builder: (context, fc) {
                            final twoCol = fc.maxWidth >= 460;
                            final titleField = DropdownButtonFormField<String>(
                              initialValue: selectedTitle,
                              decoration: const InputDecoration(labelText: 'Title'),
                              items: titles
                                  .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                                  .toList(),
                              onChanged: (val) => setState(() => selectedTitle = val),
                              validator: (v) => v == null ? 'Select title' : null,
                            );
                            final genderField = DropdownButtonFormField<String>(
                              initialValue: selectedGender,
                              decoration: const InputDecoration(labelText: 'Gender'),
                              items: genders
                                  .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                                  .toList(),
                              onChanged: (val) => setState(() => selectedGender = val),
                              validator: (v) => v == null ? 'Select gender' : null,
                            );
                            if (twoCol) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: titleField),
                                  const SizedBox(width: 14),
                                  Expanded(child: genderField),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                titleField,
                                const SizedBox(height: 14),
                                genderField,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        LayoutBuilder(
                          builder: (context, fc) {
                            final twoCol = fc.maxWidth >= 460;
                            final natField = DropdownButtonFormField<String>(
                              initialValue: selectedNationality,
                              decoration: const InputDecoration(labelText: 'Nationality'),
                              items: nationalities
                                  .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                                  .toList(),
                              onChanged: (val) =>
                                  setState(() => selectedNationality = val),
                              validator: (v) => v == null ? 'Select nationality' : null,
                            );
                            final dobField = InkWell(
                              onTap: _pickDob,
                              borderRadius: BorderRadius.circular(12),
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Date of Birth',
                                  prefixIcon: Icon(Icons.cake_outlined),
                                ),
                                child: Text(
                                  selectedDateOfBirth == null
                                      ? 'Select date'
                                      : DateFormatUtils.formatDisplayDate(
                                          selectedDateOfBirth,
                                        ),
                                  style: const TextStyle(
                                    fontFeatures: [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ),
                            );
                            if (twoCol) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: natField),
                                  const SizedBox(width: 14),
                                  Expanded(child: dobField),
                                ],
                              );
                            }
                            return Column(
                              children: [
                                natField,
                                const SizedBox(height: 14),
                                dobField,
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: selectedOku,
                          decoration: const InputDecoration(
                            labelText: 'OKU Category',
                            prefixIcon: Icon(Icons.accessibility_new_rounded),
                          ),
                          items: okuCategories
                              .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                              .toList(),
                          onChanged: (value) => setState(() => selectedOku = value),
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'Phone Number',
                            prefixIcon: Icon(Icons.phone_outlined),
                          ),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? 'Enter your phone number'
                              : null,
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: addressController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Address',
                            alignLabelWithHint: true,
                            prefixIcon: Icon(Icons.home_outlined),
                          ),
                          validator: (v) => (v ?? '').trim().isEmpty
                              ? 'Enter your address'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: loading ? null : saveProfile,
                          icon: loading
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 20),
                          label: Text(loading ? 'Saving…' : 'Save changes'),
                        ),
                      ],
                    ),
                  ),
                ),
              );

              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 320, child: identitySidebar),
                    const SizedBox(width: 24),
                    Expanded(child: formCard),
                  ],
                );
              }
              return Column(
                children: [
                  identitySidebar,
                  const SizedBox(height: 18),
                  formCard,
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
      appBar: AppBar(title: const Text('My Profile')),
      body: content,
    );
  }
}
