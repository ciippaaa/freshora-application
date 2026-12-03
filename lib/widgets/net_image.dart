import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// Gambar dari server dengan placeholder saat loading/gagal.
class NetImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  const NetImage(this.url, {super.key, this.fit = BoxFit.contain});

  @override
  Widget build(BuildContext context) {
    if (url == null) return _placeholder();
    return Image.network(
      url!,
      fit: fit,
      loadingBuilder: (c, child, p) => p == null
          ? child
          : const Center(
              child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2))),
      errorBuilder: (_, __, ___) => _placeholder(),
    );
  }

  Widget _placeholder() => const Center(
      child: Icon(Icons.image_outlined, size: 40, color: AppColors.muted));
}
