import 'package:flutter/material.dart';
import 'dart:io';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/auth/token_storage.dart';
import '../../controllers/settings/backup_service.dart' show BackupService;
import '../../controllers/settings/system_settings_controller.dart';
import '../../core/config/app_config.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isAdmin = false;
  bool _isDeletingData = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<SystemSettingsController>().load());
    _loadRole();
  }

  Future<void> _loadRole() async {
    final role = await TokenStorage.getRole();
    if (!mounted) return;
    setState(() => _isAdmin = (role ?? '').toUpperCase() == 'ADMIN');
  }

  Future<void> _showDeleteTransactionalDataDialog() async {
    final reasonCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    final deletedBy = (await TokenStorage.getUser())?['username']?.toString() ??
        'ADMIN';

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Delete Transactional Data'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'This will delete only transactional data for the current outlet. Master data will be kept.',
                    ),
                    const SizedBox(height: 12),
                    Text('Deleted by admin: $deletedBy'),
                    const SizedBox(height: 12),
                    TextField(
                      controller: reasonCtrl,
                      minLines: 2,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Reason *',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: confirmCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Type: delete all data confirm',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: _isDeletingData
                      ? null
                      : () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  onPressed: _isDeletingData
                      ? null
                      : () async {
                          final reason = reasonCtrl.text.trim();
                          final confirmText = confirmCtrl.text.trim();
                          if (reason.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter reason'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }
                          if (confirmText.toLowerCase() !=
                              'delete all data confirm') {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Please type exact text: delete all data confirm',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return;
                          }

                          setState(() => _isDeletingData = true);
                          setDialogState(() {});
                          try {
                            await ApiClient.post(
                              ApiEndpoints.deleteTransactionalData,
                              {
                                'reason': reason,
                                'confirm_text': confirmText,
                              },
                            );
                            if (!mounted) return;
                            Navigator.of(dialogContext).pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Transactional data deleted for current outlet.',
                                ),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (_) {
                          } finally {
                            if (mounted) {
                              setState(() => _isDeletingData = false);
                              setDialogState(() {});
                            }
                          }
                        },
                  child: _isDeletingData
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Delete'),
                ),
              ],
            );
          },
        );
      },
    );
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
            if (!isNetworkTerminal)
              ListTile(
                leading: const Icon(Icons.backup),
                title: const Text('Take Backup'),
                subtitle: const Text('Create backup and save to Downloads'),
                trailing: FilledButton(
                  onPressed: () async {
                    try {
                      final path =
                          await BackupService.takeManualBackupToDownloads();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            path == null ? 'Backup created' : 'Backup saved: $path',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;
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
                  child: const Text('Take Backup'),
                ),
              ),
            if (!isNetworkTerminal)
              ListTile(
                leading: const Icon(Icons.restore),
                title: const Text('Restore Backup'),
                subtitle:
                    const Text('Select .enc or .sql backup file and restore'),
                trailing: FilledButton(
                  onPressed: () async {
                    final pick = await FilePicker.platform.pickFiles(
                      type: FileType.custom,
                      allowedExtensions: ['enc', 'sql'],
                    );
                    if (pick == null || pick.files.single.path == null) return;

                    if (!mounted) return;
                    final confirm = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Confirm Restore'),
                            content: const Text(
                              'This replaces the whole database with the selected backup. Outlets and users created after that backup may be removed. Continue?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx, false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(ctx, true),
                                child: const Text('Restore'),
                              ),
                            ],
                          ),
                        ) ??
                        false;

                    if (!confirm) return;

                    try {
                      await BackupService.restoreManualBackupFile(
                        File(pick.files.single.path!),
                      );
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Backup restored successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      if (!mounted) return;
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
                  child: const Text('Restore'),
                ),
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
          if (_isAdmin)
            _section('Danger Zone', [
              ListTile(
                leading: const Icon(Icons.delete_forever, color: Colors.red),
                title: const Text('Delete All Transactional Data'),
                subtitle: const Text(
                  'Current outlet only. Master data will not be deleted.',
                ),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(backgroundColor: Colors.red),
                  onPressed:
                      _isDeletingData ? null : _showDeleteTransactionalDataDialog,
                  child: const Text('Delete'),
                ),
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
