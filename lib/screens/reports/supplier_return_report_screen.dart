import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/reports/supplier_return_report_controller.dart';
import '../../models/reports/supplier_return_report_model.dart';
import '../../utils/date_picker_helper.dart';

class SupplierReturnReportScreen extends StatefulWidget {
  const SupplierReturnReportScreen({super.key});

  @override
  State<SupplierReturnReportScreen> createState() =>
      _SupplierReturnReportScreenState();
}

class _SupplierReturnReportScreenState
    extends State<SupplierReturnReportScreen> {
  final ctrl = SupplierReturnReportController();

  DateTime fromDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime toDate = DateTime.now();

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
        title: const Text('Supplier Return Report'),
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
                labelText: 'Search Item / Supplier / GRN',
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
      return const Center(child: Text('No supplier returns found'));
    }

    return _table(ctrl.items);
  }

  Widget _table(List<SupplierReturnReportItem> items) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowColor: WidgetStateProperty.all(
            Theme.of(context).colorScheme.surfaceContainerHighest,
          ),
          columns: const [
            DataColumn(label: Text('Return No')),
            DataColumn(label: Text('Date')),
            DataColumn(label: Text('GRN No')),
            DataColumn(label: Text('Supplier')),
            DataColumn(label: Text('Item')),
            DataColumn(label: Text('Brand')),
            DataColumn(label: Text('Code')),
            DataColumn(label: Text('Qty')),
            DataColumn(label: Text('Rate')),
            DataColumn(label: Text('Amount')),
            DataColumn(label: Text('Remarks')),
          ],
          rows: items.map((r) {
            return DataRow(
              cells: [
                DataCell(Text(r.returnNo)),
                DataCell(Text(_formatDate(r.returnDate))),
                DataCell(Text(r.grnNo)),
                DataCell(Text(r.supplier)),
                DataCell(Text(r.itemName)),
                DataCell(Text(r.brand)),
                DataCell(Text(r.itemCode)),
                DataCell(Text(r.qty.toStringAsFixed(2))),
                DataCell(Text(r.rate.toStringAsFixed(2))),
                DataCell(Text(r.amount.toStringAsFixed(2))),
                DataCell(Text(r.remarks ?? '')),
              ],
            );
          }).toList(),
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
