import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/format.dart';
import '../../../models/product.dart';
import '../../../widgets/net_image.dart';

class ManageProductTile extends StatelessWidget {
  final Product product;
  final int index;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ManageProductTile({
    super.key,
    required this.product,
    required this.index,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Container(
              width: 68,
              height: 68,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                  color: AppColors.cardTints[index % AppColors.cardTints.length],
                  borderRadius: BorderRadius.circular(16)),
              child: NetImage(product.imageUrl),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(rupiah(product.price),
                      style: const TextStyle(
                          color: AppColors.primary, fontWeight: FontWeight.w800)),
                  Text('${product.categoryName ?? '-'} • Stok ${product.stock}',
                      style: const TextStyle(
                          color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
            IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppColors.primary),
                onPressed: onEdit),
            IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                onPressed: onDelete),
          ]),
        ),
      );
}
