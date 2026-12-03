import 'dart:typed_data';
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../widgets/net_image.dart';

/// Kotak pilih gambar: pratinjau gambar baru, atau gambar lama dari server.
class ImagePickerBox extends StatelessWidget {
  final Uint8List? preview;
  final String? existingUrl;
  final VoidCallback onTap;

  const ImagePickerBox(
      {super.key, this.preview, this.existingUrl, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasImage = preview != null || existingUrl != null;
    return Column(children: [
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 190,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.primarySoft, width: 2),
          ),
          clipBehavior: Clip.antiAlias,
          child: preview != null
              ? Image.memory(preview!, fit: BoxFit.cover)
              : existingUrl != null
                  ? Padding(
                      padding: const EdgeInsets.all(12),
                      child: NetImage(existingUrl))
                  : const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_outlined,
                            size: 48, color: AppColors.primary),
                        SizedBox(height: 8),
                        Text('Tap untuk unggah gambar',
                            style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('JPG / PNG / WEBP, maks. 2 MB',
                            style: TextStyle(
                                color: AppColors.muted, fontSize: 12)),
                      ],
                    ),
        ),
      ),
      if (hasImage)
        TextButton.icon(
            onPressed: onTap,
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Ganti gambar')),
    ]);
  }
}
