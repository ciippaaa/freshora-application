import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Lingkaran dekoratif berisi emoji makanan di halaman welcome.
class FoodBubble extends StatelessWidget {
  final String emoji;
  final double size;
  const FoodBubble(this.emoji, this.size, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: AppColors.primary.withOpacity(.12),
                blurRadius: 18,
                offset: const Offset(0, 8))
          ],
        ),
        child: Text(emoji, style: TextStyle(fontSize: size * .5)),
      );
}
