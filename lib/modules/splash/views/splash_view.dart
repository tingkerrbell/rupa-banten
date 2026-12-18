import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Rupa Banten')),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'RUPA BANTEN',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: AppColors.heritageBrown,
              ),
            ),
            SizedBox(height: 8),
            Text(
              'Jelajahi Karya Lokal.',
              style: TextStyle(color: AppColors.mutedBrown),
            ),
          ],
        ),
      ),
    );
  }
}
