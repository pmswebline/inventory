import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/supplier_controller.dart';
import '../../controllers/purchase/purchase_order_modify_controller.dart';
import '../../controllers/settings/property_info_controller.dart'
    show PropertyInfoController;
import '../../core/api/api_client.dart';
import '../../core/auth/token_storage.dart';
import '../../core/api/endpoints.dart';
import '../../models/common/property_info_model.dart';
import '../../models/inventory/purchase_order_model.dart';
import '../../models/inventory/supplier_model.dart';

class PurchaseOrderModifyScreen extends StatefulWidget {
  const PurchaseOrderModifyScreen({super.key});

  @override
  State<PurchaseOrderModifyScreen> createState() =>
      _PurchaseOrderModifyScreenState();
}

class _PurchaseOrderModifyScreenState extends State<PurchaseOrderModifyScreen> {
  final ctrl = PurchaseOrderModifyController();
  final supplierCtrl = SupplierController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';
  PropertyInfo? propertyInfo;
  DateTime selectedDate = DateTime.now();
  final dateCtrl = TextEditingController();

  int? selectedPoId;
  String? selectedPoNo;
  int? supplierId;

  List items = [];
  bool isLoading = false;

  bool get _isClosed => (ctrl.poDetails['status'] ?? '').toString().toUpperCase() == 'CLOSED';

  @override
  void initState() {
    super.initState();
    dateCtrl.text = DateFormat('dd-MMM-yyyy').format(selectedDate);
    _loadPOs();
    _loadPropertyInfo();
    supplierCtrl.load();
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });
    setState(() {
      propertyInfo = propertyCtrl.data;
    });
  }

  Future<void> _loadPOs() async {
    final date = DateFormat('yyyy-MM-dd').format(selectedDate);
    setState(() => isLoading = true);
    await ctrl.loadPOByDate(date);
    setState(() {
      isLoading = false;
      if (selectedPoId != null &&
          !ctrl.purchaseOrders.any((e) => e['id'] == selectedPoId)) {
        selectedPoId = null;
        selectedPoNo = null;
        items = [];
        supplierId = null;
      }
    });
  }

  Future<void> _loadDetails(int id, String poNo) async {
    setState(() {
      selectedPoId = id;
      selectedPoNo = poNo;
      isLoading = true;
    });

    await ctrl.loadPODetails(id);

    supplierId = ctrl.poDetails['supplier_id'];
    items = List.from(ctrl.items);

    setState(() => isLoading = false);
  }

  double get total {
    double t = 0;
    for (var i in items) {
      t += (double.parse(i['qty'].toString()) *
          double.parse(i['rate'].toString()));
    }
    return t;
  }

  double get totalGst => items.fold<double>(0, (sum, item) {
        final amount = (double.tryParse(item['qty'].toString()) ?? 0) *
            (double.tryParse(item['rate'].toString()) ?? 0);
        final tax = double.tryParse(item['tax']?.toString() ?? '') ?? 0;
        return sum + amount * tax / 100;
      });
  double get grandTotal => total + totalGst;

  Future<void> _save() async {
    if (selectedPoId == null) {
      _msg("Please select a Purchase Order first");
      return;
    }

    if (items.isEmpty) {
      _msg("At least 1 item is required");
      return;
    }

    await ctrl.modifyPO(
      poId: selectedPoId!,
      supplierId: supplierId ?? 0,
      items: items,
    );

    _msg("Purchase Order Updated Successfully");
    await _loadPOs();
    if (selectedPoId != null) {
      await _loadDetails(selectedPoId!, selectedPoNo ?? '');
    }
  }

  void _msg(String m) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(m)),
    );
  }

  void _reprint() {
    if (selectedPoId == null) {
      _msg("Select Purchase Order");
      return;
    }
    reprintPO(selectedPoId!);
  }

  Future<void> _cancelPO() async {
    if (selectedPoId == null) {
      _msg("Select Purchase Order");
      return;
    }

    final ok = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cancel PO'),
            content: const Text(
              'Cancel this Purchase Order? It is allowed only if no receiving is done.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('No'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Yes, Cancel'),
              ),
            ],
          ),
        ) ??
        false;

    if (!ok) return;

    await ApiClient.put('${ApiEndpoints.purchaseOrders}/$selectedPoId/cancel', {});
    _msg("PO Cancelled");
    await _loadPOs();
    setState(() {
      selectedPoId = null;
      selectedPoNo = null;
      items = [];
      supplierId = null;
    });
  }

  Future<void> reprintPO(int id) async {
    await supplierCtrl.load();
    final res = await ApiClient.get('${ApiEndpoints.purchaseOrders}/$id/print');
    final po = PurchaseOrder.fromJson(res['data']);
    await _printPO(po);
  }

  Future<void> _printPO(PurchaseOrder po) async {
    final pdf = pw.Document();
    final property = propertyCtrl.data;
    final supplier = supplierCtrl.list.firstWhere(
      (s) => s.id == po.supplierId,
      orElse: () => Supplier(
        id: 0,
        supplierCode: '',
        supplierName: 'Unknown',
        address: '',
        phone: '',
      ),
    );

    final subTotal = po.items.fold<double>(
      0,
      (sum, i) => sum + (i.qty * i.rate),
    );

    final totalGst = po.items.fold<double>(
      0,
      (sum, i) => sum + ((i.qty * i.rate) * i.tax / 100),
    );

    final netAmount = subTotal + totalGst;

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
                    pw.Text("Email: ${property?.email ?? ''}"),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(),
                ),
                child: pw.Text(
                  "PURCHASE ORDER",
                  style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              )
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    "Supplier: ${supplier.supplierName}",
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text("GSTIN: ${supplier.taxIdNumber ?? ''}"),
                  pw.Text("Phone: ${supplier.phone}"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text("PO No: ${po.poNo}"),
                  pw.Text("Created By: ${po.createdBy}"),
                  pw.Text(
                    "Date: ${DateFormat('dd-MM-yyyy').format(po.poDate)}",
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(),
            columnWidths: const {
              0: pw.FixedColumnWidth(30),
              1: pw.FlexColumnWidth(3),
              2: pw.FixedColumnWidth(40),
              3: pw.FixedColumnWidth(50),
              4: pw.FixedColumnWidth(60),
              5: pw.FixedColumnWidth(40),
              6: pw.FixedColumnWidth(55),
              7: pw.FixedColumnWidth(70),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _tableCell("S.No", bold: true),
                  _tableCell("Item Description", bold: true),
                  _tableCell("Brand", bold: true),
                  _tableCell("Unit", bold: true),
                  _tableCell("Qty", bold: true),
                  _tableCell("Rate", bold: true),
                  _tableCell("GST %", bold: true),
                  _tableCell("Amount (Incl. GST)", bold: true),
                ],
              ),
              ...List.generate(po.items.length, (i) {
                final item = po.items[i];
                final itemTotal = item.qty * item.rate;

                return pw.TableRow(
                  children: [
                    _tableCell("${i + 1}"),
                    _tableCell(item.itemName),
                    _tableCell(item.brand),
                    _tableCell(item.unit),
                    _tableCell(item.qty.toStringAsFixed(2)),
                    _tableCell(item.rate.toStringAsFixed(2)),
                    _tableCell("${item.tax}%"),
                    _tableCell((itemTotal + itemTotal * item.tax / 100).toStringAsFixed(2)),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 15),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.end,
            children: [
              pw.SizedBox(
                width: 200,
                child: pw.Column(
                  children: [
                    _totalRow("Sub Total", subTotal),
                    _totalRow("GST Total", totalGst),
                    pw.Divider(),
                    _totalRow("Net Amount", netAmount, bold: true),
                  ],
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 40),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                children: [
                  pw.Text("Authorized Signature"),
                  pw.SizedBox(height: 30),
                  pw.Text(property?.legalName ?? '',
                      style: const pw.TextStyle(fontSize: 7)),
                ],
              ),
              pw.Column(
                children: [
                  pw.Text("Supplier Signature"),
                  pw.SizedBox(height: 30),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  pw.Widget _tableCell(String text, {bool bold = false}) {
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

  pw.Widget _totalRow(String label, double value, {bool bold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label,
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text(value.toStringAsFixed(2),
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }

  // ================= UI BUILD =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text("Modify Purchase Order"),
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

                  /// 2ND SIDE: ITEMS ON CHECK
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
      title: 'Search Purchase Orders',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _dateField(),
          FilledButton.icon(
            icon: const Icon(Icons.search),
            onPressed: _loadPOs,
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
                onChanged: _isClosed ? null : (v) {
                  setState(() {
                    supplierId = v;
                  });
                },
              ),
            ),
          _amountChip('POs Found', ctrl.purchaseOrders.length.toDouble()),
          if (selectedPoId != null) _amountChip('PO Total', total),
        ],
      ),
    );
  }

  // ================= DOCUMENTS CARD (LEFT) =================
  Widget _documentsCard() {
    return _card(
      title: 'Documents (${ctrl.purchaseOrders.length})',
      isExpanded: true,
      child: ctrl.purchaseOrders.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'No POs found for this date',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          : ListView.separated(
              itemCount: ctrl.purchaseOrders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final po = ctrl.purchaseOrders[index];
                final id = int.tryParse(po['id'].toString()) ?? 0;
                final isSelected = selectedPoId == id;
                final supId = po['supplier_id'];
                final sup = supplierCtrl.list.cast<Supplier?>().firstWhere(
                      (s) => s?.id == supId,
                      orElse: () => null,
                    );
                final supplierName = po['supplier']?['supplier_name'] ??
                    sup?.supplierName ?? po['supplier_name'] ?? 'N/A';
                final creator = po['creator']?['full_name'] ??
                    po['creator']?['username'] ?? 'Unknown';

                return InkWell(
                  onTap: () => _loadDetails(id, po['po_no'] ?? ''),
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
                          isSelected ? Icons.check_circle : Icons.shopping_bag_outlined,
                          color: isSelected ? Theme.of(context).primaryColor : Colors.grey.shade600,
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                po['po_no'] ?? '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isSelected ? Theme.of(context).primaryColor : Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "Supplier: $supplierName",
                                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                "Created by: $creator",
                                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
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
      title: selectedPoId != null
          ? 'Items for $selectedPoNo (${items.length})'
          : 'Document Items',
      isExpanded: true,
      child: selectedPoId == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app_outlined, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    "Select a Purchase Order from the left list to view and edit items",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            )
          : items.isEmpty
              ? const Center(
                  child: Text("No items in this PO", style: TextStyle(color: Colors.grey)),
                )
              : SingleChildScrollView(
                  scrollDirection: Axis.vertical,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(Colors.grey.shade100),
                      columnSpacing: 24,
                      columns: const [
                        DataColumn(label: Text("S.No")),
                        DataColumn(label: Text("Item")),
                        DataColumn(label: Text("Brand")),
                        DataColumn(label: Text("Qty")),
                        DataColumn(label: Text("Rate")),
                        DataColumn(label: Text("Tax %")),
                        DataColumn(label: Text("Amount (Incl. GST)")),
                        DataColumn(label: Text("Action")),
                      ],
                      rows: List.generate(items.length, (i) {
                        final item = items[i];
                        final itemName = item['item_name'] ?? (item['item_master'] != null ? item['item_master']['item_name'] : '');
                        final brand = item['brand'] ?? (item['item_master'] != null ? item['item_master']['brand'] : '') ?? '';
                        final qty = double.tryParse(item['qty'].toString()) ?? 0;
                        final rate = double.tryParse(item['rate'].toString()) ?? 0;
                        final tax = double.tryParse(item['tax']?.toString() ?? '') ?? 0;
                        final amount = qty * rate;
                        final netAmount = amount * (1 + tax / 100);

                        return DataRow(
                          color: WidgetStateProperty.resolveWith(
                            (states) => i.isEven ? const Color(0xFFFAFAFA) : Colors.white,
                          ),
                          cells: [
                            DataCell(Text("${i + 1}")),
                            DataCell(Text(itemName.toString(), style: const TextStyle(fontWeight: FontWeight.w500))),
                            DataCell(Text(brand.toString())),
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
                                    enabled: !_isClosed,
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
                                    enabled: !_isClosed,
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
                            DataCell(
                              Text(tax.toStringAsFixed(2)),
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
                                onPressed: _isClosed ? null : () {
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
        if (selectedPoId != null) ...[
          _amountChip('Subtotal', total),
          _amountChip('Tax', totalGst),
          _amountChip('Total', grandTotal),
        ],
        const Spacer(),
        if (selectedPoId != null) ...[
          OutlinedButton.icon(
            icon: const Icon(Icons.cancel_outlined, color: Colors.red),
            label: const Text('Cancel PO', style: TextStyle(color: Colors.red)),
            onPressed: _isClosed ? null : _cancelPO,
          ),
          const SizedBox(width: 12),
          OutlinedButton.icon(
            icon: const Icon(Icons.print),
            label: const Text('Reprint'),
            onPressed: _reprint,
          ),
        ],
        FilledButton.icon(
          icon: const Icon(Icons.save),
          label: const Text('Save Changes'),
          onPressed: selectedPoId == null || _isClosed ? null : _save,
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
              await _loadPOs();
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
