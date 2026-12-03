
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../home/home_screen.dart';
import '../manage/manage_screen.dart';
import '../profile/profile_screen.dart';
import '../cart/cart_screen.dart';
import '../orders/order_history_screen.dart';
import '../orders/manage_orders_screen.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/nav_item.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ProductProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = context.watch<AuthProvider>().isAdmin;

    final items = <NavItem>[
      const NavItem(
        'Home',
        Icons.home_outlined,
        Icons.home_rounded,
        HomeScreen(),
      ),
      if (isAdmin)
        const NavItem(
          'Kelola',
          Icons.inventory_2_outlined,
          Icons.inventory_2,
          ManageScreen(),
        ),
      if (isAdmin)
        const NavItem(
          'Pesanan',
          Icons.receipt_long_outlined,
          Icons.receipt_long,
          ManageOrdersScreen(),
        )
      else
        const NavItem(
          'Pesanan',
          Icons.receipt_long_outlined,
          Icons.receipt_long,
          OrderHistoryScreen(),
        ),
      const NavItem(
        'Keranjang',
        Icons.shopping_cart_outlined,
        Icons.shopping_cart,
        CartScreen(),
      ),
      const NavItem(
        'Profil',
        Icons.person_outline,
        Icons.person,
        ProfileScreen(),
      ),
    ];

    if (_index >= items.length) {
      _index = 0;
    }

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: List.generate(items.length, (i) {
          final isActive = _index == i;

          return Offstage(
            offstage: !isActive,
            child: TickerMode(
              enabled: isActive,
              child: AnimatedOpacity(
                opacity: isActive ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: AnimatedSlide(
                  offset: isActive
                      ? Offset.zero
                      : const Offset(0.025, 0),
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: items[i].page,
                ),
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: AppBottomNav(
        items: items,
        index: _index,
        onTap: (i) {
          if (i == _index) return;
          setState(() => _index = i);
        },
      ),
    );
  }
}
