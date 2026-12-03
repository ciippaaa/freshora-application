import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

class GetStartedButton extends StatelessWidget {
  final VoidCallback onTap;
  const GetStartedButton({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          height: 60,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(40)),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                    color: Colors.white, shape: BoxShape.circle),
                child: const Icon(Icons.lock_outline, color: AppColors.primary),
              ),
              const Expanded(
                child: Center(
                  child: Text('Get Started',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 16)),
                ),
              ),
              const Icon(Icons.keyboard_double_arrow_right, color: Colors.white),
              const SizedBox(width: 14),
            ],
          ),
        ),
      );
}
