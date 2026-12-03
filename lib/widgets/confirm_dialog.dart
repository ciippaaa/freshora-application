import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';

Future<bool> confirmDialog(BuildContext context,
    {required String title, required String message, String yes = 'Hapus'}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal')),
        TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(yes,
                style: const TextStyle(
                    color: AppColors.primary, fontWeight: FontWeight.w800))),
      ],
    ),
  );
  return r ?? false;
}
