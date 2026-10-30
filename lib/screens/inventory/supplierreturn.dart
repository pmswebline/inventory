import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/supplier_return_controller.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../models/inventory/grn_item_model.dart';
import '../../core/auth/token_storage.dart';
import '../../widgets/scrollable_data_table.dart';

class SupplierReturnScreen extends StatefulWidget {
  const SupplierReturnScreen({super.key});

  @override
  State<SupplierReturnScreen> createState() => _SupplierReturnScreenState();
}

class _SupplierReturnScreenState extends State<SupplierReturnScreen> {
  DateTime selectedDate = DateTime.now();
  final dateCtrl = TextEditingController();
  final SupplierReturnController returnCtrl = SupplierReturnController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';

  List<String> grnList = [];
  String? selectedGrn;
  int? selectedGrnId;

  List<GrnItem> grnItems = [];
  List<SupplierReturnLine> returnItems = [];

  GrnItem? selectedGrnItem;
  SupplierReturnLine? editingReturnItem;
  double remainingQty = 0;

  final qtyCtrl = TextEditingController();
  final rateCtrl = TextEditingController();
  final valueCtrl = TextEditingController();
  final remarksCtrl = TextEditingController();

  int? _editIndex;

  @override
  void initState() {
    super.initState();
    _loadPropertyInfo();
    dateCtrl.text = DateFormat('dd-MMM-yyyy').format(selectedDate);
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });
  }

  void searchByDate() async {
    final d = DateFormat('yyyy-MM-dd').format(selectedDate);
    await returnCtrl.loadGrns(d);

    setState(() {
      grnList = returnCtrl.grns.map((e) => e['grn_no'].toString()).toList();
      selectedGrn = null;
      selectedGrnId = null;
      grnItems.clear();
      returnItems.clear();
      clearDetail();
    });
  }

  void loadGrnItems(String grnNo) async {
    final grn =
        returnCtrl.grns.firstWhere((e) => e['grn_no'].toString() == grnNo);
    selectedGrnId = grn['id'];
    await returnCtrl.loadGrnItems(grn['id']);

    setState(() {
      grnItems = returnCtrl.grnItems;
    });
  }

  void selectGrnItem(GrnItem e) async {
    final alreadyReturnedDB = await returnCtrl.getReturnedQty(e.grnItemId);

    setState(() {
      selectedGrnItem = e;
      editingReturnItem = null;

      remainingQty = e.qty - alreadyReturnedDB.toDouble();
      if (remainingQty < 0) remainingQty = 0;

      qtyCtrl.text = remainingQty.toString();
      rateCtrl.text = e.rate.toStringAsFixed(2);
      remarksCtrl.text = '';

      recalc();
    });
  }

  void recalc() {
    final q = double.tryParse(qtyCtrl.text) ?? 0;
    final r = double.tryParse(rateCtrl.text) ?? 0;
    valueCtrl.text = (q * r).toStringAsFixed(2);
  }

  void saveReturnItem() {
    if (selectedGrnItem == null) return;

    final qty = double.tryParse(qtyCtrl.text) ?? 0;

    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid return quantity")),
      );
      return;
    }

    final alreadyExists = returnItems.any(
      (e) => e.item.grnItemId == selectedGrnItem!.grnItemId && _editIndex == null,
    );

    if (alreadyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Item already added. Edit or delete existing item."),
        ),
      );
      return;
    }

    final item = SupplierReturnLine(
      item: selectedGrnItem!,
      qty: qty,
      remarks: remarksCtrl.text,
    );

    setState(() {
      if (_editIndex == null) {
        returnItems.add(item);
      } else {
        returnItems[_editIndex!] = item;
        _editIndex = null;
      }

      clearDetail();
    });
  }

  Future<void> editReturnItem(int index) async {
    final e = returnItems[index];
    final grn = grnItems.firstWhere(
      (x) => x.grnItemId == e.item.grnItemId,
    );
    final alreadyReturnedDB =
        await returnCtrl.getReturnedQty(e.item.grnItemId);
    setState(() {
      _editIndex = index;
      selectedGrnItem = grn;
      remainingQty = grn.qty - alreadyReturnedDB.toDouble();
      editingReturnItem = e;
      qtyCtrl.text = e.qty.toString();
      rateCtrl.text = grn.rate.toStringAsFixed(2);
      remarksCtrl.text = e.remarks ?? '';

      recalc();
    });
  }

  void clearDetail() {
    selectedGrnItem = null;
    editingReturnItem = null;
    qtyCtrl.clear();
    rateCtrl.clear();
    valueCtrl.clear();
    remarksCtrl.clear();
    _editIndex = null;
    setState(() {});
  }

  void finalclearDetail() {
    selectedGrnItem = null;
    editingReturnItem = null;
    qtyCtrl.clear();
    rateCtrl.clear();
    valueCtrl.clear();
    remarksCtrl.clear();
    _editIndex = null;
    returnItems.clear();
    setState(() {});
  }

  double get grnTotal => grnItems.fold(0, (s, e) => s + e.amount);
  double get grnTax => grnItems.fold(0, (s, e) => s + e.taxAmount);
  double get grnNetTotal => grnTotal + grnTax;
  double get returnTotal =>
      returnItems.fold(0, (s, e) => s + e.qty * e.item.rate);
  double get returnTax => returnItems.fold(
      0, (s, e) => s + e.qty * e.item.rate * e.item.tax / 100);
  double get returnNetTotal => returnTotal + returnTax;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Supplier Return"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _headerCard(),
            const SizedBox(height: 12),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: _grnTableCard()),
                  const SizedBox(width: 12),
                  Expanded(child: _returnTableCard()),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _detailEntryCard(),
            const SizedBox(height: 12),
            _footer(),
          ],
        ),
      ),
    );
  }

  Widget _headerCard() {
    return _card(
      title: 'Search GRN',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _dateField(),
          FilledButton.icon(
            icon: const Icon(Icons.search),
            onPressed: searchByDate,
            label: const Text('Search'),
          ),
          SizedBox(
            width: 180,
            child: DropdownButtonFormField<String>(
              initialValue: selectedGrn,
              items: grnList
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) {
                setState(() {
                  selectedGrn = v;
                  grnItems.clear();
                  returnItems.clear();
                  clearDetail();
                  if (v != null) loadGrnItems(v);
                });
              },
              decoration: const InputDecoration(labelText: 'GRN No'),
            ),
          ),
          _amountChip('GRN Subtotal', grnTotal),
          _amountChip('Tax', grnTax),
          _amountChip('GRN Total', grnNetTotal),
        ],
      ),
    );
  }

  Widget _grnTableCard() {
    return LayoutBuilder(builder: (context, constraints) {
      return SizedBox(
        height: constraints.maxHeight,
        child: ScrollableDataTable(child: DataTable(
              columns: const [
                DataColumn(label: Text('Item')),
                DataColumn(label: Text('Brand')),
                DataColumn(label: Text('Unit')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Rate')),
                DataColumn(label: Text('Tax %')),
                DataColumn(label: Text('Amount (Incl. Tax)')),
              ],
              rows: grnItems.map((e) {
                return DataRow(
                  selected: selectedGrnItem == e,
                  onSelectChanged: (_) => selectGrnItem(e),
                  cells: [
                    DataCell(Text(e.itemName)),
                    DataCell(Text(e.brand)),
                    DataCell(Text(e.unit)),
                    DataCell(Text(e.qty.toString())),
                    DataCell(Text(e.rate.toStringAsFixed(2))),
                    DataCell(Text(e.tax.toStringAsFixed(2))),
                    DataCell(Text(e.netAmount.toStringAsFixed(2))),
                  ],
                );
              }).toList(),
            )),
      );
    });
  }

  Widget _returnTableCard() {
    return LayoutBuilder(builder: (context, constraints) {
      return SizedBox(
        height: constraints.maxHeight,
        child: ScrollableDataTable(child: DataTable(
              columns: const [
                DataColumn(label: Text('Item')),
                DataColumn(label: Text('Brand')),
                DataColumn(label: Text('Qty')),
                DataColumn(label: Text('Rate')),
                DataColumn(label: Text('Tax %')),
                DataColumn(label: Text('Amount (Incl. Tax)')),
                DataColumn(label: Text('Action')),
              ],
              rows: List.generate(returnItems.length, (i) {
                final e = returnItems[i];
                return DataRow(cells: [
                  DataCell(Text(e.item.itemName)),
                  DataCell(Text(e.item.brand)),
                  DataCell(Text(e.qty.toString())),
                  DataCell(Text(e.item.rate.toStringAsFixed(2))),
                  DataCell(Text(e.item.tax.toStringAsFixed(2))),
                  DataCell(Text((e.qty * e.item.rate * (1 + e.item.tax / 100)).toStringAsFixed(2))),
                  DataCell(Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () => editReturnItem(i),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          setState(() {
                            _editIndex = null;
                            returnItems.removeAt(i);
                          });
                        },
                      ),
                    ],
                  )),
                ]);
              }),
            )),
      );
    });
  }

  Widget _detailEntryCard() {
    return _card(
      title: 'Return Entry',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          _roField('Item', selectedGrnItem?.itemName),
          _roField('Unit', selectedGrnItem?.unit),
          _editField(qtyCtrl, 'Return Qty', recalc),
          _editField(rateCtrl, 'Rate', recalc),
          _roField('Value', valueCtrl.text),
          _editFieldText(remarksCtrl, 'Remarks'),
          FilledButton.icon(
            icon: const Icon(Icons.add),
            label: Text(_editIndex == null ? 'Add Item' : 'Update Item'),
            onPressed: saveReturnItem,
          ),
          OutlinedButton(
            onPressed: clearDetail,
            child: const Text('Clear'),
          ),
          _amountChip('Subtotal', returnTotal),
          _amountChip('Tax', returnTax),
          _amountChip('Returned Total', returnNetTotal),
        ],
      ),
    );
  }

  Widget _footer() {
    return Align(
      alignment: Alignment.centerRight,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            icon: const Icon(Icons.save),
            onPressed: _saveReturn,
            label: const Text('Save'),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  Future<void> _saveReturn() async {
    if (returnItems.isEmpty || selectedGrnId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('GRN and items required')),
      );
      return;
    }

    final payload = returnItems.map((e) {
      return {
        'grn_item_id': e.item.grnItemId,
        'item_id': e.item.itemId,
        'item_code': e.item.itemCode,
        'qty': e.qty,
        'rate': e.item.rate,
        'remarks': e.remarks,
      };
    }).toList();

    await returnCtrl.saveReturn(
      grnId: selectedGrnId!,
      returnDate: DateFormat('yyyy-MM-dd').format(selectedDate),
      items: payload,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Supplier return saved')),
    );

    final shouldPrint = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Print Supplier Return"),
        content: const Text("Do you want to print this Supplier Return?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes"),
          ),
        ],
      ),
    );

    if (shouldPrint == true) {
      await _printReturn(selectedGrn ?? '');
    }

    finalclearDetail();
  }

  Future<void> _printReturn(String grnNo) async {
    final pdf = pw.Document();
    final property = propertyCtrl.data;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      property?.propertyName ?? '',
                      style: pw.TextStyle(
                        fontSize: 18,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.Text(property?.address ?? ''),
                    pw.Text("GSTIN: ${property?.gstNo ?? ''}"),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Text(
                  "SUPPLIER RETURN",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text("GRN No: $grnNo"),
              pw.Text(
                  "Return Date: ${DateFormat('dd-MMM-yyyy').format(selectedDate)}"),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(30),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(1),
              3: const pw.FlexColumnWidth(1),
              4: const pw.FlexColumnWidth(1),
              5: const pw.FlexColumnWidth(1),
              6: const pw.FlexColumnWidth(1),
              7: const pw.FlexColumnWidth(1.2),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _cell("S.No", bold: true),
                  _cell("Item"),
                  _cell("Brand"),
                  _cell("Unit"),
                  _cell("Qty"),
                  _cell("Rate"),
                  _cell("Tax %"),
                  _cell("Amount (Incl. Tax)"),
                ],
              ),
              ...List.generate(returnItems.length, (i) {
                final r = returnItems[i];
                return pw.TableRow(
                  children: [
                    _cell("${i + 1}"),
                    _cell(r.item.itemName),
                    _cell(r.item.brand),
                    _cell(r.item.unit),
                    _cell(r.qty.toString()),
                    _cell(r.item.rate.toStringAsFixed(2)),
                    _cell(r.item.tax.toStringAsFixed(2)),
                    _cell((r.qty * r.item.rate * (1 + r.item.tax / 100)).toStringAsFixed(2)),
                  ],
                );
              })
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 220,
              child: pw.Column(
                children: [
                  _total('Subtotal', returnTotal),
                  _total('Tax', returnTax),
                  pw.Divider(),
                  _total('Returned Total', returnNetTotal, bold: true),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(5),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  pw.Widget _total(String label, double value, {bool bold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
        pw.Text(
          value.toStringAsFixed(2),
          style: pw.TextStyle(
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _card({String? title, required Widget child}) => Material(
        color: Colors.white,
        elevation: 1,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) ...[
                Text(title,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const Divider(),
              ],
              child,
            ],
          ),
        ),
      );

  Widget _dateField() => SizedBox(
        width: 180,
        child: TextField(
          controller: dateCtrl,
          readOnly: true,
          decoration: const InputDecoration(labelText: 'Date'),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
            );
            if (d != null) {
              setState(() {
                selectedDate = d;
                dateCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
              });
            }
          },
        ),
      );

  Widget _roField(String l, String? v) => SizedBox(
        width: 220,
        child: TextField(
          controller: TextEditingController(text: v ?? ''),
          readOnly: true,
          decoration: InputDecoration(labelText: l),
        ),
      );

  Widget _editField(TextEditingController c, String l, VoidCallback f) =>
      SizedBox(
        width: 140,
        child: TextField(
          controller: c,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
          ],
          decoration: InputDecoration(labelText: l),
          onChanged: (val) {
            final entered = double.tryParse(val) ?? 0;

            if (entered > remainingQty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Max return allowed: $remainingQty"),
                ),
              );

              c.text = remainingQty.toString();
              c.selection = TextSelection.fromPosition(
                TextPosition(offset: c.text.length),
              );
            }

            f();
          },
        ),
      );

  Widget _editFieldText(TextEditingController c, String l) => SizedBox(
        width: 220,
        child: TextField(
          controller: c,
          decoration: InputDecoration(labelText: l),
        ),
      );

  Widget _amountChip(String label, double value) => Chip(
        label: Text(
          '$label : ${value.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      );
}

class SupplierReturnLine {
  final GrnItem item;
  final double qty;
  final String? remarks;

  SupplierReturnLine({
    required this.item,
    required this.qty,
    this.remarks,
  });
}
