
import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';

class HomeBanner extends StatefulWidget {
  final int count;

  const HomeBanner({
    super.key,
    required this.count,
  });

  @override
  State<HomeBanner> createState() => _HomeBannerState();
}

class _HomeBannerState extends State<HomeBanner>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFFE9D99B),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Row(
                  children: [
                    Icon(
                      Icons.eco_rounded,
                      color: Color(0xFF6D8B60),
                      size: 17,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'FRESHORA MARKET',
                      style: TextStyle(
                        color: Color(0xFF6D8B60),
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Segar setiap hari,\nlangsung dari petani.',
                  style: TextStyle(
                    color: Color(0xFF344D38),
                    fontSize: 19,
                    height: 1.3,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Text(
                    '${widget.count} produk tersedia',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            flex: 4,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                final value = _controller.value;

                return Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 135,
                      height: 135,
                      decoration: const BoxDecoration(
                        color: Color(0xFFDCE8C9),
                        shape: BoxShape.circle,
                      ),
                    ),

                    // Jeruk
                    _animatedFruit(
                      emoji: '🍊',
                      size: 42,
                      left: 15,
                      top: 12,
                      y: -6 * value,
                      rotation: -0.08 * value,
                    ),

                    // Anggur
                    _animatedFruit(
                      emoji: '🍇',
                      size: 38,
                      right: 0,
                      top: 42,
                      y: 7 * value,
                      rotation: 0.10 * value,
                    ),

                    // Stroberi
                    _animatedFruit(
                      emoji: '🍓',
                      size: 39,
                      left: 8,
                      bottom: 17,
                      y: 6 * value,
                      rotation: 0.08 * value,
                    ),

                    // Nanas
                    _animatedFruit(
                      emoji: '🍍',
                      size: 43,
                      right: 28,
                      bottom: 12,
                      y: -7 * value,
                      rotation: -0.10 * value,
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _animatedFruit({
    required String emoji,
    required double size,
    double? left,
    double? right,
    double? top,
    double? bottom,
    required double y,
    required double rotation,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      bottom: bottom,
      child: Transform.translate(
        offset: Offset(0, y),
        child: Transform.rotate(
          angle: rotation,
          child: Text(
            emoji,
            style: TextStyle(fontSize: size),
          ),
        ),
      ),
    );
  }
}
