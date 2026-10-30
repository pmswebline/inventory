import '../../core/auth/token_storage.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/item_controller.dart';
import '../../controllers/inventory/request_controller.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../models/inventory/item_model.dart';
import '../../models/inventory/request_item_model.dart';
import '../../models/inventory/stock_location_model.dart';
import '../../utils/date_picker_helper.dart' show pickSingleDate;
import '../../widgets/scrollable_data_table.dart';

class RequestItemScreen extends StatefulWidget {
  const RequestItemScreen({super.key});

  @override
  State<RequestItemScreen> createState() => _RequestItemScreenState();
}

class _RequestItemScreenState extends State<RequestItemScreen> {
  // ================= HEADER =================
  final _requestNo = TextEditingController(text: '4');
  final _openRequestNo = TextEditingController();
  DateTime _date = DateTime.now();
  String _status = 'OPEN';
  final ctrl = RequestController();
  Item? _selectedItem;
  double _availableStock = 0;
  double _remainingStock = 0;
  String? _selectedItemName;
  int? _selectedBrandItemId;
  List<Item> _filteredBrands = [];
  final itemCtrl = ItemController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';

  // NEW: State variable to prevent double-submits
  bool _isSaving = false;

  // ================= ITEM ENTRY =================
  final _unit = TextEditingController(text: 'PCS');
  final _qty = TextEditingController();
  final _rate = TextEditingController();
  final _code = TextEditingController(text: 'ITM-001');
  final _tax = TextEditingController();

  int? _editIndex;
  final List<RequestItem> _items = [];

  StockLocationdata? _selectedDepartment;

  // ================= FOCUS NODES =================
  final FocusNode _deptFocus = FocusNode();
  final FocusNode _dateFocus = FocusNode();
  final FocusNode _itemCodeFocus = FocusNode();
  final FocusNode _itemNameFocus = FocusNode();
  final FocusNode _brandFocus = FocusNode();
  final FocusNode _qtyFocus = FocusNode();
  final FocusNode _rateFocus = FocusNode();
  final FocusNode _taxFocus = FocusNode();
  final FocusNode _addBtnFocus = FocusNode();
  final FocusNode _saveBtnFocus = FocusNode();

  final GlobalKey<DropdownSearchState<String>> _itemSearchKey =
      GlobalKey<DropdownSearchState<String>>();

  // ================= TOTAL =================
  double get totalAmount => _items.fold(0, (s, e) => s + e.amount);
  double get totalTax => _items.fold(0, (s, e) => s + e.taxAmount);
  double get grandTotal => totalAmount + totalTax;

  @override
  void initState() {
    super.initState();
    _loadInit();
    itemCtrl.load();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _deptFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _deptFocus.dispose();
    _dateFocus.dispose();
    _itemCodeFocus.dispose();
    _itemNameFocus.dispose();
    _brandFocus.dispose();
    _qtyFocus.dispose();
    _rateFocus.dispose();
    _taxFocus.dispose();
    _addBtnFocus.dispose();
    _saveBtnFocus.dispose();
    super.dispose();
  }

  Future<void> _loadInit() async {
    await ctrl.loadInitialData();
    _loadPropertyInfo();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });
    final nextNo = await ctrl.getNextRequestNo();
    _requestNo.text = nextNo;
    setState(() {});
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
  }

  // ================= ACTIONS =================
  Future<void> _saveItem() async {
    if (_selectedItem == null || _qty.text.isEmpty) return;

    final qty = double.parse(_qty.text);
    final rate = double.parse(_rate.text);

    if (qty == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid quantity')),
      );
      return;
    }

    if (_items
        .any((e) => e.code == _selectedItem!.itemCode && _editIndex == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Item already added')),
      );
      return;
    }

    if (qty > _availableStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Qty exceeds available stock')),
      );
      return;
    }

    final r = RequestItem(
        code: _selectedItem!.itemCode,
        name: _selectedItem!.itemName,
        brand: _selectedItem!.brand,
        unit: _selectedItem!.unit,
        qty: qty,
        rate: rate,
        type: 'REQ',
        itemid: _selectedItem!.id,
        tax: int.parse(_tax.text.isEmpty ? '0' : _tax.text));

    setState(() {
      if (_editIndex == null) {
        _items.add(r);
        _remainingStock -= qty;
      } else {
        _items[_editIndex!] = r;
        _editIndex = null;
      }
    });

    final addMore = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        title: const Text("Item Added"),
        content: const Text("Do you want to add more items?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("No"),
          ),
          FilledButton(
            autofocus: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, Add More"),
          ),
        ],
      ),
    );

    if (addMore == true) {
      await _clearItem();
      _itemCodeFocus.requestFocus();
    } else {
      await _clearItem();
      _saveBtnFocus.requestFocus();
    }
  }

  Future<void> _editItem(int i) async {
    final r = _items[i];

    _editIndex = i;
    final stock = await ctrl.getAvailableStock(r.code);
    setState(() {
      _selectedItem = ctrl.items.firstWhere(
        (e) => e.itemCode == r.code,
      );

      _filteredBrands =
          itemCtrl.list.where((e) => e.itemName == r.name).toList();
      _selectedBrandItemId = r.itemid;
      _selectedItemName = r.name;
      _code.text = r.code;
      _unit.text = r.unit;
      _tax.text = r.tax.toString();
      _qty.text = r.qty.toString();
      _rate.text = r.rate.toString();
      _remainingStock = stock - r.qty;
      _availableStock = stock;
    });
  }

  Future<void> _saveRequest() async {
    // NEW: 1. Extra safety check. If already saving, do absolutely nothing!
    if (_isSaving) return;

    if (_selectedDepartment == null || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Department and items required')),
      );
      return;
    }

    // NEW: 2. INSTANTLY move focus away from Save to Item Name so Enter does nothing harmful!
    _itemNameFocus.requestFocus();

    // NEW: 3. Turn on the loading state
    setState(() {
      _isSaving = true;
    });

    try {
      final payload = {
        "department": _selectedDepartment!.locationName,
        "request_date": _date.toIso8601String(),
        "open_request_no": _requestNo.text,
        "status": _status,
        "items": _items
            .map((e) => {
                  "item_id":
                      ctrl.items.firstWhere((i) => i.itemCode == e.code).id,
                  "code": e.code,
                  "qty": e.qty,
                  "rate": e.rate,
                  "tax": e.tax
                })
            .toList()
      };

      await ctrl.createRequest(payload);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request Saved Successfully')),
      );

      final shouldPrint = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Print Request"),
          content: const Text("Do you want to print this Request?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("No"),
            ),
            FilledButton(
              autofocus: true,
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Yes"),
            ),
          ],
        ),
      );

      if (shouldPrint == true) {
        await _printRequest();
      }

      _finalclearItem();
      _itemCodeFocus
          .requestFocus(); // Focus back to item code for a brand new request
    } finally {
      // NEW: 4. Ensure we turn off the saving state even if there is an error
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _deleteItem(int i) {
    setState(() => _items.removeAt(i));
  }

  Future<void> _clearItem() async {
    setState(() {
      _selectedBrandItemId = null;
      _selectedItem = null;
      _selectedItemName = null;

      _code.clear();
      _qty.clear();
      _rate.clear();
      _tax.clear();
      _unit.clear();
      _editIndex = null;
    });
  }

  Future<void> _finalclearItem() async {
    final nextNo = await ctrl.getNextRequestNo();
    setState(() {
      _selectedBrandItemId = null;
      _selectedItem = null;
      _selectedItemName = null;

      _code.clear();
      _qty.clear();
      _rate.clear();
      _tax.clear();
      _unit.clear();
      _editIndex = null;
      _items.clear();

      _requestNo.text = nextNo;
    });
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA),
      appBar: AppBar(
        title: const Text('Request Item'),
        centerTitle: true,
      ),
      body: FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _headerCard(),
              const SizedBox(height: 12),
              _itemEntryCard(),
              const SizedBox(height: 12),
              Expanded(child: _tableCard()),
              const SizedBox(height: 12),
              _footerCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _headerCard() {
    return _card(
      title: 'Request Information',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          SizedBox(
            width: 200,
            child: DropdownButtonFormField<StockLocationdata>(
              focusNode: _deptFocus,
              initialValue: _selectedDepartment,
              decoration: const InputDecoration(labelText: 'Department'),
              items: ctrl.departments.map((d) {
                return DropdownMenuItem(
                  value: d,
                  child: Text(d.locationName),
                );
              }).toList(),
              onChanged: (val) {
                setState(() {
                  _selectedDepartment = val;
                });
                _dateFocus.requestFocus();
              },
            ),
          ),
          _field(_requestNo, 'Request No', readOnly: true),
          _dateField(),
        ],
      ),
    );
  }

  // ================= ITEM ENTRY =================
  Widget _itemEntryCard() {
    return _card(
      title: 'Item Entry',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          SizedBox(
            width: 200,
            child: Focus(
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent &&
                    (event.logicalKey == LogicalKeyboardKey.enter ||
                        event.logicalKey == LogicalKeyboardKey.numpadEnter)) {
                  _itemNameFocus.requestFocus();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: TextField(
                focusNode: _itemCodeFocus,
                controller: _code,
                readOnly: true,
                decoration: const InputDecoration(labelText: 'Item Code'),
              ),
            ),
          ),
          SizedBox(
            width: 260,
            child: Focus(
              focusNode: _itemNameFocus,
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent) {
                  if (event.logicalKey == LogicalKeyboardKey.arrowDown ||
                      event.logicalKey == LogicalKeyboardKey.arrowUp) {
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                    _itemCodeFocus.requestFocus();
                    return KeyEventResult.handled;
                  }
                  if (event.logicalKey == LogicalKeyboardKey.enter ||
                      event.logicalKey == LogicalKeyboardKey.numpadEnter) {
                    _itemSearchKey.currentState?.openDropDownSearch();
                    return KeyEventResult.handled;
                  }
                }
                return KeyEventResult.ignored;
              },
              child: DropdownSearch<String>(
                key: _itemSearchKey,
                selectedItem: _selectedItemName,
                items: (filter, infiniteScrollProps) =>
                    itemCtrl.list.map((e) => e.itemName).toSet().toList(),
                popupProps: const PopupProps.menu(
                  showSearchBox: true,
                  searchFieldProps: TextFieldProps(
                    decoration: InputDecoration(
                      hintText: "Search item...",
                    ),
                  ),
                ),
                decoratorProps: const DropDownDecoratorProps(
                  decoration: InputDecoration(
                    labelText: "Item Name",
                  ),
                ),
                onChanged: (value) {
                  setState(() {
                    _selectedItemName = value;
                    _filteredBrands = itemCtrl.list
                        .where((e) => e.itemName == value)
                        .toList();
                    _selectedBrandItemId = null;
                    _code.clear();
                    _rate.clear();
                    _qty.clear();
                  });
                  _brandFocus.requestFocus();
                },
              ),
            ),
          ),
          SizedBox(
            width: 220,
            child: Focus(
              onKeyEvent: (node, event) {
                if (event is KeyDownEvent &&
                    event.logicalKey == LogicalKeyboardKey.arrowLeft) {
                  _itemNameFocus.requestFocus();
                  return KeyEventResult.handled;
                }
                return KeyEventResult.ignored;
              },
              child: DropdownButtonFormField<int>(
                focusNode: _brandFocus,
                initialValue: _selectedBrandItemId,
                items: _filteredBrands
                    .map((e) => DropdownMenuItem(
                          value: e.id,
                          child: Text(e.brand),
                        ))
                    .toList(),
                onChanged: (v) async {
                  final selected = _filteredBrands.firstWhere((e) => e.id == v);

                  setState(() {
                    _selectedBrandItemId = v;
                    _code.text = selected.itemCode;
                    _unit.text = selected.unit;
                    _tax.text = selected.tax.toString();
                    _rate.text = selected.rate.toString();
                    _selectedItem = selected;
                  });
                  final stock = await ctrl.getAvailableStock(selected.itemCode);

                  setState(() {
                    _availableStock = stock;
                    _remainingStock = stock;
                  });
                  _qtyFocus.requestFocus();
                },
                decoration: const InputDecoration(labelText: 'Brand'),
              ),
            ),
          ),
          _field(_unit, 'Unit', readOnly: true, width: 100),
          _qtyField(),
          _number(_rate, 'Rate', _rateFocus, _taxFocus, _qtyFocus),
          _number(_tax, 'Tax %', _taxFocus, _addBtnFocus, _rateFocus),
          SizedBox(
            width: 260,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Available Stock : $_availableStock',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Remaining After Issue : $_remainingStock',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: _remainingStock <= 0 ? Colors.red : Colors.green,
                  ),
                ),
              ],
            ),
          ),
          FilledButton.icon(
            focusNode: _addBtnFocus,
            icon: const Icon(Icons.add),
            label: Text(_editIndex == null ? 'Add Item' : 'Update Item'),
            onPressed: _saveItem,
          ),
        ],
      ),
    );
  }

  Widget _qtyField() {
    return SizedBox(
      width: 140,
      child: Focus(
        onKeyEvent: (node, event) {
          if (event is KeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.arrowUp) {
            _brandFocus.requestFocus();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: TextField(
          focusNode: _qtyFocus,
          controller: _qty,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            _rateFocus.requestFocus();
          },
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'^\d*\.?\d{0,2}'),
            ),
          ],
          decoration: const InputDecoration(labelText: 'Qty Issued'),
          onChanged: (val) {
            if (val.isEmpty) {
              setState(() => _remainingStock = _availableStock);
              return;
            }

            final enteredQty = double.tryParse(val) ?? 0;

            if (enteredQty < 0) {
              _qty.clear();
              return;
            }

            if (enteredQty > _availableStock) {
              _qty.text = _availableStock.toString();
              _qty.selection = TextSelection.fromPosition(
                TextPosition(offset: _qty.text.length),
              );

              setState(() => _remainingStock = 0);
            } else {
              setState(() {
                _remainingStock = _availableStock - enteredQty;
              });
            }
          },
        ),
      ),
    );
  }

  // ================= TABLE =================
  Widget _tableCard() {
    return LayoutBuilder(builder: (context, constraints) {
      return SizedBox(
          height: constraints.maxHeight,
          child: ScrollableDataTable(child: DataTable(
                headingRowColor: WidgetStateProperty.all(
                  Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
                columns: const [
                  DataColumn(label: Text('S.No')),
                  DataColumn(label: Text('Item')),
                  DataColumn(label: Text('Brand')),
                  DataColumn(label: Text('Unit')),
                  DataColumn(label: Text('Qty')),
                  DataColumn(label: Text('Rate')),
                  DataColumn(label: Text('Tax %')),
                  DataColumn(label: Text('Amount (Incl. Tax)')),
                  DataColumn(label: Text('Code')),
                  DataColumn(label: Text('Action')),
                ],
                rows: List.generate(_items.length, (i) {
                  final r = _items[i];
                  return DataRow(
                    color: WidgetStateProperty.all(
                        i.isEven ? Colors.grey.shade50 : Colors.white),
                    cells: [
                      DataCell(Text('${i + 1}')),
                      DataCell(Text(r.name)),
                      DataCell(Text(r.brand)),
                      DataCell(Text(r.unit)),
                      DataCell(Text(r.qty.toString())),
                      DataCell(Text(r.rate.toStringAsFixed(2))),
                      DataCell(Text(r.tax.toStringAsFixed(2))),
                      DataCell(Text(r.netAmount.toStringAsFixed(2))),
                      DataCell(Text(r.code)),
                      DataCell(Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => _editItem(i),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteItem(i),
                          ),
                        ],
                      )),
                    ],
                  );
                }),
              )));
    });
  }

  // ================= FOOTER =================
  Widget _footerCard() {
    return _card(
      child: Row(
        children: [
          Chip(
            label: Text(
              'Subtotal: ${totalAmount.toStringAsFixed(2)}   '
              'Tax: ${totalTax.toStringAsFixed(2)}   '
              'Total: ${grandTotal.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const Spacer(),
          DropdownButton<String>(
            value: _status,
            items: ['OPEN', 'CLOSED']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => setState(() => _status = v!),
          ),
          const SizedBox(width: 12),

          // NEW: The Save button updates its UI if _isSaving is true, and is disabled during save
          FilledButton.icon(
            focusNode: _saveBtnFocus,
            icon: _isSaving
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.save),
            label: Text(_isSaving ? 'Saving...' : 'Save'),
            onPressed: _isSaving
                ? null
                : _saveRequest, // null disables the button completely
          ),

          const SizedBox(width: 8),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  // ================= COMMON =================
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

  Future<void> _printRequest() async {
    final pdf = pw.Document();
    final requestDate = _date;
    final subtotal = totalAmount;
    final taxTotal = totalTax;
    final total = grandTotal;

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
                      propertyCtrl.data?.propertyName ?? '',
                      style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(propertyCtrl.data?.address ?? ''),
                    pw.Text("GSTIN: ${propertyCtrl.data?.gstNo ?? ''}"),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.all(8),
                decoration: pw.BoxDecoration(border: pw.Border.all()),
                child: pw.Text(
                  "PURCHASE REQUISITION",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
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
                  pw.Text("Requisition No: ${_requestNo.text}"),
                  pw.Text("Department: ${_selectedDepartment?.locationName ?? ''}"),
                  pw.Text("Created By: $_currentUserName"),
                ],
              ),
              pw.Text("Date: ${DateFormat('dd-MM-yyyy').format(requestDate)}"),
            ],
          ),
          pw.SizedBox(height: 20),
          pw.Table(
            border: pw.TableBorder.all(),
            columnWidths: const {
              0: pw.FixedColumnWidth(30),
              1: pw.FixedColumnWidth(60),
              2: pw.FlexColumnWidth(3),
              3: pw.FixedColumnWidth(60),
              4: pw.FixedColumnWidth(50),
              5: pw.FixedColumnWidth(55),
              6: pw.FixedColumnWidth(60),
              7: pw.FixedColumnWidth(45),
              8: pw.FixedColumnWidth(75),
            },
            children: [
              pw.TableRow(
                decoration: const pw.BoxDecoration(color: PdfColors.grey300),
                children: [
                  _pdfCell("S.No", bold: true),
                  _pdfCell("Code", bold: true),
                  _pdfCell("Item Description", bold: true),
                  _pdfCell("Brand", bold: true),
                  _pdfCell("Unit", bold: true),
                  _pdfCell("Qty", bold: true),
                  _pdfCell("Rate", bold: true),
                  _pdfCell("Tax %", bold: true),
                  _pdfCell("Amount (Incl. Tax)", bold: true),
                ],
              ),
              ...List.generate(_items.length, (i) {
                final item = _items[i];
                return pw.TableRow(
                  children: [
                    _pdfCell("${i + 1}"),
                    _pdfCell(item.code),
                    _pdfCell(item.name),
                    _pdfCell(item.brand),
                    _pdfCell(item.unit),
                    _pdfCell(item.qty.toStringAsFixed(2)),
                    _pdfCell(item.rate.toStringAsFixed(2)),
                    _pdfCell('${item.tax}%'),
                    _pdfCell(item.netAmount.toStringAsFixed(2)),
                  ],
                );
              }),
            ],
          ),
          pw.SizedBox(height: 15),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.SizedBox(
              width: 200,
              child: pw.Column(
                children: [
                  _totalRow('Subtotal', subtotal),
                  _totalRow('Tax Total', taxTotal),
                  pw.Divider(),
                  _totalRow('Net Amount', total, bold: true),
                ],
              ),
            ),
          ),
          pw.SizedBox(height: 40),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(children: [pw.Text("Prepared By"), pw.SizedBox(height: 30)]),
              pw.Column(children: [pw.Text("Store Incharge"), pw.SizedBox(height: 30)]),
              pw.Column(children: [pw.Text("Approved By"), pw.SizedBox(height: 30)]),
            ],
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  pw.Widget _pdfCell(String text, {bool bold = false}) => pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(text, style: pw.TextStyle(fontSize: 8, fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      );

  pw.Widget _totalRow(String label, double value, {bool bold = false}) {
    final style = pw.TextStyle(
      fontSize: 9,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: style),
        pw.Text(value.toStringAsFixed(2), style: style),
      ],
    );
  }

  Widget _field(TextEditingController c, String l,
          {bool readOnly = false, double width = 200, FocusNode? focusNode}) =>
      SizedBox(
        width: width,
        child: TextField(
          focusNode: focusNode,
          controller: c,
          readOnly: readOnly,
          textInputAction: TextInputAction.next,
          onEditingComplete: _nextFocus,
          decoration: InputDecoration(labelText: l),
        ),
      );

  Widget _number(TextEditingController c, String l, FocusNode focusNode,
          FocusNode nextNode, FocusNode prevNode) =>
      SizedBox(
        width: 140,
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.arrowUp) {
              prevNode.requestFocus();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: TextField(
            focusNode: focusNode,
            controller: c,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => nextNode.requestFocus(),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l),
          ),
        ),
      );

  void _nextFocus() {
    FocusScope.of(context).nextFocus();
  }

  Widget _dateField() {
    return SizedBox(
      width: 180,
      child: TextField(
        focusNode: _dateFocus,
        readOnly: true,
        controller: TextEditingController(
          text: DateFormat('dd-MMM-yyyy').format(_date),
        ),
        decoration: const InputDecoration(
          labelText: 'Date',
          suffixIcon: Icon(Icons.calendar_today),
        ),
        onTap: () async {
          final selected = await pickSingleDate(
            context: context,
            initialDate: _date,
          );

          if (selected != null) {
            setState(() {
              _date = selected;
            });
          }
          _itemCodeFocus.requestFocus();
        },
      ),
    );
  }
}
