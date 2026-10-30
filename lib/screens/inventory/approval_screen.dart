import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../controllers/inventory/damage_controller.dart';
import '../../controllers/inventory/request_controller.dart';
import '../../controllers/purchase/purchase_order_controller.dart';

class ApprovalScreen extends StatefulWidget {
  const ApprovalScreen({super.key});

  @override
  State<ApprovalScreen> createState() => _ApprovalScreenState();
}

class _ApprovalScreenState extends State<ApprovalScreen>
    with SingleTickerProviderStateMixin {
  final requestCtrl = RequestController();
  final purchaseCtrl = PurchaseOrderController();
  final damageCtrl = DamageController();

  late final TabController _tabController;

  String _statusFilter = 'PENDING';
  DateTime? _fromDate;
  DateTime? _toDate;

  List<dynamic> _requestApprovals = [];
  List<dynamic> _purchaseApprovals = [];
  List<dynamic> _damageApprovals = [];

  bool _loading = false;

  final _statusOptions = ['PENDING', 'APPROVED', 'REJECTED', 'ALL'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() => _loading = true);

    final status = _statusFilter == 'ALL' ? null : _statusFilter;

    _requestApprovals = await requestCtrl.listApprovals(
      status: status,
      fromDate: _fromDate,
      toDate: _toDate,
    );
    _purchaseApprovals = await purchaseCtrl.listApprovals(
      status: status,
      fromDate: _fromDate,
      toDate: _toDate,
    );
    _damageApprovals = await damageCtrl.listApprovals(
      status: status,
      fromDate: _fromDate,
      toDate: _toDate,
    );

    setState(() => _loading = false);
  }

  double _calculateDynamicTotal(List<dynamic>? items) {
    if (items == null || items.isEmpty) return 0.0;

    double total = 0.0;
    for (var i in items) {
      final qty = double.tryParse(i['qty']?.toString() ?? '0') ?? 0.0;
      final rate = double.tryParse(i['rate']?.toString() ?? '0') ?? 0.0;
      total += (qty * rate);
    }
    return total;
  }

  Future<void> _setDateRange() async {
    // Upgraded to a modern unified DateRangePicker
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _fromDate != null && _toDate != null
          ? DateTimeRange(start: _fromDate!, end: _toDate!)
          : null,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            appBarTheme: const AppBarTheme(backgroundColor: Colors.blue),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _fromDate = picked.start;
        _toDate = picked.end;
      });
      await _loadAll();
    }
  }

  Future<void> _updateRequestApproval(int id, String status) async {
    await requestCtrl.updateApproval(id, status);
    await _loadAll();
  }

  Future<void> _updatePurchaseApproval(int id, String status) async {
    await purchaseCtrl.updateApproval(id, status);
    await _loadAll();
  }

  Future<void> _updateDamageApproval(int id, String status) async {
    await damageCtrl.updateApproval(id, status);
    await _loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FA), // Clean enterprise background
      appBar: AppBar(
        title: const Text('Approvals Center',
            style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: Theme.of(context).primaryColor,
          unselectedLabelColor: Colors.grey.shade600,
          indicatorWeight: 3,
          indicatorSize: TabBarIndicatorSize.label,
          tabs: const [
            Tab(text: 'Material Requests'),
            Tab(text: 'Purchase Orders'),
            Tab(text: 'Damage Entries'),
          ],
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildModernFilters(),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : TabBarView(
                    controller: _tabController,
                    children: [
                      _requestList(),
                      _purchaseList(),
                      _damageList(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // MODERN FILTERS SECTION
  // ==========================================
  Widget _buildModernFilters() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filter by Status',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade600),
              ),
              if (_fromDate != null || _toDate != null)
                InkWell(
                  onTap: () async {
                    setState(() {
                      _fromDate = null;
                      _toDate = null;
                    });
                    await _loadAll();
                  },
                  child: const Text('Clear Dates',
                      style: TextStyle(fontSize: 13, color: Colors.red)),
                )
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Status Choice Chips
                ..._statusOptions.map((status) {
                  final isSelected = _statusFilter == status;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(status),
                      selected: isSelected,
                      onSelected: (selected) async {
                        if (selected) {
                          setState(() => _statusFilter = status);
                          await _loadAll();
                        }
                      },
                      selectedColor:
                          Theme.of(context).primaryColor.withOpacity(0.15),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.black87,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  );
                }),
                const SizedBox(width: 8),
                // Date Range Button
                OutlinedButton.icon(
                  onPressed: _setDateRange,
                  icon: const Icon(Icons.date_range, size: 18),
                  label: Text(_fromDate != null && _toDate != null
                      ? '${DateFormat('dd MMM').format(_fromDate!)} - ${DateFormat('dd MMM yyyy').format(_toDate!)}'
                      : 'Date Range'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey.shade800,
                    side: BorderSide(color: Colors.grey.shade300),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _requestList() {
    if (_requestApprovals.isEmpty) return _emptyState('No Material Requests');

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _requestApprovals.length,
      itemBuilder: (context, index) {
        final r = _requestApprovals[index];
        final items = r['items'] as List<dynamic>? ?? [];
        return _enterpriseApprovalCard(
          title: 'Request #${r['request_no']}',
          referenceLabel: 'Department',
          referenceValue: r['department'] ?? 'N/A',
          date: _formatDate(r['request_date']),
          status: r['approval_status'] ?? 'PENDING',
          // Material requests usually don't have a financial total, so we pass 0
          totalAmount: _calculateDynamicTotal(items),
          items: items,
          onApprove: () => _updateRequestApproval(r['id'], 'APPROVED'),
          onReject: () => _updateRequestApproval(r['id'], 'REJECTED'),
        );
      },
    );
  }

  Widget _purchaseList() {
    if (_purchaseApprovals.isEmpty) return _emptyState('No Purchase Orders');

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _purchaseApprovals.length,
      itemBuilder: (context, index) {
        final p = _purchaseApprovals[index];
        final items = p['items'] as List<dynamic>? ?? [];
        return _enterpriseApprovalCard(
          title: 'PO #${p['po_no']}',
          referenceLabel: 'Supplier ID',
          referenceValue: p['supplier_id']?.toString() ?? 'N/A',
          date: _formatDate(p['po_date']),
          status: p['approval_status'] ?? 'PENDING',
          // Parse the total amount safely
          totalAmount: _calculateDynamicTotal(items),
          items: items,
          onApprove: () => _updatePurchaseApproval(p['id'], 'APPROVED'),
          onReject: () => _updatePurchaseApproval(p['id'], 'REJECTED'),
        );
      },
    );
  }

  Widget _damageList() {
    if (_damageApprovals.isEmpty) return _emptyState('No Damage Entries');

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _damageApprovals.length,
      itemBuilder: (context, index) {
        final d = _damageApprovals[index];
        return _enterpriseApprovalCard(
          title: 'Damage #${d['damage_no']}',
          referenceLabel: 'Recorded On',
          referenceValue: _formatDate(d['damage_date']),
          date: _formatDate(d['damage_date']),
          status: d['approval_status'] ?? 'PENDING',
          // Parse the total damage value safely
          totalAmount:
              double.tryParse(d['total_value']?.toString() ?? '0') ?? 0.0,
          items: d['items'] as List<dynamic>? ?? [],
          onApprove: () => _updateDamageApproval(d['id'], 'APPROVED'),
          onReject: () => _updateDamageApproval(d['id'], 'REJECTED'),
        );
      },
    );
  }

  Widget _enterpriseApprovalCard({
    required String title,
    required String referenceLabel,
    required String referenceValue,
    required String date,
    required String status,
    required double totalAmount,
    required List<dynamic> items,
    required VoidCallback onApprove,
    required VoidCallback onReject,
  }) {
    final normalizedStatus = status.toString().toUpperCase();
    final isPending = normalizedStatus == 'PENDING';

    final formatCurrency = NumberFormat.currency(locale: 'en_IN', symbol: '₹ ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Title & Badge
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                _statusBadge(normalizedStatus),
              ],
            ),
          ),
          Divider(height: 1, color: Colors.grey.shade100),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(referenceLabel,
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500)),
                      const SizedBox(height: 4),
                      Text(referenceValue,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Date',
                          style: TextStyle(
                              fontSize: 12, color: Colors.grey.shade500)),
                      const SizedBox(height: 4),
                      Text(date,
                          style: const TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
                // 🚨 NEW: Show Total Amount if greater than 0
                if (totalAmount > 0)
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Total Amount',
                            style: TextStyle(
                                fontSize: 12, color: Colors.grey.shade500)),
                        const SizedBox(height: 4),
                        Text(formatCurrency.format(totalAmount),
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).primaryColor)),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          if (items.isNotEmpty)
            Theme(
              data:
                  Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16),
                title: Text('${items.length} Items Requested',
                    style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w600)),
                children: [
                  Container(
                    color: Colors.grey.shade50,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: items.map((i) {
                        // Safely extract item name from nested object if it exists
                        String itemName = i['item_name'] ?? 'Unknown Item';
                        if (i['item_master'] != null &&
                            i['item_master']['item_name'] != null) {
                          itemName = i['item_master']['item_name'];
                        }

                        final brand = i['brand'] ?? i['item_master']?['brand'] ?? i['item']?['brand'] ?? '';
                        final qty = i['qty']?.toString() ?? '0';
                        final rate =
                            double.tryParse(i['rate']?.toString() ?? '0') ?? 0;
                        final amount =
                            double.tryParse(i['amount']?.toString() ?? '0') ??
                                (double.parse(qty) * rate);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text('$itemName${brand.toString().isEmpty ? '' : ' - $brand'} (Qty: $qty)',
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500)),
                              ),
                              if (amount > 0)
                                Text(formatCurrency.format(amount),
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500)),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  )
                ],
              ),
            ),

          if (isPending) ...[
            Divider(height: 1, color: Colors.grey.shade200),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: onReject,
                    icon: const Icon(Icons.close, size: 18),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: onApprove,
                    icon: const Icon(Icons.check, size: 18),
                    label: const Text('Approve'),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _statusBadge(String status) {
    Color bgColor;
    Color textColor;

    switch (status) {
      case 'APPROVED':
        bgColor = Colors.green.shade50;
        textColor = Colors.green.shade700;
        break;
      case 'REJECTED':
        bgColor = Colors.red.shade50;
        textColor = Colors.red.shade700;
        break;
      default: // PENDING
        bgColor = Colors.orange.shade50;
        textColor = Colors.orange.shade800;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _emptyState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null) return 'N/A';
    final parsed = DateTime.tryParse(value.toString());
    if (parsed == null) return value.toString();
    return DateFormat('dd MMM yyyy').format(parsed);
  }
}
