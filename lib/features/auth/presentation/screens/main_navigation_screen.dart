import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../sellers/presentation/screens/ready_order_screen.dart';
import '../../../sellers/presentation/screens/sellers_screen.dart';
import '../../../warehouse/presentation/screens/warehouse_screen.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../orders/presentation/screens/orders_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final int buyerTg;

  const MainNavigationScreen({
    super.key,
    required this.buyerTg,
  });

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  late final List<Widget> _screens = [
    const SellersScreen(),
    OrdersScreen(buyerTg: widget.buyerTg),
    ReadyOrderScreen(buyerTg: widget.buyerTg),
    WarehouseScreen(buyerTg: widget.buyerTg),
    const ProfileScreen(),
  ];

  void _onDestinationSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.grey.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 72,
            backgroundColor: colorScheme.surface,
            indicatorColor: colorScheme.primary.withValues(alpha: 0.10),
            indicatorShape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
            labelTextStyle:
                WidgetStateProperty.resolveWith<TextStyle?>((states) {
              final selected = states.contains(WidgetState.selected);

              return TextStyle(
                fontSize: 10.5,
                fontWeight:
                    selected ? FontWeight.w600 : FontWeight.w400,
                color: selected
                    ? colorScheme.primary
                    : Colors.grey.shade600,
              );
            }),
            iconTheme:
                WidgetStateProperty.resolveWith<IconThemeData?>((states) {
              final selected = states.contains(WidgetState.selected);

              return IconThemeData(
                size: 22,
                color: selected
                    ? colorScheme.primary
                    : Colors.grey.shade600,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationSelected,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            animationDuration: const Duration(milliseconds: 250),
            elevation: 0,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Главная',
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined),
                selectedIcon: Icon(Icons.receipt_long_rounded),
                label: 'Заказы',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmark_border_rounded),
                selectedIcon: Icon(Icons.bookmark_rounded),
                label: 'Избранное',
              ),
              NavigationDestination(
                icon: Icon(Icons.warehouse_outlined),
                selectedIcon: Icon(Icons.warehouse_rounded),
                label: 'Склад',
              ),
              NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Профиль',
              ),
            ],
          ),
        ),
      ),
    );
  }
}