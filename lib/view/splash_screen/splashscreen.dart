import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../constants/app_colors/app_colors.dart';
import '../welcome_screen/welcome_Screen.dart';

class AdminSplashScreen extends StatefulWidget {
  const AdminSplashScreen({super.key});
  @override
  State<AdminSplashScreen> createState() => _AdminSplashScreenState();
}

class _AdminSplashScreenState extends State<AdminSplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseC;

  @override
  void initState() {
    super.initState();
    _pulseC = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    )..repeat(reverse: true);

    // Navigate after 2.2s
    Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AdminWelcomeScreen()),
      );
    });
  }

  @override
  void dispose() {
    _pulseC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (_, c) {
            final isTall = c.maxHeight > 620;

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment:
                  isTall ? MainAxisAlignment.center : MainAxisAlignment.start,
                  children: [
                    const SizedBox(height: 24),
                    ScaleTransition(
                      scale: Tween<double>(begin: .96, end: 1.04).animate(
                        CurvedAnimation(parent: _pulseC, curve: Curves.easeInOut),
                      ),
                      child: _LogoBadge(size: 140),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Hisab Kitab Admin',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gray800,
                        shadows: const [
                          Shadow(blurRadius: 8, color: Color(0x22000000)),
                        ],
                      ),
                    ),
                    if (!isTall) const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LogoBadge extends StatelessWidget {
  const _LogoBadge({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    final s = size;
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(s * 0.26),
        gradient: AppColors.primaryGradient, // brand gradient
        boxShadow: const [
          BoxShadow(blurRadius: 28, spreadRadius: 2, color: Color(0x33000000), offset: Offset(0, 10)),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.18), width: 1),
      ),
      alignment: Alignment.center,
      child: Text(
        'HK\nAdmin',
        textAlign: TextAlign.center,
        style: GoogleFonts.poppins(
          height: 1.0,
          fontSize: s * 0.24,
          fontWeight: FontWeight.w800,
          color: Colors.white,
        ),
      ),
    );
  }
}
