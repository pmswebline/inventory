import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/auth/token_storage.dart';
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
  DateTime poDate = DateTime(2026, 1, 1);
  DateTime recDate = DateTime(2026, 1, 1);
  DateTime issueDate = DateTime(2026, 1, 1);
  DateTime damageDate = DateTime(2026, 1, 1);
  DateTime requestDate = DateTime(2026, 1, 1);
  final NumberingSettingsController ctrl = NumberingSettingsController();
  String _fixedPrefix = '';

  // ---------------- CONTROLLERS ----------------
  final poStartNo = TextEditingController();
  final poPrefix = TextEditingController();
  final poPostfix = TextEditingController();

  final recStartNo = TextEditingController();
  final recPrefix = TextEditingController();
  final recPostfix = TextEditingController();

  final issueStartNo = TextEditingController();
  final issuePrefix = TextEditingController();
  final issuePostfix = TextEditingController();

  final damageStartNo = TextEditingController();
  final damagePrefix = TextEditingController();
  final damagePostfix = TextEditingController();

  final requestStartNo = TextEditingController();
  final requestPrefix = TextEditingController();
  final requestPostfix = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    await _loadOutletPrefix();
    await ctrl.load();

    final po = ctrl.getByModule('PO');
    final rec = ctrl.getByModule('RECEIVING');
    final issue = ctrl.getByModule('ISSUE') ?? ctrl.getByModule('INDENT');
    final dmg = ctrl.getByModule('DAMAGE');
    final req = ctrl.getByModule('REQUEST');

    if (po != null) {
      poDate = po.startDate;
      poStartNo.text = po.startNo.toString();
      poPrefix.text = po.prefix.isNotEmpty ? po.prefix : _fixedPrefix;
      poPostfix.text = po.postfix;
    } else {
      poPrefix.text = _fixedPrefix;
    }

    if (rec != null) {
      recDate = rec.startDate;
      recStartNo.text = rec.startNo.toString();
      recPrefix.text = rec.prefix.isNotEmpty ? rec.prefix : _fixedPrefix;
      recPostfix.text = rec.postfix;
    } else {
      recPrefix.text = _fixedPrefix;
    }

    if (issue != null) {
      issueDate = issue.startDate;
      issueStartNo.text = issue.startNo.toString();
      issuePrefix.text = issue.prefix.isNotEmpty ? issue.prefix : _fixedPrefix;
      issuePostfix.text = issue.postfix;
    } else {
      issuePrefix.text = _fixedPrefix;
    }

    if (dmg != null) {
      damageDate = dmg.startDate;
      damageStartNo.text = dmg.startNo.toString();
      damagePrefix.text = dmg.prefix.isNotEmpty ? dmg.prefix : _fixedPrefix;
      damagePostfix.text = dmg.postfix;
    } else {
      damagePrefix.text = _fixedPrefix;
    }

    if (req != null) {
      requestDate = req.startDate;
      requestStartNo.text = req.startNo.toString();
      requestPrefix.text = req.prefix.isNotEmpty ? req.prefix : _fixedPrefix;
      requestPostfix.text = req.postfix;
    } else {
      requestPrefix.text = _fixedPrefix;
    }

    setState(() {});
  }

  Future<void> _loadOutletPrefix() async {
    final user = await TokenStorage.getUser();
    final code = (user?['outlet_code'] ?? '').toString().trim();
    setState(() {
      _fixedPrefix = code.isNotEmpty ? '$code-' : '';
    });
  }

  // ---------------- SAVE ----------------
  Future<void> _applySettings() async {
    final prefixMap = <String, String>{
      'Purchase Order No': poPrefix.text.trim(),
      'Receiving No': recPrefix.text.trim(),
      'Issue No': issuePrefix.text.trim(),
      'Damage No': damagePrefix.text.trim(),
      'Request No': requestPrefix.text.trim(),
    };
    final emptyPrefixModules = prefixMap.entries
        .where((e) => e.value.isEmpty)
        .map((e) => e.key)
        .toList();
    if (emptyPrefixModules.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              'Prefix is required for: ${emptyPrefixModules.join(', ')}'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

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
        module: 'ISSUE',
        startDate: issueDate,
        startNo: int.parse(issueStartNo.text),
        prefix: issuePrefix.text,
        postfix: issuePostfix.text,
      ),
      NumberingSetting(
        module: 'DAMAGE',
        startDate: damageDate,
        startNo: int.parse(damageStartNo.text),
        prefix: damagePrefix.text,
        postfix: damagePostfix.text,
      ),
      NumberingSetting(
        module: 'REQUEST',
        startDate: requestDate,
        startNo: int.parse(requestStartNo.text),
        prefix: requestPrefix.text,
        postfix: requestPostfix.text,
      ),
    ];

    try {
      await ctrl.save(settings);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Numbering settings applied')),
      );
    } catch (e) {
      final msg = e.toString().replaceFirst('Exception:', '').trim();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            msg.isNotEmpty ? msg : 'Duplicate prefix not allowed',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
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
              'Issue No',
              issueDate,
              (d) => setState(() => issueDate = d),
              issueStartNo,
              issuePrefix,
              issuePostfix,
            ),
            _section(
              'Damage No',
              damageDate,
              (d) => setState(() => damageDate = d),
              damageStartNo,
              damagePrefix,
              damagePostfix,
            ),
            _section(
              'Request No',
              requestDate,
              (d) => setState(() => requestDate = d),
              requestStartNo,
              requestPrefix,
              requestPostfix,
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
  Widget _field(TextEditingController c, String label, {bool readOnly = false}) {
    return SizedBox(
      width: 200,
      child: TextField(
        controller: c,
        readOnly: readOnly,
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
