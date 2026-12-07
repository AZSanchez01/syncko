import 'package:flutter/material.dart';

import '../global_components/app_page_title.dart';

class SettingsTopBar extends StatelessWidget implements PreferredSizeWidget {
  const SettingsTopBar({super.key});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(title: const AppPageTitle('Settings'));
  }
}
