// lib/view/admin/welcome/admin_welcome_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../constants/app_colors/app_colors.dart';
import '../create_profile/create_profile.dart';

class AdminWelcomeScreen extends StatelessWidget {
  const AdminWelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, c) {
            final isWide = c.maxWidth >= 900;

            return Stack(
              children: [
                // subtle background accents
                Positioned(
                  left: -60, top: 40,
                  child: _orb(160, AppColors.primaryLight.withOpacity(.18)),
                ),
                Positioned(
                  right: -40, bottom: 80,
                  child: _orb(120, AppColors.secondary.withOpacity(.14)),
                ),

                // content
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1040),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // ===== Top center heading =====
                          Text(
                            'Hisab Kitab Admin',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.gray800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Opacity(
                            opacity: .85,
                            child: Text(
                              'Create customer profiles or jump into the admin tools.',
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                color: AppColors.gray600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),

                          // ===== Main Card (rounded ALL sides + layered shadow) =====
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: AppColors.outline),
                              boxShadow: const [
                                BoxShadow(color: Color(0x14000000), blurRadius: 22, offset: Offset(0, 14)),
                                BoxShadow(color: Color(0x262563EB), blurRadius: 46, spreadRadius: 2),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(24),
                              child: isWide
                                  ? Row(children: const [_BrandPane(isWide: true), _ActionsPane()])
                                  : const Column(mainAxisSize: MainAxisSize.min, children: [_BrandPane(isWide: false), _ActionsPane()]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _orb(double size, Color color) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      boxShadow: const [BoxShadow(blurRadius: 40, spreadRadius: 14, color: Color(0x11000000))],
    ),
  );
}

/* ========== LEFT PANE (gradient header, rounded inside card) ========== */
class _BrandPane extends StatelessWidget {
  const _BrandPane({required this.isWide});
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: isWide ? null : double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 26),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: isWide
            ? const BorderRadius.only(topLeft: Radius.circular(24))
            : const BorderRadius.only(topLeft: Radius.circular(24), topRight: Radius.circular(24)),
      ),
      child: LayoutBuilder(
        builder: (_, c) {
          final tight = c.maxWidth < 420;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _LogoMini(),
              const SizedBox(height: 16),
              Text(
                'Welcome to Hisab Kitab Admin',
                style: GoogleFonts.poppins(
                  fontSize: tight ? 20 : 26,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  'Everything you need to set up and manage your customers.',
                  style: GoogleFonts.poppins(fontSize: tight ? 12.5 : 14, color: Colors.white.withOpacity(.92)),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _LogoMini extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 86,
      height: 86,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: AppColors.primaryGradient,
        border: Border.all(color: Colors.white.withOpacity(.22)),
        boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 8))],
      ),
      alignment: Alignment.center,
      child: Text(
        'HK\nAdmin',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(height: 1.0, fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
      ),
    );
  }
}

/* ==================== RIGHT PANE (actions) ==================== */
class _ActionsPane extends StatelessWidget {
  const _ActionsPane();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          _ActionRow(
            icon: Icons.person_add_alt_1,
            title: 'Add Customer Profile',
            subtitle: 'Create a company/customer and its admin user.',
          ),
          SizedBox(height: 16),
          _ActionRow(
            icon: Icons.home_outlined,
            title: 'Go to Admin Home',
            subtitle: 'Open your admin dashboard.',
          ),
        ],
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.icon, required this.title, required this.subtitle});
  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context)=>CompanyProfileScreen ())),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.outline),
          boxShadow: const [BoxShadow(color: Color(0x13000000), blurRadius: 12, offset: Offset(0, 6))],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
                boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 12, offset: Offset(0, 6))],
              ),
              child: const Icon(Icons.arrow_forward, color: Colors.white),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(icon, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.gray800),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(fontSize: 13.5, color: AppColors.gray600),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
