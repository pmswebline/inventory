import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/reports/expiry_report_controller.dart';
import '../../models/reports/expiry_report_model.dart';
import '../../utils/date_picker_helper.dart';

class ExpiryReportScreen extends StatefulWidget {
  const ExpiryReportScreen({super.key});

  @override
  State<ExpiryReportScreen> createState() => _ExpiryReportScreenState();
}

class _ExpiryReportScreenState extends State<ExpiryReportScreen> {
  final ctrl = ExpiryReportController();

  DateTime fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime toDate = DateTime.now().add(const Duration(days: 30));

  final _fromCtrl = TextEditingController();
  final _toCtrl = TextEditingController();
  String search = '';

  @override
  void initState() {
    super.initState();
    _fromCtrl.text = DateFormat('dd-MMM-yyyy').format(fromDate);
    _toCtrl.text = DateFormat('dd-MMM-yyyy').format(toDate);
    _load();
  }

  Future<void> _load() async {
    ctrl.fromDate = fromDate;
    ctrl.toDate = toDate;
    ctrl.search = search;
    await ctrl.load();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Expiry Report'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _filterCard(),
            const SizedBox(height: 12),
            Expanded(child: _reportBody()),
          ],
        ),
      ),
    );
  }

  Widget _filterCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Wrap(
        spacing: 20,
        runSpacing: 18,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _modernDateField('From Date', _fromCtrl, _pickFromDate),
          _modernDateField('To Date', _toCtrl, _pickToDate),
          SizedBox(
            width: 280,
            child: TextField(
              decoration: InputDecoration(
                labelText: 'Search Item / Code',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (v) {
                search = v;
                _load();
              },
            ),
          ),
          FilledButton.icon(
            icon: const Icon(Icons.refresh),
            label: const Text('Generate'),
            onPressed: _load,
          ),
        ],
      ),
    );
  }

  Widget _reportBody() {
    if (ctrl.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (ctrl.items.isEmpty) {
      return const Center(child: Text('No expiry items found'));
    }

    return _table(ctrl.items);
  }

  Widget _table(List<ExpiryReportItem> items) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          columns: const [
            DataColumn(label: Text('Item Code')),
            DataColumn(label: Text('Item Name')),
            DataColumn(label: Text('Brand')),
            DataColumn(label: Text('Unit')),
            DataColumn(label: Text('Expiry Date')),
            DataColumn(label: Text('Days Left')),
            DataColumn(label: Text('Received Qty')),
            DataColumn(label: Text('Available Qty')),
          ],
          rows: items.map((r) {
            return DataRow(
              cells: [
                DataCell(Text(r.itemCode)),
                DataCell(Text(r.itemName)),
                DataCell(Text(r.brand)),
                DataCell(Text(r.unit)),
                DataCell(Text(_formatDate(r.expiryDate))),
                DataCell(_daysLeftChip(r.daysLeft)),
                DataCell(Text(r.receivedQty.toStringAsFixed(2))),
                DataCell(Text(r.availableQty.toStringAsFixed(2))),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _daysLeftChip(int days) {
    Color color;
    if (days <= 0) {
      color = Colors.red;
    } else if (days <= 7) {
      color = Colors.orange;
    } else if (days <= 30) {
      color = Colors.amber;
    } else {
      color = Colors.green;
    }

    return Chip(
      backgroundColor: color.withOpacity(0.15),
      label: Text(
        '$days',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat('dd-MMM-yyyy').format(date);
  }

  Widget _modernDateField(
      String label, TextEditingController controller, VoidCallback onTap) {
    return SizedBox(
      width: 200,
      child: TextField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: const Icon(Icons.calendar_today),
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
        onTap: onTap,
      ),
    );
  }

  Future<void> _pickFromDate() async {
    final d = await pickSingleDate(context: context, initialDate: fromDate);
    if (d != null) {
      setState(() {
        fromDate = d;
        _fromCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
      });
      _load();
    }
  }

  Future<void> _pickToDate() async {
    final d = await pickSingleDate(context: context, initialDate: toDate);
    if (d != null) {
      setState(() {
        toDate = d;
        _toCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
      });
      _load();
    }
  }
}
