import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../auth/login_screen.dart';
import 'widgets/curve_painter.dart';
import 'widgets/food_bubble.dart';
import 'widgets/get_started_button.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [AppColors.bg, Colors.white],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: CurvePainter())),
              const Positioned(top: 24, left: 24, child: FoodBubble('🌶️', 64)),
              const Positioned(top: 60, right: 20, child: FoodBubble('🥕', 56)),
              const Positioned(
                  top: 170,
                  left: 0,
                  right: 0,
                  child: Center(child: FoodBubble('🥩', 110))),
              const Positioned(top: 330, right: 24, child: FoodBubble('🍊', 92)),
              const Positioned(top: 360, left: 18, child: FoodBubble('🥬', 60)),
              Positioned(
                left: 24,
                right: 24,
                bottom: 24,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('Freshness at\nYour Fingertips',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            height: 1.2)),
                    const SizedBox(height: 12),
                    const Text(
                        'Pilih produk terbaik, langsung dari UMKM lokal.\nSegar, cepat, dan selalu siap.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.muted, fontSize: 13)),
                    const SizedBox(height: 28),
                    GetStartedButton(
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const LoginScreen())),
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
