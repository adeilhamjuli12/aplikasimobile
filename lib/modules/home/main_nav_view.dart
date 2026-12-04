import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/app_theme.dart';
import '../dashboard/dashboard_view.dart';
import '../products/product_list_view.dart';
import '../profile/profile_view.dart';
import '../stock/stock_view.dart';

class MainNavView extends StatelessWidget {
  const MainNavView({super.key});

  @override
  Widget build(BuildContext context) {
    final currentIndex = 0.obs;

    final pages = const [
      DashboardView(),
      ProductListView(),
      StockView(),
      ProfileView(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(index: currentIndex.value, children: pages),
        bottomNavigationBar: Container(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppTheme.border)),
          ),
          child: NavigationBar(
            selectedIndex: currentIndex.value,
            onDestinationSelected: (i) => currentIndex.value = i,
            backgroundColor: Colors.white,
            indicatorColor: AppTheme.accent.withValues(alpha: 0.12),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.grid_view_outlined),
                selectedIcon: Icon(
                  Icons.grid_view_rounded,
                  color: AppTheme.accent,
                ),
                label: 'Dashboard',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(
                  Icons.shopping_bag_rounded,
                  color: AppTheme.accent,
                ),
                label: 'Produk',
              ),
              NavigationDestination(
                icon: Icon(Icons.inventory_2_outlined),
                selectedIcon: Icon(
                  Icons.inventory_2_rounded,
                  color: AppTheme.accent,
                ),
                label: 'Stok',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(
                  Icons.person_rounded,
                  color: AppTheme.accent,
                ),
                label: 'Profil',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
