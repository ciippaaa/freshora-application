import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../models/category.dart';

class CategoryChips extends StatelessWidget {
  final List<Category> categories;
  final int? selectedId; // null = Semua
  final ValueChanged<int?> onSelected;

  const CategoryChips({
    super.key,
    required this.categories,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 46,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            _chip('Semua', null),
            ...categories.map((c) => _chip(c.name, c.id)),
          ],
        ),
      );

  Widget _chip(String label, int? id) {
    final sel = selectedId == id;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: () => onSelected(id),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: sel ? AppColors.primary : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
                color: sel ? AppColors.primary : AppColors.primarySoft),
          ),
          child: Text(label,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: sel ? Colors.white : AppColors.text)),
        ),
      ),
    );
  }
}
