import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/inventory/numbering_settings_controller.dart';
import '../../models/inventory/numbering_setting_model.dart';

class NumberingSettingsScreen extends StatefulWidget {
  const NumberingSettingsScreen({super.key});

  @override
  State<NumberingSettingsScreen> createState() =>
      _NumberingSettingsScreenState();
}

class _NumberingSettingsScreenState extends State<NumberingSettingsScreen> {
  // ---------------- DATE ----------------
  DateTime poDate = DateTime(2007, 4, 8);
  DateTime recDate = DateTime(2007, 4, 8);
  DateTime indentDate = DateTime(2007, 4, 8);
  final NumberingSettingsController ctrl = NumberingSettingsController();

  // ---------------- CONTROLLERS ----------------
  final poStartNo = TextEditingController();
  final poPrefix = TextEditingController();
  final poPostfix = TextEditingController();

  final recStartNo = TextEditingController();
  final recPrefix = TextEditingController();
  final recPostfix = TextEditingController();

  final indentStartNo = TextEditingController();
  final indentPrefix = TextEditingController();
  final indentPostfix = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    await ctrl.load();

    final po = ctrl.getByModule('PO');
    final rec = ctrl.getByModule('RECEIVING');
    final ind = ctrl.getByModule('INDENT');

    if (po != null) {
      poDate = po.startDate;
      poStartNo.text = po.startNo.toString();
      poPrefix.text = po.prefix;
      poPostfix.text = po.postfix;
    }

    if (rec != null) {
      recDate = rec.startDate;
      recStartNo.text = rec.startNo.toString();
      recPrefix.text = rec.prefix;
      recPostfix.text = rec.postfix;
    }

    if (ind != null) {
      indentDate = ind.startDate;
      indentStartNo.text = ind.startNo.toString();
      indentPrefix.text = ind.prefix;
      indentPostfix.text = ind.postfix;
    }

    setState(() {});
  }

  // ---------------- SAVE ----------------
  Future<void> _applySettings() async {
    final settings = [
      NumberingSetting(
        module: 'PO',
        startDate: poDate,
        startNo: int.parse(poStartNo.text),
        prefix: poPrefix.text,
        postfix: poPostfix.text,
      ),
      NumberingSetting(
        module: 'RECEIVING',
        startDate: recDate,
        startNo: int.parse(recStartNo.text),
        prefix: recPrefix.text,
        postfix: recPostfix.text,
      ),
      NumberingSetting(
        module: 'INDENT',
        startDate: indentDate,
        startNo: int.parse(indentStartNo.text),
        prefix: indentPrefix.text,
        postfix: indentPostfix.text,
      ),
    ];

    await ctrl.save(settings);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Numbering settings applied')),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(title: const Text('Numbering Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _section(
              'Purchase Order No',
              poDate,
              (d) => setState(() => poDate = d),
              poStartNo,
              poPrefix,
              poPostfix,
            ),
            _section(
              'Receiving No',
              recDate,
              (d) => setState(() => recDate = d),
              recStartNo,
              recPrefix,
              recPostfix,
            ),
            _section(
              'Indent No',
              indentDate,
              (d) => setState(() => indentDate = d),
              indentStartNo,
              indentPrefix,
              indentPostfix,
            ),
            const SizedBox(height: 20),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Apply Settings'),
                onPressed: _applySettings,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= SECTION =================
  Widget _section(
    String title,
    DateTime date,
    ValueChanged<DateTime> onDateChange,
    TextEditingController startNo,
    TextEditingController prefix,
    TextEditingController postfix,
  ) {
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
              children: [
                _dateField(date, onDateChange),
                _field(startNo, 'Start No From'),
                _field(prefix, 'Prefix'),
                _field(postfix, 'Postfix'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ================= COMMON =================
  Widget _field(TextEditingController c, String label) {
    return SizedBox(
      width: 200,
      child: TextField(
        controller: c,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  Widget _dateField(DateTime d, ValueChanged<DateTime> onChanged) {
    final controller = TextEditingController(
      text: DateFormat('dd-MMM-yyyy').format(d),
    );

    return SizedBox(
      width: 200,
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: const InputDecoration(
          labelText: 'Start Date',
          suffixIcon: Icon(Icons.calendar_today),
        ),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: d,
            firstDate: DateTime(2000),
            lastDate: DateTime(2100),
          );
          if (picked != null) {
            onChanged(picked);
          }
        },
      ),
    );
  }
}
