import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/supplier_controller.dart';
import '../../core/auth/token_storage.dart';
import '../../controllers/modify/receiving_modify_controller.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../models/common/property_info_model.dart';
import '../../models/inventory/supplier_model.dart';

class ModifyReceivingScreen extends StatefulWidget {
  const ModifyReceivingScreen({super.key});

  @override
  State<ModifyReceivingScreen> createState() => _ModifyReceivingScreenState();
}

class _ModifyReceivingScreenState extends State<ModifyReceivingScreen> {
  final ctrl = ReceivingModifyController();
  final supplierCtrl = SupplierController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';

  PropertyInfo? propertyInfo;
  DateTime selectedDate = DateTime.now();
  final dateCtrl = TextEditingController();

  int? grnId;
  String? selectedGrnNo;
  int? supplierId;

  bool get _isCancelled =>
      (ctrl.grnDetails['status'] ?? '').toString().toUpperCase() == 'CANCELLED';

  List items = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    dateCtrl.text = DateFormat('dd-MMM-yyyy').format(selectedDate);
    _init();
  }

  Future<void> _init() async {
    setState(() => isLoading = true);
    await supplierCtrl.load();
    await propertyCtrl.load();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });
    propertyInfo = propertyCtrl.data;
    await _loadGRN();
    setState(() => isLoading = false);
  }

  Future<void> _loadGRN() async {
    final date = DateFormat('yyyy-MM-dd').format(selectedDate);
    setState(() => isLoading = true);
    await ctrl.loadGRNByDate(date);
    setState(() {
      isLoading = false;
      if (grnId != null && !ctrl.grns.any((e) => e['id'] == grnId)) {
        grnId = null;
        selectedGrnNo = null;
        items = [];
        supplierId = null;
      }
    });
  }

  Future<void> _loadDetails(int id, String grnNo) async {
    setState(() {
      grnId = id;
      selectedGrnNo = grnNo;
      isLoading = true;
    });

    await ctrl.loadGRNDetails(id);

    supplierId = ctrl.grnDetails['supplier_id'];
    items = List.from(ctrl.items);

    setState(() => isLoading = false);
  }

  double get total {
    double t = 0;
    for (var i in items) {
      t += (double.tryParse(i['qty'].toString()) ?? 0) *
          (double.tryParse(i['rate'].toString()) ?? 0);
    }
    return t;
  }
  double get gstTotal => items.fold<double>(0, (sum, item) {
        final amount = (double.tryParse(item['qty'].toString()) ?? 0) *
            (double.tryParse(item['rate'].toString()) ?? 0);
        final tax = double.tryParse(item['tax']?.toString() ?? '') ?? 0;
        return sum + amount * tax / 100;
      });
  double get netTotal => total + gstTotal;

  Future<void> _save() async {
    if (grnId == null) {
      _msg("Please select a GRN first");
      return;
    }

    if (items.isEmpty) {
      _msg("At least one item is required");
      return;
    }

    try {
      await ctrl.modifyGRN(
        id: grnId!,
        supplierId: supplierId ?? 0,
        items: items,
      );

      _msg("Receiving (GRN) Updated Successfully");
      await _loadGRN();
      if (grnId != null) {
        await _loadDetails(grnId!, selectedGrnNo ?? '');
      }
    } catch (e) {
      _msg("Update failed: ${e.toString()}");
    }
  }

  void _msg(String m) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));
  }

  void _print() {
    if (grnId == null) {
      _msg("Select GRN first");
      return;
    }
    _printReceiving();
  }

  Future<void> _printReceiving() async {
    final pdf = pw.Document();

    final supplier = supplierCtrl.list.cast<Supplier?>().firstWhere(
          (e) => e?.id == supplierId,
          orElse: () => null,
        );

    final property = propertyCtrl.data;
    final grn = ctrl.grnDetails;
    final poNumber = grn['po_no'] ?? '';
    final receiptDate = DateTime.tryParse(grn['receipt_date'] ?? '') ?? DateTime.now();

    double subTotal = 0;
    double gstTotal = 0;

    for (var i in items) {
      final qty = double.tryParse(i['qty'].toString()) ?? 0;
      final rate = double.tryParse(i['rate'].toString()) ?? 0;
      final tax = double.tryParse((i['tax'] ?? 0).toString()) ?? 0;

      subTotal += qty * rate;
      gstTotal += (qty * rate) * tax / 100;
    }

    final netAmount = subTotal + gstTotal;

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
                    pw.Text("Mobile: ${property?.mobile ?? ''}"),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                ),
                child: pw.Text(
                  "GOODS RECEIPT NOTE",
                  style: pw.TextStyle(
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("GRN No: ${grn['grn_no']}"),
                  pw.Text(
                    "Date: ${DateFormat('dd-MMM-yyyy').format(receiptDate)}",
                  ),
                  pw.Text("PO No: $poNumber"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Supplier: ${supplier?.supplierName ?? (grn['supplier_name'] ?? 'N/A')}"),
                  pw.Text(
                    "Bill No: ${grn['supplier_bill_no'] ?? ''}",
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(width: 0.5),
            columnWidths: {
              0: const pw.FixedColumnWidth(25),
              1: const pw.FlexColumnWidth(2),
              2: const pw.FlexColumnWidth(1),
              3: const pw.FlexColumnWidth(1),
              4: const pw.FlexColumnWidth(1),
              5: const pw.FlexColumnWidth(1),
              6: const pw.FlexColumnWidth(1),
              7: const pw.FlexColumnWidth(1),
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
                  _cell("GST"),
                  _cell("Amount (Incl. GST)"),
                ],
              ),
              ...List.generate(items.length, (i) {
                final r = items[i];
                final qty = double.tryParse(r['qty'].toString()) ?? 0;
                final rate = double.tryParse(r['rate'].toString()) ?? 0;
                final tax = double.tryParse((r['tax'] ?? 0).toString()) ?? 0;
                final storedBrand = r['brand']?.toString().trim() ?? '';
                final brand = storedBrand.isNotEmpty
                    ? storedBrand
                    : (r['item_master']?['brand'] ?? '').toString();
                final amount = qty * rate;
                final taxAmount = amount * tax / 100;

                return pw.TableRow(
                  children: [
                    _cell("${i + 1}"),
                    _cell(r['item_name'] ?? r['item_master']?['item_name'] ?? ''),
                    _cell(brand),
                    _cell(r['unit'] ?? r['item_master']?['unit'] ?? ""),
                    _cell(qty.toString()),
                    _cell(rate.toStringAsFixed(2)),
                    _cell(tax.toStringAsFixed(2)),
                    _cell((amount + taxAmount).toStringAsFixed(2)),
                  ],
                );
              })
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 250,
              child: pw.Column(
                children: [
                  _total("Sub Total", subTotal),
                  _total("GST", gstTotal),
                  pw.Divider(),
                  _total("Net Amount", netAmount, bold: true),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 30),
          pw.Text("Goods received in good condition."),
          pw.SizedBox(height: 40),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(children: [
                pw.Text("Store Incharge"),
                pw.SizedBox(height: 30),
              ]),
              pw.Column(children: [
                pw.Text("Authorized Signatory"),
                pw.SizedBox(height: 30),
              ]),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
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

  // ================= UI BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Modify Receiving (GRN)"),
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
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  /// 1 SIDE: DOCUMENTS LIST
                  Expanded(
                    flex: 2,
                    child: _documentsCard(),
                  ),
                  const SizedBox(width: 12),

                  /// 2ND SIDE: ITEMS ON CHECK WITH EDITABLE QTY, RATE, EXPIRY DATE
                  Expanded(
                    flex: 4,
                    child: _itemsTableCard(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _footer(),
          ],
        ),
      ),
    );
  }

  // ================= HEADER CARD =================
  Widget _headerCard() {
    return _card(
      title: 'Search Receiving (GRN)',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _dateField(),
          FilledButton.icon(
            icon: const Icon(Icons.search),
            onPressed: _loadGRN,
            label: const Text('Search'),
          ),
          if (supplierCtrl.list.isNotEmpty)
            SizedBox(
              width: 240,
              child: DropdownButtonFormField<int>(
                initialValue: supplierId,
                decoration: const InputDecoration(
                  labelText: "Supplier",
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: supplierCtrl.list
                    .map((Supplier s) => DropdownMenuItem(
                          value: s.id,
                          child: Text(s.supplierName, overflow: TextOverflow.ellipsis),
                        ))
                    .toList(),
                onChanged: (v) {
                  setState(() {
                    supplierId = v;
                  });
                },
              ),
            ),
          _amountChip('GRNs Found', ctrl.grns.length.toDouble()),
          if (grnId != null) ...[
            _amountChip('Subtotal', total),
            _amountChip('GST', gstTotal),
            _amountChip('Net Total', netTotal),
          ],
        ],
      ),
    );
  }

  // ================= DOCUMENTS CARD (LEFT) =================
  Widget _documentsCard() {
    return _card(
      title: 'Documents (${ctrl.grns.length})',
      isExpanded: true,
      child: ctrl.grns.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No GRNs found for this date',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          : ListView.separated(
              itemCount: ctrl.grns.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final grn = ctrl.grns[index];
                final id = int.tryParse(grn['id'].toString()) ?? 0;
                final isSelected = grnId == id;
                final supId = grn['supplier_id'];
                final sup = supplierCtrl.list.cast<Supplier?>().firstWhere(
                      (s) => s?.id == supId,
                      orElse: () => null,
                    );

                return InkWell(
                  onTap: () => _loadDetails(id, grn['grn_no'] ?? ''),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFFE8F0FE) : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade200,
                        width: isSelected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isSelected ? Icons.check_circle : Icons.inventory_2_outlined,
                          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade600,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                grn['grn_no'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Supplier: ${sup?.supplierName ?? (grn['supplier_name'] ?? 'N/A')}",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  // ================= ITEMS TABLE CARD (RIGHT) =================
  Widget _itemsTableCard() {
    return _card(
      title: grnId != null
          ? 'Items for $selectedGrnNo (${items.length})'
          : 'Document Items',
      isExpanded: true,
      child: grnId == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app_outlined, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    "Select a GRN from the left list to view and edit items",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          : items.isEmpty
              ? const Center(
                  child: Text("No items in this GRN", style: TextStyle(color: Colors.grey)),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                      columnSpacing: 20,
                      columns: const [
                        DataColumn(label: Text("S.No")),
                        DataColumn(label: Text("Item")),
                        DataColumn(label: Text("Brand")),
                        DataColumn(label: Text("Unit")),
                        DataColumn(label: Text("Qty")),
                        DataColumn(label: Text("Rate")),
                        DataColumn(label: Text("GST %")),
                        DataColumn(label: Text("Expiry Date")),
                        DataColumn(label: Text("Amount (Incl. GST)")),
                        DataColumn(label: Text("Action")),
                      ],
                      rows: List.generate(items.length, (i) {
                        final item = items[i];
                        final itemName = item['item_name'] ?? (item['item_master'] != null ? item['item_master']['item_name'] : '');
                        final brand = item['brand'] ?? (item['item_master'] != null ? item['item_master']['brand'] : '') ?? '';
                        final unit = item['unit'] ?? (item['item_master'] != null ? item['item_master']['unit'] : '');
                        final qty = double.tryParse(item['qty'].toString()) ?? 0;
                        final rate = double.tryParse(item['rate'].toString()) ?? 0;
                        final tax = double.tryParse(item['tax']?.toString() ?? '') ?? 0;
                        final amount = qty * rate;
                        final netAmount = amount * (1 + tax / 100);
                        final expiryStr = item['expiry_date'] != null && item['expiry_date'].toString().isNotEmpty
                            ? DateFormat('dd-MMM-yyyy').format(DateTime.tryParse(item['expiry_date'].toString()) ?? DateTime.now())
                            : 'Set Date';

                        return DataRow(
                          color: WidgetStateProperty.resolveWith(
                            (states) => i.isEven ? const Color(0xFFFAFAFA) : Colors.white,
                          ),
                          cells: [
                            DataCell(Text("${i + 1}")),
                            DataCell(Text(itemName.toString(), style: const TextStyle(fontWeight: FontWeight.w500))),
                            DataCell(Text(brand.toString())),
                            DataCell(Text(unit.toString())),
                            DataCell(
                              SizedBox(
                                width: 85,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: TextFormField(
                                    initialValue: item['qty'].toString(),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                    onChanged: (v) {
                                      item['qty'] = double.tryParse(v) ?? 0;
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              SizedBox(
                                width: 95,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.grey.shade300),
                                  ),
                                  child: TextFormField(
                                    initialValue: item['rate'].toString(),
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(
                                      border: InputBorder.none,
                                      isDense: true,
                                    ),
                                    onChanged: (v) {
                                      item['rate'] = double.tryParse(v) ?? 0;
                                      setState(() {});
                                    },
                                  ),
                                ),
                              ),
                            ),
                            DataCell(Text(tax.toStringAsFixed(2))),
                            /// EXPIRY DATE CELL
                            DataCell(
                              InkWell(
                                onTap: () async {
                                  final initialDate = item['expiry_date'] != null
                                      ? (DateTime.tryParse(item['expiry_date'].toString()) ?? DateTime.now().add(const Duration(days: 180)))
                                      : DateTime.now().add(const Duration(days: 180));
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: initialDate,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime(2050),
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      item['expiry_date'] = DateFormat('yyyy-MM-dd').format(picked);
                                    });
                                  }
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Colors.blue.shade200),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.calendar_month_outlined, size: 16, color: Colors.blue.shade700),
                                      const SizedBox(width: 6),
                                      Text(
                                        expiryStr,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.blue.shade900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            DataCell(
                              Text(
                                netAmount.toStringAsFixed(2),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                tooltip: "Remove Item",
                                onPressed: () {
                                  if (items.length == 1) {
                                    _msg("At least 1 item is required");
                                    return;
                                  }
                                  setState(() {
                                    items.removeAt(i);
                                  });
                                },
                              ),
                            ),
                          ],
                        );
                      }),
                    ),
                  ),
                ),
    );
  }

  // ================= FOOTER =================
  Widget _footer() {
    return Row(
      children: [
        const Spacer(),
        if (grnId != null) ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text('Reprint GRN'),
            onPressed: _print,
          ),
          const SizedBox(width: 12),
        ],
        FilledButton.icon(
          icon: const Icon(Icons.save),
          label: const Text('Save Changes'),
          onPressed: grnId == null || _isCancelled ? null : _save,
        ),
        const SizedBox(width: 12),
        OutlinedButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
      ],
    );
  }

  // ================= HELPERS =================
  Widget _card({String? title, required Widget child, bool isExpanded = false}) => Material(
        color: Colors.white,
        elevation: 1,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: isExpanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (title != null) ...[
                Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Divider(),
              ],
              isExpanded ? Expanded(child: child) : child,
            ],
          ),
        ),
      );

  Widget _dateField() => SizedBox(
        width: 170,
        child: TextField(
          controller: dateCtrl,
          readOnly: true,
          decoration: const InputDecoration(
            labelText: 'Date',
            border: OutlineInputBorder(),
            isDense: true,
            suffixIcon: Icon(Icons.calendar_today, size: 18),
          ),
          onTap: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: selectedDate,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (d != null) {
              setState(() {
                selectedDate = d;
                dateCtrl.text = DateFormat('dd-MMM-yyyy').format(d);
              });
              await _loadGRN();
            }
          },
        ),
      );

  Widget _amountChip(String label, double value) => Chip(
        backgroundColor: Colors.blue.shade50,
        side: BorderSide(color: Colors.blue.shade200),
        label: Text(
          '$label: ${value.toStringAsFixed(2)}',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue.shade800),
        ),
      );
}
