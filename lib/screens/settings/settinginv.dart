import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../controllers/settings/backup_service.dart' show BackupService;
import '../../controllers/settings/system_settings_controller.dart';
import '../../core/config/app_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<SystemSettingsController>().load());
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = context.watch<SystemSettingsController>();
    final bool isNetworkTerminal = !AppConfig.baseUrl.contains('127.0.0.1') &&
        !AppConfig.baseUrl.contains('localhost');

    if (ctrl.loading || ctrl.settings == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final s = ctrl.settings!;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Data & Security', [
            if (!isNetworkTerminal)
              _switchTile(
                'Enable Cloud Backup',
                'Automatically sync your store data to Cloud',
                s.isCloudEnabled,
                (bool newValue) async {
                  setState(() => s.isCloudEnabled = newValue);

                  final success = await BackupService.toggleCloudSync(newValue);
                  ctrl.save(s);

                  if (mounted) {
                    if (success) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(newValue
                              ? 'Cloud backup enabled successfully!'
                              : 'Cloud backup paused.'),
                          backgroundColor:
                              newValue ? Colors.green : Colors.orange,
                        ),
                      );
                    } else {
                      setState(() => s.isCloudEnabled = !newValue);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text('Failed to update setting. Check internet.'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
              ),
            _switchTile(
              'Enable Notifications',
              'Show app notifications and alerts',
              s.enableNotifications,
              (v) async {
                final previous = s.enableNotifications;
                setState(() => s.enableNotifications = v);

                try {
                  await ctrl.save(s);
                } catch (e) {
                  if (!mounted) return;
                  setState(() => s.enableNotifications = previous);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        e.toString().replaceFirst('Exception:', '').trim(),
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
            ),
          ]),
          _section('Inventory Settings', [
            _switchTile(
              'Enable Auto Reorder Alert',
              'Notify when stock falls below reorder level',
              s.autoReorder,
              (v) => setState(() {
                s.autoReorder = v;
                ctrl.save(s);
              }),
            ),
            _switchTile(
              'Allow Negative Stock',
              'Allow issue even if stock is insufficient',
              s.allowNegativeStock,
              (v) => setState(() {
                s.allowNegativeStock = v;
                ctrl.save(s);
              }),
            ),
          ]),
          _section('Approval Rules', [
            _switchTile(
              'Damage Approval Required',
              'Manager approval required for damage entry',
              s.damageApprovalRequired,
              (v) => setState(() {
                s.damageApprovalRequired = v;
                ctrl.save(s);
              }),
            ),
          ]),
          _section('Audit & Compliance', [
            _switchTile(
              'Enable Audit Log',
              'Track all stock changes and edits',
              s.enableAuditLog,
              (v) => setState(() {
                s.enableAuditLog = v;
                ctrl.save(s);
              }),
            ),
          ]),
          _section('Printing', [
            _switchTile(
              'Auto Print on Save',
              'Automatically print after save',
              s.autoPrintOnSave,
              (v) => setState(() {
                s.autoPrintOnSave = v;
                ctrl.save(s);
              }),
            ),
          ]),
          // const SizedBox(height: 20),
          // Align(
          //   alignment: Alignment.centerRight,
          //   child: FilledButton.icon(
          //     icon: const Icon(Icons.save),
          //     label: const Text('Save Settings'),
          //     onPressed: () async {
          //       await ctrl.save(s);
          //       ScaffoldMessenger.of(context).showSnackBar(
          //         const SnackBar(content: Text('Settings saved successfully')),
          //       );
          //     },
          //   ),
          // ),
        ],
      ),
    );
  }

  // ---------------- HELPERS ----------------
  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _switchTile(
    String title,
    String subtitle,
    bool value,
    ValueChanged<bool> onChanged,
  ) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      title: Text(title),
      subtitle: Text(subtitle),
    );
  }
}
