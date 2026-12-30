import 'package:flutter/material.dart';

import '../core/app_navigation.dart';

class RoleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const RoleAppBar({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      actions: [
        IconButton(
          onPressed: () => logoutToLogin(context),
          tooltip: 'تسجيل الخروج',
          icon: const Icon(Icons.logout),
        ),
      ],
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
