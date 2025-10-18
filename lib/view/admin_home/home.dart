// lib/view/home/admin_home.dart
import 'package:flutter/material.dart';
import '../../../constants/app_colors/app_colors.dart';

class AdminHome extends StatelessWidget {
  const AdminHome({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceAlt,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Text('Hisab Kitab Admin — Home'),
      ),
      body: const Center(
        child: Text(
          'Welcome! Your company profile is saved.',
          style: TextStyle(fontSize: 18, color: AppColors.gray700),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
