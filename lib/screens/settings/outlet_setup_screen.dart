import 'package:flutter/material.dart';

import '../../controllers/public/outlet_controller.dart';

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
  bool _saving = false;

  final outletCtrl = OutletController();

  // ================= SAVE =================
  Future<void> _save() async {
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

      Navigator.pushReplacementNamed(context, '/login');
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      setState(() => _saving = false);
    }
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
                BoxShadow(
                  blurRadius: 30,
                  color: Colors.black.withOpacity(.08),
                )
              ],
            ),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// ================= HEADER =================
                  const Center(
                    child: Icon(
                      Icons.storefront,
                      size: 60,
                      color: Colors.blue,
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Center(
                    child: Text(
                      "Setup Your Outlet",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Center(
                    child: Text(
                      "Create your outlet to start using the system",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),

                  const SizedBox(height: 32),

                  /// ================= FORM =================
                  _inputField(
                    controller: _outletCode,
                    label: "Outlet Code",
                    hint: "Example: LG01",
                    icon: Icons.tag,
                  ),

                  const SizedBox(height: 18),

                  _inputField(
                    controller: _outletName,
                    label: "Outlet Name",
                    hint: "Hotel / Restaurant Name",
                    icon: Icons.business,
                  ),

                  const SizedBox(height: 18),

                  _dropdown(),

                  const SizedBox(height: 28),

                  /// ================= BUTTON =================
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
                              "Create Outlet",
                              style: TextStyle(fontSize: 16),
                            ),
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
  }) {
    return TextFormField(
      controller: controller,
      validator: (v) => v == null || v.trim().isEmpty ? "Required field" : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: const Color(0xffF7F9FC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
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
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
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
