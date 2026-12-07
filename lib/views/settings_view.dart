import 'package:flutter/material.dart';

import '../controllers/app_controller.dart';
import 'settings_view_components/data_management_section.dart';
import 'settings_view_components/notifications_section.dart';
import 'settings_view_components/planning_section.dart';
import 'settings_view_components/scheduling_hours_section.dart';
import 'settings_view_components/settings_top_bar.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  void _update() {
    setState(() {});
    appController.settingsChanged();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const SettingsTopBar(),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        children: [
          PlanningSection(onChanged: _update),
          const SizedBox(height: 8),
          SchedulingHoursSection(onChanged: _update),
          const SizedBox(height: 8),
          const NotificationsSection(),
          const SizedBox(height: 8),
          const DataManagementSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
