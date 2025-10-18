// lib/view/company_profile/company_profile_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../constants/app_colors/app_colors.dart';
// UPDATED: provider path (use your actual path if different)
import '../../provider/profile_provider/compnay_profile_provider.dart';
import '../../widgets/common/app_loader/loader.dart';
import '../../widgets/common/app_textfield/textfield.dart';
import '../../widgets/common/appbutton/app_button.dart';
import '../../widgets/common/toast_dialog/toast.dart';
import '../admin_home/home.dart';

class CompanyProfileScreen extends StatefulWidget {
  const CompanyProfileScreen({super.key});

  @override
  State<CompanyProfileScreen> createState() => _CompanyProfileScreenState();
}

class _CompanyProfileScreenState extends State<CompanyProfileScreen> {
  // Controllers
  final _companyC = TextEditingController();
  final _ownerC = TextEditingController();
  final _contactC = TextEditingController();
  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();   // optional now
  final _confirmPC = TextEditingController();   // optional now
  final _priceC = TextEditingController();
  final _annualC = TextEditingController();
  final _subDateC = TextEditingController();
  final _expiryDateC = TextEditingController();

  // Dropdown state
  String _type = 'Distributor';
  String _subscription = 'Monthly';

  final _formKey = GlobalKey<FormState>();
  final _dateFmt = DateFormat('yyyy-MM-dd');

  @override
  void dispose() {
    _companyC.dispose();
    _ownerC.dispose();
    _contactC.dispose();
    _emailC.dispose();
    _passwordC.dispose();
    _confirmPC.dispose();
    _priceC.dispose();
    _annualC.dispose();
    _subDateC.dispose();
    _expiryDateC.dispose();
    super.dispose();
  }

  Future<void> _pickDate(TextEditingController target) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 10),
      builder: (ctx, child) {
        final base = Theme.of(ctx);
        return Theme(
          data: base.copyWith(
            colorScheme: base.colorScheme.copyWith(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              secondary: AppColors.secondary,
              surface: Colors.white,
              onSurface: AppColors.gray800,
              error: AppColors.danger,
            ),
            textTheme: base.textTheme.apply(
              bodyColor: AppColors.gray800,
              displayColor: AppColors.gray800,
              fontFamily: GoogleFonts.poppins().fontFamily,
            ),
            datePickerTheme: base.datePickerTheme.copyWith(
              backgroundColor: Colors.white,
              headerBackgroundColor: AppColors.primary,
              headerForegroundColor: Colors.white,
              surfaceTintColor: Colors.transparent,
              elevation: 16,
              shadowColor: Colors.black26,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: const BorderSide(color: AppColors.outline),
              ),
              dayForegroundColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) return Colors.white;
                return AppColors.gray800;
              }),
              dayBackgroundColor: MaterialStateProperty.resolveWith((states) {
                if (states.contains(MaterialState.selected)) {
                  return AppColors.primary;
                }
                if (states.contains(MaterialState.hovered)) {
                  return AppColors.primary.withOpacity(.08);
                }
                return Colors.transparent;
              }),
              todayForegroundColor:
              MaterialStateProperty.all(AppColors.secondaryDark),
              todayBackgroundColor:
              MaterialStateProperty.all(AppColors.secondary.withOpacity(.18)),
            ),
            dialogTheme: base.dialogTheme.copyWith(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w700),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) target.text = _dateFmt.format(picked);
  }

  bool _isEmail(String v) {
    final r = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return r.hasMatch(v);
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();

    // Required fields (password optional)
    if (_companyC.text.trim().isEmpty ||
        _ownerC.text.trim().isEmpty ||
        _contactC.text.trim().isEmpty ||
        _emailC.text.trim().isEmpty ||
        _priceC.text.trim().isEmpty ||
        _annualC.text.trim().isEmpty ||
        _subDateC.text.trim().isEmpty ||
        _expiryDateC.text.trim().isEmpty) {
      AppToast.show(context,
          title: 'Missing info',
          message: 'Please fill all required fields.',
          type: ToastType.error);
      return;
    }

    final email = _emailC.text.trim();
    if (!_isEmail(email)) {
      AppToast.show(context,
          title: 'Invalid email',
          message: 'Please enter a valid email address.',
          type: ToastType.error);
      return;
    }

    // Optional password validation
    final pass  = _passwordC.text;
    final cpass = _confirmPC.text;
    final bool settingPassword = pass.isNotEmpty || cpass.isNotEmpty;
    if (settingPassword) {
      if (pass.length < 6) {
        AppToast.show(context,
            title: 'Weak password',
            message: 'Password must be at least 6 characters.',
            type: ToastType.error);
        return;
      }
      if (pass != cpass) {
        AppToast.show(context,
            title: 'Password mismatch',
            message: 'Password and Confirm Password do not match.',
            type: ToastType.error);
        return;
      }
    }

    final price  = double.tryParse(_priceC.text.trim());
    final annual = double.tryParse(_annualC.text.trim());
    if (price == null || annual == null) {
      AppToast.show(context,
          title: 'Invalid price',
          message: 'Price and annual price must be numeric.',
          type: ToastType.error);
      return;
    }

    DateTime subDate, expDate;
    try {
      subDate = DateFormat('yyyy-MM-dd').parse(_subDateC.text);
      expDate = DateFormat('yyyy-MM-dd').parse(_expiryDateC.text);
    } catch (_) {
      AppToast.show(context,
          title: 'Invalid dates',
          message: 'Use format YYYY-MM-DD.',
          type: ToastType.error);
      return;
    }
    if (expDate.isBefore(subDate)) {
      AppToast.show(context,
          title: 'Invalid dates',
          message: 'Expiry must be after subscription date.',
          type: ToastType.error);
      return;
    }

    final provider = context.read<CompanyProfileProvider>();

    AppLoader.showOverlay(context);
    final ok = await provider.createCompanyProfile(
      companyName: _companyC.text.trim(),
      ownerName: _ownerC.text.trim(),
      contact: _contactC.text.trim(),
      email: email,
      password: settingPassword ? pass : null, // <- null means “don’t set password”
      type: _type,
      subscription: _subscription,
      price: price,
      annualPrice: annual,
      subscriptionDate: subDate,
      expiryDate: expDate,
    );
    AppLoader.hideOverlay(context);

    if (!mounted) return;

    if (ok) {
      AppToast.show(context,
        title: 'Saved',
        message: settingPassword
            ? 'Company profile created and password set.'
            : 'Company profile created.',
        type: ToastType.success,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const AdminHome()),
      );
    } else {
      AppToast.show(context,
        title: 'Error',
        message: provider.error ?? 'Failed to save profile.',
        type: ToastType.error,
      );
    }
  }



  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<CompanyProfileProvider>().isLoading;

    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, c) {
            final isWide = c.maxWidth >= 980;

            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 22),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Create Company Profile',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppColors.gray800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Enter details to set up your customer/company before using Admin Home.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(color: AppColors.gray600),
                      ),
                      const SizedBox(height: 18),

                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: AppColors.outline),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 22,
                              offset: Offset(0, 14),
                            ),
                            BoxShadow(
                              color: Color(0x332563EB),
                              blurRadius: 44,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Column(
                            children: [
                              Container(
                                width: double.infinity,
                                padding:
                                const EdgeInsets.fromLTRB(22, 20, 22, 18),
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(14),
                                        gradient: AppColors.primaryGradient,
                                        border: Border.all(
                                          color: Colors.white.withOpacity(.24),
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: const Icon(
                                        Icons.factory_outlined,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Text(
                                        'Company Details',
                                        style: GoogleFonts.poppins(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: isWide ? 28 : 18,
                                  vertical: isWide ? 26 : 18,
                                ),
                                child: Form(
                                  key: _formKey,
                                  child: _Grid(
                                    isWide: isWide,
                                    children: [
                                      // Company/Owner/Contact
                                      AppTextField(
                                        controller: _companyC,
                                        label: 'Company name',
                                        hint: 'e.g., QnA Distribution',
                                        prefix: const Icon(
                                          Icons.business_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),
                                      AppTextField(
                                        controller: _ownerC,
                                        label: 'Owner name',
                                        hint: 'e.g., Ali Khan',
                                        prefix: const Icon(
                                          Icons.person_outline,
                                          color: AppColors.gray500,
                                        ),
                                      ),
                                      AppTextField(
                                        controller: _contactC,
                                        label: 'Contact',
                                        hint: 'e.g., 0300-1234567',
                                        keyboardType: TextInputType.phone,
                                        prefix: const Icon(
                                          Icons.call_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),

                                      // Email / Passwords (passwords optional)
                                      AppTextField(
                                        controller: _emailC,
                                        label: 'Email',
                                        hint: 'admin@company.com',
                                        keyboardType:
                                        TextInputType.emailAddress,
                                        prefix: const Icon(
                                          Icons.email_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),
                                      AppTextField(
                                        controller: _passwordC,
                                        label: 'Password (optional)',
                                        hint: '••••••••',
                                        obscureText: true,
                                        prefix: const Icon(
                                          Icons.lock_outline,
                                          color: AppColors.gray500,
                                        ),
                                      ),
                                      AppTextField(
                                        controller: _confirmPC,
                                        label: 'Confirm password (optional)',
                                        hint: '••••••••',
                                        obscureText: true,
                                        prefix: const Icon(
                                          Icons.lock_reset_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),

                                      // Type / Subscription
                                      _DropdownField<String>(
                                        label: 'Type',
                                        value: _type,
                                        items: const [
                                          'Distributor',
                                          'Wholesaler',
                                          'Retailer',
                                          'Manufacturer'
                                        ],
                                        onChanged: (v) =>
                                            setState(() => _type = v!),
                                      ),
                                      _DropdownField<String>(
                                        label: 'Subscription',
                                        value: _subscription,
                                        items: const [
                                          'Monthly',
                                          'Quarterly',
                                          'Yearly'
                                        ],
                                        onChanged: (v) =>
                                            setState(() => _subscription = v!),
                                      ),

                                      // Prices
                                      AppTextField(
                                        controller: _priceC,
                                        label: 'Price',
                                        hint: 'e.g., 2500',
                                        keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                        prefix: const Icon(
                                          Icons.payments_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),
                                      AppTextField(
                                        controller: _annualC,
                                        label: 'Annual price',
                                        hint: 'e.g., 25000',
                                        keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                        prefix: const Icon(
                                          Icons.price_change_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),

                                      // Dates
                                      AppTextField(
                                        controller: _subDateC,
                                        label: 'Subscription date',
                                        hint: 'YYYY-MM-DD',
                                        readOnly: true,
                                        onTap: () => _pickDate(_subDateC),
                                        prefix: const Icon(
                                          Icons.event_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),
                                      AppTextField(
                                        controller: _expiryDateC,
                                        label: 'Expiry date',
                                        hint: 'YYYY-MM-DD',
                                        readOnly: true,
                                        onTap: () => _pickDate(_expiryDateC),
                                        prefix: const Icon(
                                          Icons.event_available_outlined,
                                          color: AppColors.gray500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              const SizedBox(height: 6),
                              Padding(
                                padding:
                                const EdgeInsets.fromLTRB(22, 0, 22, 22),
                                child: AppButton(
                                  label: isLoading ? 'Saving…' : 'Save Profile',
                                  onPressed: isLoading ? null : _save,
                                  fullWidth: true,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/* ====================== Responsive grid helper ====================== */
class _Grid extends StatelessWidget {
  const _Grid({required this.isWide, required this.children});
  final bool isWide;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (!isWide) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < children.length; i++) ...[
            children[i],
            if (i != children.length - 1) const SizedBox(height: 14),
          ]
        ],
      );
    }
    final width = MediaQuery.of(context).size.width;
    final itemW = (width - 16) / 2 - 60; // keep symmetry with card padding
    return Wrap(
      spacing: 16,
      runSpacing: 14,
      children: children.map((w) => SizedBox(width: itemW, child: w)).toList(),
    );
  }
}

/* ====================== Pretty dropdown field ====================== */
class _DropdownField<T> extends StatelessWidget {
  const _DropdownField({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<T> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: AppColors.gray600),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.focus, width: 2),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          menuMaxHeight: 320,
          borderRadius: BorderRadius.circular(14),
          dropdownColor: const Color(0xFFFBFDFF),
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.gray500,
          ),
          style: GoogleFonts.poppins(
            color: AppColors.gray800,
            fontWeight: FontWeight.w600,
          ),
          items: items
              .map(
                (e) => DropdownMenuItem<T>(
              value: e,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  e.toString(),
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gray800,
                  ),
                ),
              ),
            ),
          )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
