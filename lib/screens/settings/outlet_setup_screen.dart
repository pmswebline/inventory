import 'package:flutter/material.dart';
import 'package:inventory/screens/auth/inventorylogin.dart';

import '../../controllers/public/outlet_controller.dart';
import '../../controllers/public/recovery_controller.dart';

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

  // States
  bool _saving = false;
  bool _isVerifying = false;
  bool _isVerified = false;
  bool _isRecovering = false;

  // Recovery Data Storage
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
        _outletCode.clear(); // Clear so user can type their existing code
      }
    });
  }

  // ================= 1. NEW CLIENT SETUP =================
  Future<void> _saveNew() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      await outletCtrl.createOutlet({
        'outlet_code': _outletCode.text.trim(),
        'outlet_name': _outletName.text.trim(),
        'outlet_type': _outletType,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Outlet created successfully')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const InventoryLoginScreen()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // ================= 2. RECOVERY: VERIFY =================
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

  // ================= 3. RECOVERY: EXECUTE =================
  Future<void> _executeRecovery() async {
    setState(() => _isRecovering = true);

    try {
      await recoveryCtrl.executeRecovery(
          _verifiedFolderId!, _verifiedClientData!);

      // If no exception is thrown, it was a success!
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
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const InventoryLoginScreen()));
            },
            child: const Text("Restart Now"),
          )
        ],
      ),
    );
  }

  // ================= UI =================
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
                  /// Header
                  const Center(
                    child: Icon(Icons.storefront, size: 60, color: Colors.blue),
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

                  /// Mode Switcher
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

                  /// Input: Outlet Code
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _inputField(
                          controller: _outletCode,
                          label: "Outlet Code",
                          hint: "Example: LG01",
                          icon: Icons.tag,
                          // Readonly if making a new client, or if already verified during recovery
                          readOnly: _mode == SetupMode.newClient || _isVerified,
                        ),
                      ),
                      if (_mode == SetupMode.existingClient &&
                          !_isVerified) ...[
                        const SizedBox(width: 12),
                        SizedBox(
                          height: 56, // Match height of TextFormField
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

                  /// Input: Outlet Name
                  _inputField(
                    controller: _outletName,
                    label: "Outlet Name",
                    hint: _mode == SetupMode.newClient
                        ? "Hotel / Restaurant Name"
                        : "Auto-filled after verify...",
                    icon: Icons.business,
                    readOnly: _mode ==
                        SetupMode
                            .existingClient, // Always readonly in recovery mode
                  ),

                  const SizedBox(height: 18),

                  /// Input: Dropdown (Only show for new setups)
                  if (_mode == SetupMode.newClient) ...[
                    _dropdown(),
                    const SizedBox(height: 28),
                  ],

                  if (_mode == SetupMode.existingClient)
                    const SizedBox(height: 28),

                  /// Action Button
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
                            // Disable Recover button until verified!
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

  // ================= INPUT FIELD =================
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
        fillColor: readOnly
            ? const Color(0xffE9ECEF)
            : const Color(0xffF7F9FC), // Darker gray if readonly
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ================= DROPDOWN =================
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
