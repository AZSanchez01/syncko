import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../../models/app_settings.dart';
import '../global_components/app_theme.dart';
import 'section_header.dart';
import 'stepper_row.dart';

class PlanningSection extends StatelessWidget {
  final VoidCallback onChanged;

  const PlanningSection({super.key, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final settings = appController.settings.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SettingsSectionHeader('PLANNING & AUTO-SCHEDULER'),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Workload Distribution',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const SizedBox(height: 6),
                DropdownButton<WorkloadMode>(
                  value: settings.workload,
                  isExpanded: true,
                  isDense: true,
                  underline: const SizedBox(),
                  dropdownColor: kSurfaceStrong,
                  style: const TextStyle(color: kText, fontSize: 13),
                  items: const [
                    DropdownMenuItem<WorkloadMode>(
                      value: WorkloadMode.balanced,
                      child: Row(
                        children: [
                          Icon(Icons.balance, size: 16),
                          SizedBox(width: 8),
                          Text('Balanced', style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                    DropdownMenuItem<WorkloadMode>(
                      value: WorkloadMode.frontLoad,
                      child: Row(
                        children: [
                          Icon(Icons.fast_forward, size: 16),
                          SizedBox(width: 8),
                          Text('Front-load', style: TextStyle(fontSize: 13)),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      settings.workload = val;
                      onChanged();
                    }
                  },
                ),
                const SizedBox(height: 6),
                Text(
                  settings.workload == WorkloadMode.balanced
                      ? 'Spreads work evenly across days to reduce peak stress.'
                      : 'Schedules tasks as early as possible.',
                  style: const TextStyle(color: kTextMuted, fontSize: 11),
                ),
                const Divider(height: 16),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  title: const Text(
                    'Auto-rebalance',
                    style: TextStyle(fontSize: 13),
                  ),
                  subtitle: const Text(
                    'Re-plan automatically when changes occur',
                    style: TextStyle(color: kTextMuted, fontSize: 11),
                  ),
                  value: settings.autoRebalance,
                  onChanged: (val) {
                    settings.autoRebalance = val;
                    onChanged();
                  },
                ),
                const Divider(height: 16),
                SettingsStepperRow(
                  title: 'Finish before deadline by',
                  subtitle: 'Safety buffer period',
                  value: settings.bufferDays,
                  unit: 'd',
                  min: 0,
                  max: 3,
                  onChanged: (value) {
                    settings.bufferDays = value;
                    onChanged();
                  },
                ),
                const Divider(height: 16),
                SettingsStepperRow(
                  title: 'Plan ahead window',
                  subtitle: 'Lookahead horizon for tasks',
                  value: settings.cutoffWeeks,
                  unit: 'w',
                  min: 2,
                  max: 8,
                  onChanged: (value) {
                    settings.cutoffWeeks = value;
                    onChanged();
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
