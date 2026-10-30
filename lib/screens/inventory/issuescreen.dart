import 'package:dropdown_search/dropdown_search.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../controllers/inventory/issue_controller.dart' show IssueController;
import '../../controllers/inventory/item_controller.dart';
import '../../controllers/inventory/request_controller.dart';
import '../../controllers/settings/property_info_controller.dart'
    show PropertyInfoController;
import '../../core/api/api_client.dart';
import '../../core/auth/token_storage.dart';
import '../../models/inventory/issue_item_model.dart';
import '../../models/inventory/item_model.dart';
import '../../models/inventory/stock_location_model.dart';
import '../../utils/date_picker_helper.dart';
import '../../widgets/scrollable_data_table.dart';

class IssueScreen extends StatefulWidget {
  const IssueScreen({super.key});

  @override
  State<IssueScreen> createState() => _IssueScreenState();
}

class _IssueScreenState extends State<IssueScreen> {
  // ================= HEADER =================
  final _indentNo = TextEditingController();
  String? _issueType;
  DateTime _date = DateTime.now();
  final _openReq = TextEditingController();
  final ctrl = IssueController();
  Item? _selectedItem;
  double _availableStock = 0;
  double _remainingStock = 0;
  String? _selectedItemName;
  int? _selectedBrandItemId;
  List<Item> _filteredBrands = [];
  final itemCtrl = ItemController();
  final propertyCtrl = PropertyInfoController();
  String _currentUserName = '';

  // ================= ITEM ENTRY =================
  final _code = TextEditingController();
  final _unit = TextEditingController(text: 'PCS');
  final _qty = TextEditingController();
  final _rate = TextEditingController();
  final _tax = TextEditingController();
  int? _editIndex;
  final List<IssueItem> _items = [];
  final issueTypes = ['Internal', 'Guest', 'Damage'];
  final requestCtrl = RequestController();
  List<dynamic> requestList = [];
  int? _selectedRequestId;

  StockLocationdata? _selectedDepartment;

  // NEW: State variable to prevent double-submits
  bool _isSaving = false;

  // NEW: ================= FOCUS NODES =================
  final FocusNode _deptFocus = FocusNode();
  final FocusNode _issueTypeFocus = FocusNode();
  final FocusNode _dateFocus = FocusNode();
  final FocusNode _reqFocus = FocusNode();

  final FocusNode _itemCodeFocus = FocusNode();
  final FocusNode _itemNameFocus = FocusNode();
  final FocusNode _brandFocus = FocusNode();
  final FocusNode _qtyFocus = FocusNode();
  final FocusNode _rateFocus = FocusNode();
  final FocusNode _taxFocus = FocusNode();
  final FocusNode _addBtnFocus = FocusNode();
  final FocusNode _saveBtnFocus = FocusNode();

  // NEW: GlobalKeys to control the DropdownSearch widgets programmatically
  final GlobalKey<DropdownSearchState<String>> _itemSearchKey =
      GlobalKey<DropdownSearchState<String>>();

  // ================= TOTALS =================
  double get totalAmount => _items.fold(0, (s, e) => s + e.amount);
  double get totalGST => _items.fold(0, (s, e) => s + e.gst);
  double get netAmount => totalAmount + totalGST;

  String get _documentStatus {
    if (_items.isEmpty) return 'CLOSED';

    final statuses = _items.map((e) => e.status.toUpperCase()).toList();
    if (statuses.every((e) => e == 'CLOSED')) return 'CLOSED';
    if (statuses.every((e) => e == 'OPEN')) return 'OPEN';
    return 'PARTIAL';
  }

  @override
  void initState() {
    super.initState();
    ctrl.loadInitialData();
    itemCtrl.load();
    _loadNextGrn();
    _loadRequests();
    _loadPropertyInfo();
    TokenStorage.getUser().then((u) {
      if (u != null && mounted) {
        setState(() => _currentUserName = u['username']?.toString() ?? u['name']?.toString() ?? '');
      }
    });

    // NEW: Auto-focus the first field when screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _deptFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    // NEW: Dispose all nodes
    _deptFocus.dispose();
    _issueTypeFocus.dispose();
    _dateFocus.dispose();
    _reqFocus.dispose();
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

  void _updateItemStatus(int index, String status) {
    final current = _items[index];
    setState(() {
      _items[index] = IssueItem(
        itemId: current.itemId,
        itemCode: current.itemCode,
        itemName: current.itemName,
        unit: current.unit,
        qty: current.qty,
        rate: current.rate,
        tax: current.tax,
        type: current.type,
        status: status,
      );
    });
  }

  Future<void> _saveItem() async {
    if (_selectedItem == null || _qty.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid quantity')),
      );
      return;
    }

    final qty = double.tryParse(_qty.text) ?? 0;
    final rate = double.tryParse(_rate.text) ?? 0;
    final tax = double.tryParse(_tax.text) ?? 0;

    if (qty <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter valid quantity')),
      );
      return;
    }

    if (qty > _availableStock) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Qty exceeds available stock')),
      );
      return;
    }
    final alreadyExists =
        _items.any((e) => e.itemId == _selectedItem!.id && _editIndex == null);

    if (alreadyExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Item already added. Please modify or delete existing item.',
          ),
        ),
      );
      return;
    }

    final item = IssueItem(
      itemId: _selectedItem!.id,
      itemCode: _selectedItem!.itemCode,
      itemName: _selectedItem!.itemName,
      brand: _selectedItem!.brand,
      unit: _selectedItem!.unit,
      qty: qty,
      rate: rate,
      tax: tax,
      type: _issueType ?? '',
      status: _editIndex == null ? 'CLOSED' : _items[_editIndex!].status,
    );

    setState(() {
      if (_editIndex == null) {
        _items.add(item);
        _remainingStock -= qty;
      } else {
        _items[_editIndex!] = item;
        _editIndex = null;
      }
    });

    // NEW: "Add More" Loop logic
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
      _clearItem();
      _itemCodeFocus.requestFocus(); // Back to start of loop
    } else {
      _clearItem();
      _saveBtnFocus.requestFocus(); // Straight to save button
    }
  }

  Future<void> _editItem(int i) async {
    final r = _items[i];

    _editIndex = i;
    final stock = await ctrl.getAvailableStock(r.itemCode);
    setState(() {
      _selectedItem = ctrl.items.firstWhere(
        (e) => e.itemCode == r.itemCode,
      );

      _filteredBrands =
          itemCtrl.list.where((e) => e.itemName == r.itemName).toList();
      _selectedBrandItemId = r.itemId;
      _selectedItemName = r.itemName;
      _code.text = r.itemCode;
      _unit.text = r.unit;
      _qty.text = r.qty.toString();
      _rate.text = r.rate.toString();
      _tax.text = r.tax.toString();
      _remainingStock = stock - r.qty;
      _availableStock = stock;
    });

    // NEW: Jump focus to Item Name when editing
    _itemNameFocus.requestFocus();
  }

  void _deleteItem(int i) {
    setState(() => _items.removeAt(i));
  }

  void _clearItem() {
    setState(() {
      _selectedBrandItemId = null;
      _selectedItem = null;
      _selectedItemName = null;

      _code.clear();
      _qty.clear();
      _rate.clear();
      _tax.clear();

      _editIndex = null;
    });
  }

  Future<void> _finalclearItem() async {
    setState(() {
      _selectedBrandItemId = null;
      _selectedItem = null;
      _selectedItemName = null;
      _selectedRequestId = null;
      _code.clear();
      _qty.clear();
      _rate.clear();
      _tax.clear();
      _unit.clear();
      _editIndex = null;
      _items.clear();
    });
    _loadNextGrn();
    _loadRequests();
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
  }

  Future<void> _loadRequests() async {
    final res = await requestCtrl.list();
    requestList = res;
    setState(() {});
  }

  Future<void> _loadNextGrn() async {
    try {
      final res = await ApiClient.get(
          "/api/inventory/issue/next-issue-no/?date=${_date.toIso8601String()}");
      if (res['success']) {
        _indentNo.text = res['data']['number'];
      }
    } catch (e) {
      showErrorSnackbar(e.toString());
    }
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: const Color(0xFFF4F6FA),
        appBar: AppBar(
          title: const Text('Issue Details'),
          centerTitle: true,
        ),
        body: FocusTraversalGroup(
          policy: OrderedTraversalPolicy(),
          child: AnimatedBuilder(
              animation: ctrl,
              builder: (_, __) {
                if (ctrl.loading) {
                  return const Center(child: CircularProgressIndicator());
                }
                return Padding(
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
                );
              }),
        ));
  }

  // ================= HEADER =================
  Widget _headerCard() {
    return _card(
      title: 'Issue Information',
      child: Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          SizedBox(
            width: 260,
            child: DropdownButtonFormField<StockLocationdata>(
              focusNode: _deptFocus, // UPDATED
              initialValue: _selectedDepartment,
              items: ctrl.departments.map((dept) {
                return DropdownMenuItem(
                  value: dept,
                  child: Text(dept.locationName),
                );
              }).toList(),
              onChanged: (dept) {
                setState(() {
                  _selectedDepartment = dept;
                });
                _issueTypeFocus.requestFocus(); // Chaining
              },
              decoration: const InputDecoration(labelText: 'Department'),
            ),
          ),

          // Issue No is generated automatically and remains read-only
          _field(_indentNo, 'Issue No', readOnly: true),

          _dropdown('Issue Type', issueTypes, _issueType, (v) {
            setState(() => _issueType = v);
            _dateFocus.requestFocus(); // Chaining
          }, focusNode: _issueTypeFocus),

          _dateField(),

          SizedBox(
            width: 260,
            child: DropdownButtonFormField<int>(
              focusNode: _reqFocus, // UPDATED
              initialValue: _selectedRequestId,
              items: requestList.map<DropdownMenuItem<int>>((req) {
                return DropdownMenuItem(
                  value: req['id'],
                  child: Text(req['request_no']),
                );
              }).toList(),
              onChanged: (v) async {
                final request = await requestCtrl.getById(v!);
                setState(() {
                  _selectedRequestId = v;

                  _selectedDepartment = ctrl.departments.firstWhere(
                    (d) => d.locationName == request['department'],
                  );

                  _items.clear();

                  for (var i in request['items']) {
                    if ((i['status'] ?? 'OPEN').toString().toUpperCase() ==
                        'CLOSED') {
                      continue;
                    }
                    _items.add(
                      IssueItem(
                        itemId: i['item_id'],
                        itemCode: i['item_code'],
                        itemName: i['item_master']['item_name'],
                        brand: i['item_master']?['brand'] ?? i['brand'] ?? '',
                        unit: i['item_master']['unit'],
                        qty: double.parse(i['qty'].toString()),
                        rate: double.parse(i['rate'].toString()),
                        tax: i['tax'] != null
                            ? double.parse(i['tax'].toString() ?? "0")
                            : 0,
                        type: _issueType ?? '',
                        status: (i['status'] == null ||
                                i['status'].toString().toUpperCase() == 'OPEN')
                            ? 'CLOSED'
                            : i['status'].toString().toUpperCase(),
                      ),
                    );
                  }
                });
                _selectedRequestId == null
                    ? (dept) => setState(() => _selectedDepartment = dept)
                    : null;

                _itemCodeFocus
                    .requestFocus(); // Move to Item Code once selected
              },
              decoration: const InputDecoration(labelText: 'Open Request'),
            ),
          ),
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
          _number(_rate, 'Rate',
              focusNode: _rateFocus,
              prevNode: _qtyFocus,
              onSubmit: () => _taxFocus.requestFocus()),
          _number(_tax, 'Tax %',
              focusNode: _taxFocus,
              prevNode: _rateFocus,
              onSubmit: () => _addBtnFocus.requestFocus()),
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

  // UPDATED: Wrapped Qty in Focus for reverse arrow logic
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
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              RegExp(r'^\d*\.?\d{0,2}'),
            ),
          ],
          decoration: const InputDecoration(labelText: 'Qty Issued'),
          onSubmitted: (_) => _rateFocus.requestFocus(),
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
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Qty exceeds available stock'),
                ),
              );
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
                  DataColumn(label: Text('Type')),
                  DataColumn(label: Text('Status')),
                  DataColumn(label: Text('Action')),
                ],
                rows: List.generate(_items.length, (i) {
                  final r = _items[i];
                  return DataRow(
                    color: WidgetStateProperty.all(
                        i.isEven ? Colors.grey.shade50 : Colors.white),
                    cells: [
                      DataCell(Text('${i + 1}')),
                      DataCell(Text(r.itemName)),
                      DataCell(Text(r.brand)),
                      DataCell(Text(r.unit)),
                      DataCell(Text(r.qty.toString())),
                      DataCell(Text(r.rate.toStringAsFixed(2))),
                      DataCell(Text(r.tax.toStringAsFixed(2))),
                      DataCell(Text(r.netAmount.toStringAsFixed(2))),
                      DataCell(Text(r.itemCode)),
                      DataCell(Text(r.type)),
                      DataCell(
                        DropdownButton<String>(
                          value: r.status,
                          items: const ['OPEN', 'PARTIAL', 'CLOSED']
                              .map((e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(e),
                                  ))
                              .toList(),
                          onChanged: (value) {
                            if (value != null) {
                              _updateItemStatus(i, value);
                            }
                          },
                        ),
                      ),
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
          _totalChip('Amount', totalAmount),
          _totalChip('GST', totalGST),
          _totalChip('Net', netAmount, highlight: true),
          const Spacer(),
          Text(
            'Document Status: $_documentStatus',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(width: 12),

          // UPDATED: Save Button with loading state and double-submit block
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
            onPressed: _isSaving ? null : _saveIssue,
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

  Future<void> _saveIssue() async {
    // NEW: Double-Submit protection
    if (_isSaving) return;

    if (_selectedDepartment == null) {
      _showMessage("Please select department");
      return;
    }

    if (_issueType == null) {
      _showMessage("Please select issue type");
      return;
    }

    if (_items.isEmpty) {
      _showMessage("Add at least one item");
      return;
    }

    // NEW: Instantly throw focus to Item Name to prevent button mashing
    _itemNameFocus.requestFocus();

    setState(() {
      _isSaving = true;
    });

    try {
      final header = {
        "issue_no": _indentNo.text,
        "issue_date": _date.toIso8601String(),
        "department": _selectedDepartment!.locationName,
        "indent_no": _indentNo.text,
        "issue_type": _issueType,
        "open_request_no": _selectedRequestId,
        "status": _documentStatus
      };

      final itemsPayload = _items.map((e) {
        return {
          "item_id": e.itemId,
          "item_code": e.itemCode,
          "qty": e.qty,
          "rate": e.rate,
          "tax": e.tax,
          "status": e.status,
        };
      }).toList();

      await ctrl.createIssue({
        "header": header,
        "items": itemsPayload,
      });

      _showMessage("Issue saved successfully");

      final shouldPrint = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text("Print Stock Out Slip"),
          content: const Text("Do you want to print this Issue Slip?"),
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
        await _printIssue();
      }

      _finalclearItem();
      _deptFocus.requestFocus(); // Return to top for a new Issue operation
    } catch (e) {
      _showMessage(e.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  void _nextFocus() {
    FocusScope.of(context).nextFocus();
  }

  // ================= COMMON UI =================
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

  // UPDATED: Field supports FocusNode and onSubmit
  Widget _field(TextEditingController c, String l,
          {bool readOnly = false,
          double width = 200,
          FocusNode? focusNode,
          VoidCallback? onSubmit}) =>
      SizedBox(
        width: width,
        child: TextField(
          focusNode: focusNode,
          controller: c,
          readOnly: readOnly,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) {
            if (onSubmit != null) onSubmit();
          },
          onEditingComplete: onSubmit == null ? _nextFocus : null,
          decoration: InputDecoration(labelText: l),
        ),
      );

  // UPDATED: Number field supports reverse arrow navigation
  Widget _number(TextEditingController c, String l,
          {FocusNode? focusNode,
          FocusNode? prevNode,
          VoidCallback? onSubmit}) =>
      SizedBox(
        width: 140,
        child: Focus(
          onKeyEvent: (node, event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.arrowUp) {
              prevNode?.requestFocus();
              return KeyEventResult.handled;
            }
            return KeyEventResult.ignored;
          },
          child: TextField(
            focusNode: focusNode,
            controller: c,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) {
              if (onSubmit != null) onSubmit();
            },
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: l),
          ),
        ),
      );

  // UPDATED: Dropdown accepts FocusNode for chaining
  Widget _dropdown(String l, List<String> d, String? v, ValueChanged<String?> c,
          {FocusNode? focusNode}) =>
      SizedBox(
        width: 260,
        child: DropdownButtonFormField<String>(
          focusNode: focusNode,
          initialValue: v,
          items:
              d.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: c,
          decoration: InputDecoration(labelText: l),
        ),
      );

  Widget _dateField() {
    return SizedBox(
      width: 180,
      child: TextField(
        focusNode: _dateFocus, // UPDATED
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
          _reqFocus.requestFocus(); // Move to Open Request selection
        },
      ),
    );
  }

  Future<void> _printIssue() async {
    final pdf = pw.Document();
    final property = propertyCtrl.data;

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(24),
        build: (context) => [
          /// ================= HEADER =================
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
                  "STOCK ISSUE SLIP",
                  style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                ),
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= ISSUE INFO =================
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Issue No: ${_indentNo.text}"),
                  pw.Text("Date: ${DateFormat('dd-MMM-yyyy').format(_date)}"),
                  pw.Text(
                      "Department: ${_selectedDepartment?.locationName ?? ''}"),
                ],
              ),
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text("Issue Type: ${_issueType ?? ''}"),
                  pw.Text("Request ID: ${_selectedRequestId ?? ''}"),
                  pw.Text("Status: $_documentStatus"),
                ],
              ),
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= ITEM TABLE =================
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
                  _cell("Tax %"),
                  _cell("Amount (Incl. Tax)"),
                ],
              ),
              ...List.generate(_items.length, (i) {
                final r = _items[i];
                return pw.TableRow(
                  children: [
                    _cell("${i + 1}"),
                    _cell(r.itemName),
                    _cell(r.brand),
                    _cell(r.unit),
                    _cell(r.qty.toString()),
                    _cell(r.rate.toStringAsFixed(2)),
                    _cell(r.tax.toString()),
                    _cell(r.netAmount.toStringAsFixed(2)),
                  ],
                );
              })
            ],
          ),

          pw.SizedBox(height: 20),

          /// ================= TOTALS =================
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Container(
              width: 250,
              child: pw.Column(
                children: [
                  _total("Sub Total", totalAmount),
                  _total("GST", totalGST),
                  pw.Divider(),
                  _total("Net Amount", netAmount, bold: true),
                ],
              ),
            ),
          ),

          pw.SizedBox(height: 30),

          /// ================= FOOTER =================
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(children: [
                pw.Text("Issued By (Store)"),
                pw.SizedBox(height: 30),
              ]),
              pw.Column(children: [
                pw.Text("Received By (Department)"),
                pw.SizedBox(height: 30),
              ]),
              pw.Column(children: [
                pw.Text("Approved By"),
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
        pw.Text(label,
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
        pw.Text(value.toStringAsFixed(2),
            style: pw.TextStyle(
                fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal)),
      ],
    );
  }

  Widget _totalChip(String label, double value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: Chip(
        backgroundColor:
            highlight ? Colors.orange.shade100 : Colors.grey.shade200,
        label: Text(
          '$label : ${value.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
