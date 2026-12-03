import 'package:flutter/material.dart';

/// Bar aksi Hapus + Edit di halaman detail (khusus admin).
class AdminActionBar extends StatelessWidget {
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  const AdminActionBar({super.key, required this.onDelete, required this.onEdit});

  @override
  Widget build(BuildContext context) => SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          decoration: BoxDecoration(color: Colors.white, boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(.06), blurRadius: 12)
          ]),
          child: Row(children: [
            Expanded(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(56),
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30))),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus'),
                onPressed: onDelete,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Produk'),
                onPressed: onEdit,
              ),
            ),
          ]),
        ),
      );
}
