import 'package:flutter/material.dart';

import '../config/app_theme.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.mainGradient),
        child: const SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 42,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.work_outline_rounded,
                  size: 46,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 18),
              Text(
                'JobFinder',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Portal Lowongan Kerja Kabupaten Bandung',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 13.5),
              ),
              SizedBox(height: 32),
              CircularProgressIndicator(color: Colors.white),
              SizedBox(height: 12),
              Text(
                'Memeriksa sesi login...',
                style: TextStyle(color: Colors.white70, fontSize: 12.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
