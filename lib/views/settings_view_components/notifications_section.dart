import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../global_components/app_theme.dart';
import '../global_components/ui_timing.dart';
import 'section_header.dart';

class NotificationsSection extends StatelessWidget {
  const NotificationsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SettingsSectionHeader('NOTIFICATIONS'),
        Card(
          child: ListTile(
            dense: true,
            visualDensity: VisualDensity.compact,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            title: const Text(
              'Send Test Notification',
              style: TextStyle(fontSize: 13),
            ),
            subtitle: const Text(
              'Shows an immediate local notification',
              style: TextStyle(color: kTextMuted, fontSize: 11),
            ),
            trailing: const Icon(Icons.notifications_outlined, size: 18),
            onTap: () async {
              final sent = await appController.notifications
                  .showTestNotification();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      sent
                          ? 'Test notification sent.'
                          : 'Could not send test notification.',
                    ),
                    duration: kSnackBarDuration,
                  ),
                );
              }
            },
          ),
        ),
      ],
    );
  }
}
