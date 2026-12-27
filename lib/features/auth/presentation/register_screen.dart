import 'package:flutter/material.dart';

import '../../../core/services/auth_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_utils.dart';
import '../../../shared/widgets/ilckl_brand_widgets.dart';
import 'auth_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final fullNameController = TextEditingController();
  final icController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool loading = false;
  bool obscurePassword = true;
  bool obscureConfirm = true;
  String? formError;

  String? selectedTitle;
  String? selectedGender;
  String? selectedNationality;
  DateTime? selectedDateOfBirth;
  String? selectedOkuCategory;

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
    'Physical',
    'Vision',
    'Hearing',
    'Learning',
    'Multiple Disabilities',
    'Mental',
    'Speech',
  ];

  @override
  void dispose() {
    fullNameController.dispose();
    icController.dispose();
    emailController.dispose();
    phoneController.dispose();
    addressController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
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
      setState(() {
        selectedDateOfBirth = date;
        formError = null;
      });
    }
  }

  Future<void> register() async {
    setState(() => formError = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (selectedDateOfBirth == null) {
      setState(() => formError = 'Please select your date of birth.');
      return;
    }

    try {
      setState(() => loading = true);

      await AuthService().registerMember(
        fullName: fullNameController.text.trim(),
        icNumber: icController.text.trim(),
        phoneNumber: phoneController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        address: addressController.text.trim(),
        okuCategory: selectedOkuCategory!,
        title: selectedTitle!,
        gender: selectedGender!,
        nationality: selectedNationality!,
        dateOfBirth: selectedDateOfBirth!,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Application submitted! Your membership is pending approval.',
          ),
        ),
      );
      Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        setState(() {
          formError = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Apply for membership',
      subtitle:
          'Complete your details below. Applications are reviewed by ILCKL before activation.',
      showBackButton: true,
      formMaxWidth: 640,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (formError != null) ...[
              NoticeBanner(message: formError!, tone: StatusTone.error),
              const SizedBox(height: 18),
            ],
            _groupLabel('1. Personal identity'),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, c) {
                final twoCol = c.maxWidth >= 460;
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
            TextFormField(
              controller: fullNameController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Full name (as per IC)',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (v) =>
                  (v ?? '').trim().length < 2 ? 'Enter your full name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: icController,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                labelText: 'IC / Passport number',
                hintText: 'e.g. 900101-14-5678',
                prefixIcon: Icon(Icons.credit_card_outlined),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Enter your IC number' : null,
            ),
            const SizedBox(height: 14),
            LayoutBuilder(
              builder: (context, c) {
                final twoCol = c.maxWidth >= 460;
                final natField = DropdownButtonFormField<String>(
                  initialValue: selectedNationality,
                  decoration: const InputDecoration(labelText: 'Nationality'),
                  items: nationalities
                      .map((n) => DropdownMenuItem(value: n, child: Text(n)))
                      .toList(),
                  onChanged: (val) => setState(() => selectedNationality = val),
                  validator: (v) => v == null ? 'Select nationality' : null,
                );
                final dobField = InkWell(
                  onTap: _pickDob,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date of birth',
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                    child: Text(
                      selectedDateOfBirth == null
                          ? 'Select date'
                          : DateFormatUtils.formatDisplayDate(
                              selectedDateOfBirth,
                            ),
                      style: TextStyle(
                        color: selectedDateOfBirth == null
                            ? AppColors.inkSubtle
                            : AppColors.ink,
                        fontFeatures: const [FontFeature.tabularFigures()],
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
                  children: [natField, const SizedBox(height: 14), dobField],
                );
              },
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: selectedOkuCategory,
              decoration: const InputDecoration(
                labelText: 'OKU category',
                prefixIcon: Icon(Icons.accessibility_new_rounded),
              ),
              items: okuCategories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (val) => setState(() => selectedOkuCategory = val),
              validator: (v) => v == null ? 'Select OKU category' : null,
            ),
            const SizedBox(height: 24),
            _groupLabel('2. Contact details'),
            const SizedBox(height: 12),
            TextFormField(
              controller: emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.email_outlined),
                helperText: 'Used to sign in and link your DET event tickets.',
              ),
              validator: (v) {
                final val = (v ?? '').trim();
                if (val.isEmpty || !val.contains('@')) {
                  return 'Enter a valid email address';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                hintText: '012-3456789',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: (v) =>
                  (v ?? '').trim().length < 7 ? 'Enter a valid phone number' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: addressController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Mailing address',
                alignLabelWithHint: true,
                prefixIcon: Icon(Icons.home_outlined),
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Enter your address' : null,
            ),
            const SizedBox(height: 24),
            _groupLabel('3. Account password'),
            const SizedBox(height: 12),
            TextFormField(
              controller: passwordController,
              obscureText: obscurePassword,
              decoration: InputDecoration(
                labelText: 'Password',
                helperText: 'Minimum 8 characters',
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                suffixIcon: IconButton(
                  tooltip: obscurePassword ? 'Show password' : 'Hide password',
                  onPressed: () =>
                      setState(() => obscurePassword = !obscurePassword),
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (v) => (v ?? '').length < 8
                  ? 'Password must be at least 8 characters'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: confirmPasswordController,
              obscureText: obscureConfirm,
              decoration: InputDecoration(
                labelText: 'Confirm password',
                prefixIcon: const Icon(Icons.lock_reset_rounded),
                suffixIcon: IconButton(
                  tooltip: obscureConfirm ? 'Show password' : 'Hide password',
                  onPressed: () =>
                      setState(() => obscureConfirm = !obscureConfirm),
                  icon: Icon(
                    obscureConfirm
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (v) =>
                  v != passwordController.text ? 'Passwords do not match' : null,
            ),
            const SizedBox(height: 26),
            ElevatedButton(
              onPressed: loading ? null : register,
              child: loading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Submit application'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _groupLabel(String text) {
    return Text(
      text.toUpperCase(),
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.9,
        color: AppColors.tealDark,
      ),
    );
  }
}
