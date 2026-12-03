
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/product_card.dart';
import 'widgets/category_chips.dart';
import 'widgets/home_banner.dart';
import 'widgets/home_header.dart';
import 'widgets/home_search_bar.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final name = auth.user?.name ?? '';
    final photoUrl = auth.user?.profilePicture;

    final pp = context.watch<ProductProvider>();
    final items = pp.filtered;

    return Container(
      color: AppColors.bg,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 430,
            child: Image.asset(
              'assets/home.jpg',
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
            ),
          ),

          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 490,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.bg.withOpacity(0.08),
                    AppColors.bg.withOpacity(0.65),
                    AppColors.bg,
                  ],
                  stops: const [0.0, 0.40, 0.78, 1.0],
                ),
              ),
            ),
          ),

          SafeArea(
            bottom: false,
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => context.read<ProductProvider>().load(),
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          HomeHeader(
                            name: name,
                            photoUrl: photoUrl,
                          ),
                          const SizedBox(height: 22),
                          HomeSearchBar(
                            onChanged:
                                context.read<ProductProvider>().setQuery,
                          ),
                          const SizedBox(height: 22),
                          HomeBanner(count: pp.products.length),
                          const SizedBox(height: 28),
                          if (pp.categories.isNotEmpty) ...[
                            _sectionTitle('Kategori'),
                            const SizedBox(height: 14),
                            CategoryChips(
                              categories: pp.categories,
                              selectedId: pp.selectedCategory,
                              onSelected:
                                  context.read<ProductProvider>().setCategory,
                            ),
                            const SizedBox(height: 28),
                          ],
                          _sectionTitle('Produk Segar'),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  if (pp.loading && pp.products.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      ),
                    )
                  else if (pp.error != null && pp.products.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: ErrorView(
                        message: pp.error!,
                        onRetry: () =>
                            context.read<ProductProvider>().load(),
                      ),
                    )
                  else if (items.isEmpty)
                    const SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          'Belum ada produk.',
                          style: TextStyle(color: AppColors.muted),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 16,
                          crossAxisSpacing: 14,
                          childAspectRatio: .78,
                        ),
                        delegate: SliverChildBuilderDelegate(
                          (_, i) => ProductCard(
                            product: items[i],
                            index: i,
                          ),
                          childCount: items.length,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF344D38),
        fontSize: 21,
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
      ),
    );
  }
}
