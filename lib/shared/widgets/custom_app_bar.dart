import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:badges/badges.dart' as badges;
import '../../core/theme/app_theme.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showBack;
  final bool showCart;
  final bool showSearch;
  final int cartCount;
  final VoidCallback? onCartTap;
  final VoidCallback? onSearchTap;
  final List<Widget>? actions;

  const CustomAppBar({
    super.key,
    required this.title,
    this.showBack = false,
    this.showCart = false,
    this.showSearch = false,
    this.cartCount = 0,
    this.onCartTap,
    this.onSearchTap,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      centerTitle: true,
      leading: showBack
          ? IconButton(
              icon: const Icon(LucideIcons.arrowLeft),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      actions: [
        if (showSearch)
          IconButton(
            icon: const Icon(LucideIcons.search),
            onPressed: onSearchTap,
          ),
        if (showCart)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: cartCount > 0
                  ? badges.Badge(
                      badgeContent: Text(
                        cartCount > 9 ? '9+' : cartCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                        ),
                      ),
                      badgeStyle: const badges.BadgeStyle(
                        badgeColor: AppTheme.errorColor,
                      ),
                      child: const Icon(LucideIcons.shoppingCart),
                    )
                  : const Icon(LucideIcons.shoppingCart),
              onPressed: onCartTap,
            ),
          ),
        ...?actions,
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class SearchAppBar extends StatelessWidget implements PreferredSizeWidget {
  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onClear;

  const SearchAppBar({
    super.key,
    required this.controller,
    this.hintText = 'Search products...',
    this.onChanged,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(LucideIcons.arrowLeft),
        onPressed: () => Navigator.pop(context),
      ),
      title: TextField(
        controller: controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          hintStyle: const TextStyle(color: AppTheme.textTertiary),
        ),
        onChanged: onChanged,
      ),
      actions: [
        if (controller.text.isNotEmpty)
          IconButton(
            icon: const Icon(LucideIcons.x),
            onPressed: () {
              controller.clear();
              onClear?.call();
            },
          ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
