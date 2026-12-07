import 'package:flutter/material.dart';

import '../../controllers/app_controller.dart';
import '../global_components/app_theme.dart';
import '../global_components/ui_timing.dart';
import 'section_header.dart';

class DataManagementSection extends StatelessWidget {
  const DataManagementSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SettingsSectionHeader('DATA MANAGEMENT'),
        Card(
          child: Column(
            children: [
              ListTile(
                dense: true,
                visualDensity: VisualDensity.compact,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                leading: const Icon(
                  Icons.dataset_outlined,
                  color: kPrimary,
                  size: 18,
                ),
                title: const Text(
                  'Load Sample Data',
                  style: TextStyle(fontSize: 13),
                ),
                subtitle: const Text(
                  'Populate courses, timetable, events and sample tasks',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                onTap: () async {
                  await appController.loadSampleData();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Sample data loaded successfully.'),
                        duration: kSnackBarDuration,
                      ),
                    );
                  }
                },
              ),
              const Divider(height: 1),
              ListTile(
                dense: true,
                visualDensity: VisualDensity.compact,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                leading: const Icon(
                  Icons.delete_forever,
                  color: kStatusLate,
                  size: 18,
                ),
                title: const Text(
                  'Delete All Data',
                  style: TextStyle(color: kStatusLate, fontSize: 13),
                ),
                subtitle: const Text(
                  'Erase all tasks, classes, events and reset settings',
                  style: TextStyle(color: kTextMuted, fontSize: 11),
                ),
                onTap: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text(
                        'Delete all data?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      content: const Text(
                        'This will erase all tasks, events, courses, and timetable slots. This action cannot be undone.',
                        style: TextStyle(fontSize: 13),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(context, true),
                          style: FilledButton.styleFrom(
                            backgroundColor: kStatusLate,
                          ),
                          child: const Text('Erase Everything'),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await appController.clearAllData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('All data cleared.'),
                          duration: kSnackBarDuration,
                        ),
                      );
                    }
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
