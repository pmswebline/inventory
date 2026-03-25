import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:inventory/screens/auth/inventorylogin.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../controllers/public/outlet_controller.dart';
import '../../controllers/public/recovery_controller.dart';
import '../../core/config/app_config.dart';

enum SetupMode { newClient, existingClient }

class OutletSetupScreen extends StatefulWidget {
  const OutletSetupScreen({super.key});

  @override
  State<OutletSetupScreen> createState() => _OutletSetupScreenState();
}

class _OutletSetupScreenState extends State<OutletSetupScreen> {
  final _formKey = GlobalKey<FormState>();

  final _outletCode = TextEditingController();
  final _outletName = TextEditingController();

  String _outletType = 'HOTEL';
  SetupMode _mode = SetupMode.newClient;

  bool _saving = false;
  bool _isVerifying = false;
  bool _isVerified = false;
  bool _isRecovering = false;

  String? _verifiedFolderId;
  Map<String, dynamic>? _verifiedClientData;

  final outletCtrl = OutletController();
  final recoveryCtrl = RecoveryController();

  @override
  void initState() {
    super.initState();
    _generateAndSetNewCode();
  }

  void _generateAndSetNewCode() {
    final now = DateTime.now();
    String two(int n) => n.toString().padLeft(2, '0');
    _outletCode.text =
        "OUTLET${now.year}${two(now.month)}${two(now.day)}${two(now.hour)}${two(now.minute)}";
  }

  void _switchMode(SetupMode newMode) {
    setState(() {
      _mode = newMode;
      _isVerified = false;
      _outletName.clear();

      if (_mode == SetupMode.newClient) {
        _generateAndSetNewCode();
      } else {
        _outletCode.clear();
      }
    });
  }

  Future<void> _addOutletToConfig(String newOutletCode) async {
    if (!AppConfig.outlets.contains(newOutletCode)) {
      List<String> updatedOutlets = List.from(AppConfig.outlets)
        ..add(newOutletCode);
      await AppConfig.saveConfig(AppConfig.baseUrl, updatedOutlets);
    }
  }

  Future<void> _saveNew() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final code = _outletCode.text.trim();
      final response = await outletCtrl.createOutlet({
        'outlet_code': code,
        'outlet_name': _outletName.text.trim(),
        'outlet_type': _outletType,
      });

      await _addOutletToConfig(code);

      if (!mounted) return;

      if (response['data'] != null &&
          response['data']['admin_credentials'] != null) {
        final creds = response['data']['admin_credentials'];

        await _showCredentialsDialog(
            code, creds['username'], creds['password']);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Outlet created successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showCredentialsDialog(
      String outletCode, String username, String password) async {
    final String exportText = "=== SYSTEM SETUP CREDENTIALS ===\n"
        "Date: ${DateTime.now().toString().split('.')[0]}\n"
        "Outlet Code: $outletCode\n"
        "Admin Username: $username\n"
        "Admin Password: $password\n"
        "================================\n"
        "Please keep this file secure.";

    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        bool hasSaved = false;

        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.admin_panel_settings,
                      color: Colors.blue, size: 32),
                  SizedBox(width: 12),
                  Text('System Setup Complete'),
                ],
              ),
              content: SizedBox(
                width: 450,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.warning_amber_rounded,
                              color: Colors.orange),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Save these credentials immediately. For security purposes, this password is encrypted and cannot be shown again.",
                              style:
                                  TextStyle(color: Colors.brown, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: Column(
                        children: [
                          _credentialRow('Outlet Code', outletCode),
                          const Divider(height: 24),
                          _credentialRow('Username', username),
                          const Divider(height: 24),
                          _credentialRow('Password', password),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actionsAlignment: MainAxisAlignment.spaceBetween,
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              actions: [
                Row(
                  children: [
                    Tooltip(
                      message: "Copy to Clipboard",
                      child: OutlinedButton(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: exportText));
                          setState(() {
                            hasSaved = true;
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content:
                                    Text('Credentials copied to clipboard!'),
                                backgroundColor: Colors.green),
                          );
                        },
                        style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(16)),
                        child: const Icon(Icons.copy, size: 20),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Tooltip(
                      message: "Save as .txt File",
                      child: OutlinedButton(
                        onPressed: () async {
                          try {
                            final Directory? downloadsDir =
                                await getDownloadsDirectory();

                            if (downloadsDir == null) {
                              throw Exception(
                                  "Could not locate the Downloads directory on this system.");
                            }

                            final String filePath = p.join(downloadsDir.path,
                                'Admin_Credentials_$outletCode.txt');
                            final file = File(filePath);

                            await file.writeAsString(exportText);

                            setState(() {
                              hasSaved = true;
                            });

                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Saved to Downloads: Admin_Credentials_$outletCode.txt'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                    'Failed to save file: ${e.toString().replaceAll('Exception:', '').trim()}'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.all(16)),
                        child: const Icon(Icons.download, size: 20),
                      ),
                    ),
                  ],
                ),
                FilledButton.icon(
                  onPressed: hasSaved
                      ? () => Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const InventoryLoginScreen()),
                          )
                      : null,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text("I've saved them. Continue"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _credentialRow(String label, String value) {
    return Row(
      children: [
        SizedBox(
            width: 100,
            child: Text(label,
                style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 13))),
        Expanded(
            child: SelectableText(value,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: Colors.black87))),
      ],
    );
  }

  Future<void> _verifyRecovery() async {
    if (_outletCode.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter an Outlet Code')));
      return;
    }

    setState(() => _isVerifying = true);

    final result = await recoveryCtrl.verifyOutlet(_outletCode.text.trim());

    if (result.success) {
      setState(() {
        _isVerified = true;
        _verifiedFolderId = result.folderId;
        _verifiedClientData = result.clientData;
        _outletName.text =
            _verifiedClientData!['property_name'] ?? 'Unknown Property';
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result.message),
        backgroundColor: Colors.green,
      ));
    } else {
      setState(() => _isVerified = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(result.message),
        backgroundColor: Colors.red,
      ));
    }

    setState(() => _isVerifying = false);
  }

  Future<void> _executeRecovery() async {
    setState(() => _isRecovering = true);

    try {
      await recoveryCtrl.executeRecovery(
          _verifiedFolderId!, _verifiedClientData!);

      final code = _outletCode.text.trim();
      await _addOutletToConfig(code);

      if (!mounted) return;
      _showRestartDialog();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(e.toString()),
        backgroundColor: Colors.red,
      ));
    } finally {
      if (mounted) setState(() => _isRecovering = false);
    }
  }

  void _showRestartDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("🎉 Recovery Complete"),
        content: const Text(
            "The system has been fully restored from the cloud. Please restart the application to apply all configurations and database settings."),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                    builder: (context) => const InventoryLoginScreen()),
                (route) => false,
              );
            },
            child: const Text("Restart Now"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF5F7FB),
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 520,
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(blurRadius: 30, color: Colors.black.withOpacity(.08))
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      const Center(
                        child: Icon(Icons.storefront,
                            size: 60, color: Colors.blue),
                      ),
                      if (AppConfig.outlets.isNotEmpty)
                        Positioned(
                          left: 0,
                          child: IconButton(
                            icon: const Icon(Icons.arrow_back),
                            onPressed: () => Navigator.pop(context),
                          ),
                        )
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Center(
                    child: Text(
                      "System Setup",
                      style:
                          TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: RadioListTile<SetupMode>(
                          title: const Text("Initial Setup"),
                          value: SetupMode.newClient,
                          groupValue: _mode,
                          onChanged: (val) => _switchMode(val!),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      Expanded(
                        child: RadioListTile<SetupMode>(
                          title: const Text("Existing Client"),
                          value: SetupMode.existingClient,
                          groupValue: _mode,
                          onChanged: (val) => _switchMode(val!),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 40),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _inputField(
                          controller: _outletCode,
                          label: "Outlet Code",
                          hint: "Example: LG01",
                          icon: Icons.tag,
                          readOnly: _mode == SetupMode.newClient || _isVerified,
                        ),
                      ),
                      if (_mode == SetupMode.existingClient &&
                          !_isVerified) ...[
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 56,
                          child: FilledButton.tonal(
                            onPressed: _isVerifying ? null : _verifyRecovery,
                            child: _isVerifying
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2))
                                : const Text("Verify"),
                          ),
                        )
                      ]
                    ],
                  ),
                  const SizedBox(height: 18),
                  _inputField(
                    controller: _outletName,
                    label: "Outlet Name",
                    hint: _mode == SetupMode.newClient
                        ? "Hotel / Restaurant Name"
                        : "Auto-filled after verify...",
                    icon: Icons.business,
                    readOnly: _mode == SetupMode.existingClient,
                  ),
                  const SizedBox(height: 18),
                  if (_mode == SetupMode.newClient) ...[
                    _dropdown(),
                    const SizedBox(height: 28),
                  ],
                  if (_mode == SetupMode.existingClient)
                    const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: _mode == SetupMode.newClient
                        ? FilledButton(
                            onPressed: _saving ? null : _saveNew,
                            child: _saving
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Text("Create Outlet",
                                    style: TextStyle(fontSize: 16)),
                          )
                        : FilledButton(
                            onPressed: (_isVerified && !_isRecovering)
                                ? _executeRecovery
                                : null,
                            style: FilledButton.styleFrom(
                              backgroundColor:
                                  _isVerified ? Colors.green : Colors.grey,
                            ),
                            child: _isRecovering
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2, color: Colors.white))
                                : const Text("Recover System",
                                    style: TextStyle(fontSize: 16)),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _inputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      validator: (v) => v == null || v.trim().isEmpty ? "Required field" : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: readOnly ? const Color(0xffE9ECEF) : const Color(0xffF7F9FC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Widget _dropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _outletType,
      decoration: InputDecoration(
        labelText: "Outlet Type",
        prefixIcon: const Icon(Icons.category),
        filled: true,
        fillColor: const Color(0xffF7F9FC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
      items: const [
        DropdownMenuItem(value: 'HOTEL', child: Text('Hotel')),
        DropdownMenuItem(value: 'RESTAURANT', child: Text('Restaurant')),
        DropdownMenuItem(value: 'CAFE', child: Text('Cafe')),
        DropdownMenuItem(value: 'BAR', child: Text('Bar')),
      ],
      onChanged: (v) => setState(() => _outletType = v!),
    );
  }
}
