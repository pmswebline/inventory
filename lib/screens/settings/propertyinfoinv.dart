import 'package:flutter/material.dart';

import '../../controllers/settings/property_info_controller.dart';
import '../../models/common/property_info_model.dart';

class PropertyInfoScreen extends StatefulWidget {
  final int outletid;
  const PropertyInfoScreen({super.key, required this.outletid});

  @override
  State<PropertyInfoScreen> createState() => _PropertyInfoScreenState();
}

class _PropertyInfoScreenState extends State<PropertyInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  // ---------------- CONTROLLERS ----------------
  late final PropertyInfoController ctrl;
  final _propertyName = TextEditingController();
  final _legalName = TextEditingController();
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pin = TextEditingController();
  final _contactPerson = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _gstNo = TextEditingController();
  final _panNo = TextEditingController();
  final _fssaiNo = TextEditingController();

  bool _active = true;

  @override
  void initState() {
    super.initState();
    ctrl = PropertyInfoController();
    _loadFromApi();
  }

  // ---------------- LOAD DATA ----------------
  Future<void> _loadFromApi() async {
    await ctrl.load();
    final d = ctrl.data;
    if (d == null) return;

    setState(() {
      _propertyName.text = d.propertyName;
      _legalName.text = d.legalName;
      _address.text = d.address;
      _city.text = d.city;
      _state.text = d.state;
      _pin.text = d.pinCode;
      _contactPerson.text = d.contactPerson;
      _mobile.text = d.mobile;
      _email.text = d.email;
      _gstNo.text = d.gstNo;
      _panNo.text = d.panNo;
      _fssaiNo.text = d.fssaiNo;
      _active = d.isActive;
    });
  }

  // ---------------- SAVE ----------------
  void _save() async {
    if (!_formKey.currentState!.validate()) return;

    final payload = PropertyInfo(
      propertyName: _propertyName.text,
      legalName: _legalName.text,
      address: _address.text,
      city: _city.text,
      state: _state.text,
      pinCode: _pin.text,
      contactPerson: _contactPerson.text,
      mobile: _mobile.text,
      email: _email.text,
      gstNo: _gstNo.text,
      panNo: _panNo.text,
      fssaiNo: _fssaiNo.text,
      isActive: _active,
    );

    await ctrl.save(payload);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Property information saved')),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(title: const Text('Property Information')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              _sectionCard(
                title: 'Property Details',
                children: [
                  _field(_propertyName, 'Property Name'),
                  _field(_legalName, 'Legal Name'),
                ],
              ),
              _sectionCard(
                title: 'Address',
                children: [
                  _field(_address, 'Address',
                      width: double.infinity, maxLines: 2),
                  _field(_city, 'City'),
                  _field(_state, 'State'),
                  _field(_pin, 'PIN Code', isNumber: true),
                ],
              ),
              _sectionCard(
                title: 'Contact Information',
                children: [
                  _field(_contactPerson, 'Contact Person'),
                  _field(_mobile, 'Mobile', isNumber: true),
                  _field(_email, 'Email',
                      validator: (v) => v != null && v.contains('@')
                          ? null
                          : 'Invalid email'),
                ],
              ),
              _sectionCard(
                title: 'Tax & Registration',
                children: [
                  _field(_gstNo, 'GST No'),
                  _field(_panNo, 'PAN No'),
                  _field(_fssaiNo, 'FSSAI No (Optional)', required: false),
                ],
              ),
              _sectionCard(
                title: 'Branding',
                children: [
                  ListTile(
                    leading: const Icon(Icons.image),
                    title: const Text('Property Logo'),
                    subtitle: const Text('Used on bills and reports'),
                    trailing: FilledButton(
                      onPressed: () {
                        // TODO: logo picker
                      },
                      child: const Text('Upload'),
                    ),
                  ),
                ],
              ),
              _sectionCard(
                title: 'Status',
                children: [
                  SwitchListTile(
                    title: const Text('Active'),
                    subtitle:
                        const Text('Inactive property cannot generate bills'),
                    value: _active,
                    onChanged: (v) => setState(() => _active = v),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.icon(
                  icon: const Icon(Icons.save),
                  label: const Text('Save'),
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HELPERS =================
  Widget _sectionCard({required String title, required List<Widget> children}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const Divider(),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: children,
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController c,
    String label, {
    bool isNumber = false,
    bool required = true,
    int maxLines = 1,
    double width = 240,
    String? Function(String?)? validator,
  }) {
    return SizedBox(
      width: width,
      child: TextFormField(
        controller: c,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        validator: validator ??
            (required
                ? (v) => v == null || v.isEmpty ? 'Required' : null
                : null),
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}
