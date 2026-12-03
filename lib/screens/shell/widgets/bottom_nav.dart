
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import 'nav_item.dart';

class AppBottomNav extends StatelessWidget {
  final List<NavItem> items;
  final int index;
  final ValueChanged<int> onTap;

  const AppBottomNav({
    super.key,
    required this.items,
    required this.index,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: AppColors.primarySoft),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.08),
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(items.length, (i) {
            final sel = i == index;
            final it = items[i];

            return GestureDetector(
              onTap: () => onTap(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutBack,
                padding: EdgeInsets.symmetric(
                  horizontal: sel ? 18 : 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: sel ? AppColors.primary : AppColors.bg,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedScale(
                      scale: sel ? 1.15 : 1.0,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutBack,
                      child: AnimatedRotation(
                        turns: sel ? 0.04 : 0,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOut,
                        child: Icon(
                          sel ? it.activeIcon : it.icon,
                          size: 22,
                          color: sel
                              ? Colors.white
                              : AppColors.primary,
                        ),
                      ),
                    ),

                    AnimatedSize(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                      child: sel
                          ? Row(
                              children: [
                                const SizedBox(width: 6),
                                Text(
                                  it.label,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            )
                          : const SizedBox(width: 0),
                    ),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
