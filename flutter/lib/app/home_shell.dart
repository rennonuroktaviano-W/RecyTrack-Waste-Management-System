import 'package:flutter/material.dart';

import '../core/resident_scope.dart';
import '../features/billing/billing_page.dart';
import '../features/chat/chat_page.dart';
import '../features/history/history_page.dart';
import '../features/home/home_page.dart';
import '../shared/resident_controller.dart';
import '../shared/widgets/auto_refresh.dart';
import '../shared/widgets/motion.dart';
import 'theme.dart';

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _items = [
    (HomeTab.home, 'Beranda', Icons.home_outlined, AppColors.yellow),
    (HomeTab.billing, 'Iuran', Icons.credit_card_outlined, AppColors.sky),
    (HomeTab.history, 'Riwayat', Icons.schedule_outlined, AppColors.green),
    (HomeTab.chat, 'Pesan', Icons.chat_bubble_outline, AppColors.pink),
  ];

  static const _pages = [
    (HomeTab.home, HomePage()),
    (HomeTab.billing, BillingPage()),
    (HomeTab.history, HistoryPage()),
    (HomeTab.chat, ChatPage()),
  ];

  @override
  Widget build(BuildContext context) {
    final controller = ResidentScope.of(context);
    return AutoRefresh(
      onRefresh: controller.refresh,
      child: Scaffold(
        body: IndexedStack(
          index: controller.tab.index,
          children: [
            for (final (tab, page) in _pages)
              TabReveal(isOpen: controller.tab == tab, child: page),
          ],
        ),
        bottomNavigationBar: DecoratedBox(
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: AppColors.line)),
          ),
          child: NavigationBar(
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.transparent,
            indicatorColor: _items[controller.tab.index].$4,
            selectedIndex: controller.tab.index,
            onDestinationSelected: (index) =>
                controller.openTab(HomeTab.values[index]),
            destinations: [
              for (final (_, label, icon, _) in _items)
                NavigationDestination(
                  icon: Icon(icon, color: AppColors.muted),
                  selectedIcon: Icon(icon, color: AppColors.ink),
                  label: label,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
