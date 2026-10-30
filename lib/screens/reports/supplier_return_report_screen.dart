import 'dart:io';

import 'package:excel/excel.dart' as exc;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/reports/supplier_return_report_controller.dart';
import '../../models/reports/supplier_return_report_model.dart';
import '../../utils/date_picker_helper.dart';
import '../../widgets/scrollable_data_table.dart';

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
        actions: [
          IconButton(
            tooltip: 'Export Excel',
            icon: const Icon(Icons.file_download),
            onPressed: ctrl.items.isEmpty ? null : exportToExcel,
          ),
          IconButton(
            tooltip: 'Export PDF',
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: ctrl.items.isEmpty ? null : exportToPdf,
          ),
          const SizedBox(width: 8),
        ],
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
    return ScrollableDataTable(child: DataTable(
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
            DataColumn(label: Text('Tax %')),
            DataColumn(label: Text('Tax Amount')),
            DataColumn(label: Text('Amount (Incl. Tax)')),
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
                DataCell(Text(r.tax.toStringAsFixed(2))),
                DataCell(Text(r.taxAmount.toStringAsFixed(2))),
                DataCell(Text(r.netAmount.toStringAsFixed(2))),
                DataCell(Text(r.remarks ?? '')),
              ],
            );
          }).toList(),
        ));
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

  double get _subtotal => ctrl.items.fold(0, (sum, item) => sum + item.amount);
  double get _taxTotal => ctrl.items.fold(0, (sum, item) => sum + item.taxAmount);
  double get _grandTotal => ctrl.items.fold(0, (sum, item) => sum + item.netAmount);

  Future<void> exportToExcel() async {
    final excel = exc.Excel.createExcel();
    final sheet = excel['Supplier Return Report'];
    final headers = ['Return No', 'Date', 'GRN No', 'Supplier', 'Item', 'Brand', 'Code', 'Qty', 'Rate', 'Tax %', 'Subtotal', 'Tax Amount', 'Total', 'Remarks'];
    var row = 0;
    sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value = exc.TextCellValue('SUPPLIER RETURN REPORT');
    row++;
    sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: row)).value = exc.TextCellValue('From: ${DateFormat('dd-MMM-yyyy').format(fromDate)}  To: ${DateFormat('dd-MMM-yyyy').format(toDate)}');
    row += 2;
    for (var col = 0; col < headers.length; col++) {
      final cell = sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));
      cell.value = exc.TextCellValue(headers[col]);
      cell.cellStyle = exc.CellStyle(bold: true, fontColorHex: exc.ExcelColor.fromHexString('#FFFFFF'), backgroundColorHex: exc.ExcelColor.fromHexString('#305496'));
    }
    row++;
    for (final item in ctrl.items) {
      final values = [exc.TextCellValue(item.returnNo), exc.TextCellValue(_formatDate(item.returnDate)), exc.TextCellValue(item.grnNo), exc.TextCellValue(item.supplier), exc.TextCellValue(item.itemName), exc.TextCellValue(item.brand), exc.TextCellValue(item.itemCode), exc.DoubleCellValue(item.qty), exc.DoubleCellValue(item.rate), exc.DoubleCellValue(item.tax), exc.DoubleCellValue(item.amount), exc.DoubleCellValue(item.taxAmount), exc.DoubleCellValue(item.netAmount), exc.TextCellValue(item.remarks ?? '')];
      for (var col = 0; col < values.length; col++) {
        sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row)).value = values[col];
      }
      row++;
    }
    row++;
    sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: 9, rowIndex: row)).value = exc.TextCellValue('Totals');
    sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: 10, rowIndex: row)).value = exc.DoubleCellValue(_subtotal);
    sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: 11, rowIndex: row)).value = exc.DoubleCellValue(_taxTotal);
    sheet.cell(exc.CellIndex.indexByColumnRow(columnIndex: 12, rowIndex: row)).value = exc.DoubleCellValue(_grandTotal);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/SupplierReturnReport_${DateTime.now().millisecondsSinceEpoch}.xlsx');
    await file.writeAsBytes(excel.encode()!);
    await OpenFile.open(file.path);
  }

  Future<void> exportToPdf() async {
    final pdf = pw.Document();
    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(24),
      header: (_) => pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
        pw.Text('Supplier Return Report', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.Text('From: ${DateFormat('dd-MMM-yyyy').format(fromDate)}  To: ${DateFormat('dd-MMM-yyyy').format(toDate)}'),
      ]),
      footer: (context) => pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Page ${context.pageNumber} of ${context.pagesCount}')),
      build: (_) => [
        pw.Table.fromTextArray(
          headers: const ['Return No', 'Date', 'GRN No', 'Supplier', 'Item', 'Brand', 'Code', 'Qty', 'Rate', 'Tax %', 'Subtotal', 'Tax', 'Total', 'Remarks'],
          headerDecoration: const pw.BoxDecoration(color: PdfColors.blueGrey700),
          headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 8),
          cellStyle: const pw.TextStyle(fontSize: 8),
          data: ctrl.items.map((item) => [item.returnNo, _formatDate(item.returnDate), item.grnNo, item.supplier, item.itemName, item.brand, item.itemCode, item.qty.toStringAsFixed(2), item.rate.toStringAsFixed(2), item.tax.toStringAsFixed(2), item.amount.toStringAsFixed(2), item.taxAmount.toStringAsFixed(2), item.netAmount.toStringAsFixed(2), item.remarks ?? '']).toList(),
        ),
        pw.SizedBox(height: 12),
        pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text('Subtotal: ${_subtotal.toStringAsFixed(2)}   Tax: ${_taxTotal.toStringAsFixed(2)}   Total: ${_grandTotal.toStringAsFixed(2)}', style: pw.TextStyle(fontWeight: pw.FontWeight.bold))),
      ],
    ));
    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

}
