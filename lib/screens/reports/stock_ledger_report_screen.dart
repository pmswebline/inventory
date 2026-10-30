import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/reports/stock_ledger_report_controller.dart';

class StockLedgerReportScreen extends StatefulWidget {
  const StockLedgerReportScreen({super.key});

  @override
  State<StockLedgerReportScreen> createState() =>
      _StockLedgerReportScreenState();
}

class _StockLedgerReportScreenState extends State<StockLedgerReportScreen> {
  final ctrl = StockLedgerReportController();
  final searchCtrl = TextEditingController();
  final fromCtrl = TextEditingController();
  final toCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    fromCtrl.text = DateFormat('dd-MMM-yyyy').format(ctrl.fromDate);
    toCtrl.text = DateFormat('dd-MMM-yyyy').format(ctrl.toDate);
  }

  Future<void> _pickFrom() async {
    final d = await showDatePicker(
      context: context,
      initialDate: ctrl.fromDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    setState(() {
      ctrl.fromDate = d;
      fromCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
    });
  }

  Future<void> _pickTo() async {
    final d = await showDatePicker(
      context: context,
      initialDate: ctrl.toDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    setState(() {
      ctrl.toDate = d;
      toCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
    });
  }

  Future<void> _generate() async {
    ctrl.search = searchCtrl.text.trim();
    await ctrl.load();
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Stock Ledger Report'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _filterCard(),
            const SizedBox(height: 12),
            Expanded(
              child: ctrl.loading
                  ? const Center(child: CircularProgressIndicator())
                  : ctrl.data.isEmpty
                      ? const Center(child: Text('Select filter and click Generate'))
                      : _reportBody(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterCard() {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _dateField('From Date', fromCtrl, _pickFrom),
          _dateField('To Date', toCtrl, _pickTo),
          SizedBox(
            width: 280,
            child: TextField(
              controller: searchCtrl,
              decoration: _modernInputDecoration('Search Item / Ref / Type')
                  .copyWith(prefixIcon: const Icon(Icons.search)),
            ),
          ),
          SizedBox(
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _generate,
              icon: const Icon(Icons.play_arrow),
              label: const Text('Generate'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportBody() {
    final totalIn = ctrl.data.fold<double>(0, (s, e) => s + e.qtyIn);
    final totalOut = ctrl.data.fold<double>(0, (s, e) => s + e.qtyOut);
    final totalNet = ctrl.data.fold<double>(0, (s, e) => s + e.netQty);

    return Column(
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _chip('Rows', ctrl.data.length.toDouble(), Colors.blue),
                const SizedBox(width: 12),
                _chip('Total IN', totalIn, Colors.green),
                const SizedBox(width: 12),
                _chip('Total OUT', totalOut, Colors.red),
                const SizedBox(width: 12),
                _chip('Net', totalNet, totalNet >= 0 ? Colors.teal : Colors.red),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                columns: const [
                  DataColumn(label: Text('Date')),
                  DataColumn(label: Text('Item Code')),
                  DataColumn(label: Text('Item Name')),
                  DataColumn(label: Text('Brand')),
                  DataColumn(label: Text('Unit')),
                  DataColumn(label: Text('Txn Type')),
                  DataColumn(label: Text('Ref No')),
                  DataColumn(label: Text('IN Qty')),
                  DataColumn(label: Text('OUT Qty')),
                  DataColumn(label: Text('Net Qty')),
                  DataColumn(label: Text('Balance')),
                ],
                rows: List.generate(ctrl.data.length, (i) {
                  final e = ctrl.data[i];
                  return DataRow(
                    color: WidgetStateProperty.all(
                      i.isEven ? Colors.grey.shade50 : Colors.white,
                    ),
                    cells: [
                      DataCell(Text(DateFormat('dd-MMM-yyyy').format(e.txnDate))),
                      DataCell(Text(e.itemCode)),
                      DataCell(Text(e.itemName)),
                      DataCell(Text(e.brand)),
                      DataCell(Text(e.unit)),
                      DataCell(Text(e.txnType)),
                      DataCell(Text(e.refNo)),
                      DataCell(Text(
                        e.qtyIn.toStringAsFixed(2),
                        style: const TextStyle(
                            color: Colors.green, fontWeight: FontWeight.w600),
                      )),
                      DataCell(Text(
                        e.qtyOut.toStringAsFixed(2),
                        style: const TextStyle(
                            color: Colors.red, fontWeight: FontWeight.w600),
                      )),
                      DataCell(Text(
                        e.netQty.toStringAsFixed(2),
                        style: TextStyle(
                          color: e.netQty >= 0 ? Colors.teal : Colors.red,
                          fontWeight: FontWeight.w600,
                        ),
                      )),
                      DataCell(Text(
                        e.runningBalance.toStringAsFixed(2),
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      )),
                    ],
                  );
                }),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _dateField(
      String label, TextEditingController controller, VoidCallback onTap) {
    return SizedBox(
      width: 190,
      child: TextField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        decoration: _modernInputDecoration(label)
            .copyWith(prefixIcon: const Icon(Icons.calendar_today)),
      ),
    );
  }

  InputDecoration _modernInputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.grey.shade100,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _chip(String label, double value, Color color) {
    return Chip(
      backgroundColor: color.withOpacity(.14),
      label: Text(
        '$label : ${value.toStringAsFixed(2)}',
        style: TextStyle(color: color, fontWeight: FontWeight.bold),
      ),
    );
  }
}
