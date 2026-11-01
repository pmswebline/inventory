import 'dart:async';

import 'package:flutter/material.dart';
import 'package:inventory/models/security/app_user_model.dart';
import 'package:inventory/screens/dashboard/system_update_screen.dart';
import 'package:inventory/screens/reports/return_report_screen.dart';
import 'package:inventory/screens/settings/settinginv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import 'package:intl/intl.dart';

import '../../controllers/dashboard/dashboard_controller.dart'
    as UserProfiledata;
import '../../controllers/reports/inventory_dashboard_controller.dart';
import '../../controllers/security/user_controller.dart';
import '../../controllers/settings/backup_service.dart';
import '../../controllers/settings/notification_services.dart';
import '../../controllers/settings/property_info_controller.dart';
import '../../controllers/settings/system_settings_controller.dart';
import '../../core/api/api_client.dart';
import '../../core/auth/token_storage.dart';
import '../../core/config/app_config.dart';
import '../../models/auth/permission_service.dart';
import '../../models/common/property_info_model.dart';
import '../auth/inventorylogin.dart' show InventoryLoginScreen;
import '../auth/usermanagementinv.dart';
import '../inventory/approval_screen.dart';
import '../inventory/damageiteminv.dart';
import '../inventory/issuescreen.dart';
import '../inventory/itemmasterinv.dart';
import '../inventory/purchaseorderinv.dart';
import '../inventory/receiving.dart';
import '../inventory/requestiteminv.dart';
import '../inventory/returnissueitem.dart';
import '../inventory/suppliermaster.dart';
import '../inventory/supplierreturn.dart';
import '../modify/purchase_modify.dart';
import '../modify/receiving_modify.dart';
import '../modify/request_modify.dart';
import '../modify/stock_out_modify.dart';
import '../reports/closingreportinv.dart';
import '../reports/audit_report_screen.dart';
import '../reports/damage_report_screen.dart';
import '../reports/damagereportinv.dart';
import '../reports/expiry_report_screen.dart';
import '../reports/purchasereport.dart';
import '../reports/request_report_screen.dart';
import '../reports/stockbalance.dart';
import '../reports/stockinreport.dart';
import '../reports/stock_ledger_report_screen.dart';
import '../reports/stockoutreportfo.dart';
import '../reports/supplier_return_report_screen.dart';
import '../reports/supplierpayment.dart';
import '../settings/helpinv.dart';
import '../settings/numberingfo.dart';
import '../settings/propertyinfoinv.dart';
import '../settings/stocklocationinv.dart';
import '../hrms/hrms_dashboard.dart';
import 'notification_screen.dart';

class UserInventoryDashboard extends StatefulWidget {
  final String outletCode;
  const UserInventoryDashboard({super.key, required this.outletCode});

  @override
  State<UserInventoryDashboard> createState() => _UserInventoryDashboardState();
}

class _UserInventoryDashboardState extends State<UserInventoryDashboard> {
  bool _isNetworkTerminal() {
    return !AppConfig.baseUrl.contains('127.0.0.1') &&
        !AppConfig.baseUrl.contains('localhost');
  }

  // USER SESSION

  final DateTime _loginTime =
      DateTime.now().subtract(const Duration(hours: 3, minutes: 20));

  UserProfile? user;
  // 🔥 SUPPLIER FINANCE DATA
  // KPI
  double todayIn = 24;
  double todayOut = 31;
  int lowStock = 12;
  double stockValue = 642300;
  final UserController userCtrl = UserController();
  // DATA
  List<String> lowStockItems = [];
  List<_TxnDay> issueReceive7 = [];
  List<_DeptIssue> deptIssue = [];
  List<_DamageDay> damage7 = [];
  List<_CategoryStock> categoryStock = [];
  List<_SupplierPayment> supplierPayments = [];
  List<_UnpaidSupplier> unpaidSuppliers = [];
  Timer? _notificationTimer;
  Timer? _clockTimer;
  Timer? _backupStatusTimer;
  String currentVersion = "";
  final InventoryDashboardController dashboardCtrl =
      InventoryDashboardController();
  final propertyCtrl = PropertyInfoController();
  final systemSettingsCtrl = SystemSettingsController();
  PropertyInfo? property;
  String _userRole = '';
  bool _isSyncing = false;
  bool _isUploadingCloudBackup = false;
  bool _notificationsEnabled = true;
  DateTime _dashboardClock = DateTime.now();
  Map<String, dynamic>? _cloudBackupStatus;

  @override
  void initState() {
    super.initState();
    _loadPropertyInfo();
    _loadDashboard();
    _verifyDataProtection();
    loadUser();
    _loadUserRole();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _dashboardClock = DateTime.now());
    });
    _backupStatusTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _loadCloudBackupStatus();
    });
  }

  Future<void> _loadUserRole() async {
    final role = await TokenStorage.getRole();

    if (mounted) {
      setState(() {
        _userRole = role ?? '';
      });
      if ((role ?? '').toUpperCase() == 'ADMIN') {
        _loadCloudBackupStatus();
      }
    }
  }

  Future<void> _performSync() async {
    setState(() => _isSyncing = true);

    try {
      final success = await BackupService.syncLatest();

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Database synced successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to sync database. Please try again.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSyncing = false);
      }
    }
  }

  Future<void> _verifyDataProtection() async {
    await _loadCloudBackupStatus();
  }

  Future<void> _loadCloudBackupStatus() async {
    if (_userRole.toUpperCase() != 'ADMIN') return;
    try {
      final status = await BackupService.getCloudStatus();
      if (mounted) setState(() => _cloudBackupStatus = status);
    } catch (_) {
      // Keep the last known status visible if the server is temporarily offline.
    }
  }

  Future<void> _uploadCloudBackupNow() async {
    if (_isUploadingCloudBackup) return;
    setState(() => _isUploadingCloudBackup = true);
    try {
      final uploadedAt = await BackupService.uploadCloudBackupNow();
      await _loadCloudBackupStatus();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Cloud backup uploaded at ${DateFormat('dd MMM yyyy, hh:mm a').format(uploadedAt)}',
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception:', '').trim()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _isUploadingCloudBackup = false);
    }
  }

  DateTime? _lastCloudUploadAt() {
    final value = _cloudBackupStatus?['lastSyncTime'];
    if (value is num) {
      return DateTime.fromMillisecondsSinceEpoch(value.toInt());
    }
    final milliseconds = int.tryParse(value?.toString() ?? '');
    return milliseconds == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(milliseconds);
  }

  Widget _cloudBackupBanner() {
    if (_userRole.toUpperCase() != 'ADMIN' || _cloudBackupStatus == null) {
      return const SizedBox.shrink();
    }

    final lastUpload = _lastCloudUploadAt();
    final isOverdue = lastUpload == null ||
        DateTime.now().difference(lastUpload) > const Duration(hours: 24);
    final color = isOverdue ? Colors.orange.shade800 : Colors.green.shade800;
    final background = isOverdue ? Colors.orange.shade50 : Colors.green.shade50;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        children: [
          Icon(isOverdue ? Icons.cloud_upload_outlined : Icons.cloud_done,
              color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lastUpload == null
                      ? 'No successful cloud backup yet'
                      : 'Last uploaded to cloud: ${DateFormat('dd MMM yyyy, hh:mm a').format(lastUpload)}',
                  style: TextStyle(fontWeight: FontWeight.w700, color: color),
                ),
                Text(
                  isOverdue
                      ? 'Backup is due. Upload a backup now.'
                      : 'Cloud backup is current.',
                  style: TextStyle(color: color, fontSize: 12),
                ),
              ],
            ),
          ),
          if (isOverdue)
            FilledButton.icon(
              onPressed:
                  _isUploadingCloudBackup ? null : _uploadCloudBackupNow,
              icon: _isUploadingCloudBackup
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.upload, size: 18),
              label: Text(_isUploadingCloudBackup ? 'Uploading...' : 'Upload'),
              style: FilledButton.styleFrom(backgroundColor: color),
            ),
        ],
      ),
    );
  }

  Future<void> _loadPropertyInfo() async {
    await propertyCtrl.load();
    property = propertyCtrl.data;
    setState(() {});
  }

  Future<void> loadUser() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    currentVersion = packageInfo.version;
    final u = await UserProfiledata.load();
    try {
      setState(() {
        user = u;
      });

      var token = await TokenStorage.read();

      final bool isTokenValid = token != null && !TokenStorage.isExpired(token);

      if (!isTokenValid) {
        return;
      }

      await _loadNotificationPreference();
      _notificationTimer?.cancel(); // prevent duplicate timers

      _notificationTimer =
          Timer.periodic(const Duration(minutes: 1), (timer) async {
        final bool isTokenValid = !TokenStorage.isExpired(token);
        if (!isTokenValid) {
          await TokenStorage.clear();
          _notificationTimer?.cancel();
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const InventoryLoginScreen()));
          return;
        }

        await _loadNotificationPreference();
        if (!_notificationsEnabled) {
          return;
        }

        try {
          final res = await ApiClient.get('/api/notifications');
          for (final n in res['data']) {
            if (n['is_read'] == false) {
              NotificationService.show(n['id'], n['title'], n['message']);
            }
          }
        } catch (e) {
          _notificationTimer?.cancel();
        }
      });
    } catch (e) {
      _notificationTimer?.cancel();
    }
  }

  Future<void> _loadNotificationPreference() async {
    try {
      await systemSettingsCtrl.load();
      _notificationsEnabled =
          systemSettingsCtrl.settings?.enableNotifications ?? true;
    } catch (_) {
      _notificationsEnabled = true;
    }
  }

  Future<void> _loadDashboard() async {
    try {
      Future.delayed(const Duration(seconds: 1));
      final data = await dashboardCtrl.load();

      setState(() {
        // KPI
        todayIn = double.parse(data['kpis']['todayIn'].toString());
        todayOut = double.parse(data['kpis']['todayOut'].toString());
        lowStock = data['kpis']['lowStock'];
        stockValue = data['kpis']['stockValue'].toDouble();

        // Low stock list
        lowStockItems = List<String>.from(data['lowStockItems']);

        // Issue vs Receive
        issueReceive7 = (data['issueReceive7Days'] as List)
            .map((e) => _TxnDay(
                  e['day'],
                  double.parse(e['received']),
                  double.parse(e['issued']),
                ))
            .toList();

        // Department issue
        deptIssue = (data['departmentIssue'] as List)
            .map((e) => _DeptIssue(
                  e['dept'] ?? "HK",
                  double.parse(e['qty'].toString()),
                ))
            .toList();

        // Damage trend
        damage7 = (data['damageTrend7Days'] as List)
            .map((e) => _DamageDay(
                  e['day'],
                  double.parse(e['qty'].toString()),
                ))
            .toList();

        // Category stock
        categoryStock = (data['categoryStock'] as List)
            .map((e) => _CategoryStock(
                  e['category'],
                  int.parse(e['percent'].toString()),
                ))
            .toList();

        // Supplier payments
        supplierPayments = (data['supplierPayments'] as List)
            .map((e) => _SupplierPayment(
                  e['supplier'],
                  double.parse(e['paid'].toString()),
                  double.parse(e['unpaid'].toString()),
                ))
            .toList();

        // Unpaid suppliers
        unpaidSuppliers = (data['unpaidSuppliers'] as List)
            .map((e) => _UnpaidSupplier(
                  e['supplier'],
                  double.parse(e['amount'].toString()),
                ))
            .toList();
      });
    } catch (e) {
      // Check if the server says the token is expired or invalid
      if (e
              .toString()
              .toLowerCase()
              .contains('SESSION_EXPIRED'.toLowerCase()) ||
          e.toString().toLowerCase().contains('INVALID_TOKEN'.toLowerCase())) {
        await TokenStorage.clear();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );

          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
                builder: (context) => const InventoryLoginScreen()),
            (route) => false,
          );
        }
      }
    }
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    _clockTimer?.cancel();
    _backupStatusTimer?.cancel();
    super.dispose();
  }

  String get sessionDuration {
    final d = DateTime.now().difference(_loginTime);
    return '${d.inHours}h ${d.inMinutes % 60}m';
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width > 1000;
    final bool isNetworkTerminal = _isNetworkTerminal();

    return Scaffold(
      drawer: _buildInventoryDrawer(),
      appBar: AppBar(
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Inventory Dashboard',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            const SizedBox(width: 18),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF5E35B1), Color(0xFF8E24AA)],
                ),
                borderRadius: BorderRadius.circular(9),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF5E35B1).withOpacity(0.22),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.schedule, size: 18, color: Colors.white),
                  const SizedBox(width: 7),
                  Text(
                    '${DateFormat('dd MMM yyyy').format(_dashboardClock)}  |  ${DateFormat('hh:mm:ss a').format(_dashboardClock)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_userRole == 'ADMIN' && !isNetworkTerminal)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _isSyncing
                  ? const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white),
                      ),
                    )
                  : IconButton(
                      icon: const Icon(Icons.cloud_download),
                      tooltip: 'Sync Latest Data',
                      onPressed: _performSync,
                    ),
            ),
          IconButton(
              tooltip: 'Refresh',
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => UserInventoryDashboard(
                              outletCode: widget.outletCode,
                            )));
              },
              icon: const Icon(Icons.refresh)),
          IconButton(
              tooltip: 'Notifications',
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const NotificationScreen()));
              },
              icon: const Icon(Icons.notifications_none)),
          IconButton(
              tooltip: 'Logout',
              onPressed: () async {
                await TokenStorage.clear();
                _notificationTimer?.cancel();
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const InventoryLoginScreen()));
              },
              icon: const Icon(Icons.logout)),
        ],
      ),
      body: property == null
          ? Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 450),
                padding: const EdgeInsets.all(40.0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.storefront_outlined,
                          size: 56, color: Colors.blue.shade700),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "Business Profile Incomplete",
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Your property details have not been configured yet. Please update your business information to ensure invoices and reports are generated correctly.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const PropertyInfoScreen(
                                        outletid: 0,
                                      )));
                        },
                        icon: const Icon(Icons.edit_document),
                        label: const Text(
                          "Update Property Info",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _cloudBackupBanner(),
                  _kpiRow(),
                  const SizedBox(height: 12),

                  // ALERT
                  _lowStockAlert(),

                  const SizedBox(height: 12),

                  Expanded(
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                _card(_issueReceiveChart()),
                                const SizedBox(height: 12),
                                _card(_damageChart()),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: isWide ? 420 : 320,
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                _card(_deptIssueChart()),
                                const SizedBox(height: 12),
                                _card(_categoryStockChart()),
                                const SizedBox(height: 12),
                                _card(_supplierPaidUnpaidChart()),
                                const SizedBox(height: 12),
                                _card(_supplierValueChart()),
                                const SizedBox(height: 12),
                                _card(_unpaidSupplierList()),
                              ],
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }

// =====================================================================
  // CLOUD OPT-IN
  // =====================================================================
  void _showEnableCloudDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // Prevents accidental dismissal
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: EdgeInsets.zero, // We use custom padding inside
        content: ConstrainedBox(
          constraints: const BoxConstraints(
              maxWidth: 400), // Keeps it looking good on Desktop/Web
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- Header Section ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.cloud_done_outlined,
                        size: 56, color: Colors.blue.shade700),
                    const SizedBox(height: 16),
                    Text(
                      'Secure Your Data',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              // --- Body Section ---
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Text(
                  'Your inventory data is currently stored only on this device. '
                  'Enable automatic Google Drive backups to ensure your business data is protected against hardware failure or loss.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14, height: 1.5, color: Colors.black87),
                ),
              ),
              // --- Action Buttons ---
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          'Remind Me Later',
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const SettingsScreen()));
                        },
                        icon: const Icon(Icons.security, size: 18),
                        label: const Text('Enable Backup'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          backgroundColor: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================================
  //  SYNC WARNING
  // =====================================================================
  void _showSyncWarningDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: EdgeInsets.zero,
        content: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // --- Header Section ---
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                ),
                child: Column(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: 56, color: Colors.orange.shade700),
                    const SizedBox(height: 16),
                    Text(
                      'Action Required',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade900,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              // --- Body Section ---
              const Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: Text(
                  'Your data has not successfully synced to the cloud in over 24 hours. '
                  'Please check your internet connection to ensure your store data remains safely backed up.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14, height: 1.5, color: Colors.black87),
                ),
              ),
              // --- Action Buttons ---
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: Colors.orange.shade700,
                    ),
                    child: const Text('I Understand'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SUPPLIER CHARTS =================

  Widget _supplierPaidUnpaidChart() {
    return SfCartesianChart(
      title: const ChartTitle(text: 'Supplier Paid vs Unpaid'),
      primaryXAxis: const CategoryAxis(),
      legend: const Legend(isVisible: true),
      series: [
        ColumnSeries<_SupplierPayment, String>(
          name: 'Paid',
          dataSource: supplierPayments,
          xValueMapper: (d, _) => d.supplier,
          yValueMapper: (d, _) => d.paid,
        ),
        ColumnSeries<_SupplierPayment, String>(
          name: 'Unpaid',
          dataSource: supplierPayments,
          xValueMapper: (d, _) => d.supplier,
          yValueMapper: (d, _) => d.unpaid,
        ),
      ],
    );
  }

  Widget _supplierValueChart() {
    return SfCircularChart(
      title: const ChartTitle(text: 'Supplier Value Share'),
      legend: const Legend(isVisible: true),
      series: [
        DoughnutSeries<_SupplierPayment, String>(
          dataSource: supplierPayments,
          xValueMapper: (d, _) => d.supplier,
          yValueMapper: (d, _) => d.paid + d.unpaid,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        ),
      ],
    );
  }

  Widget _unpaidSupplierList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('⚠ Unpaid Suppliers',
            style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...unpaidSuppliers.map(
          (e) => ListTile(
            leading: const Icon(Icons.warning_amber, color: Colors.red),
            title: Text(e.supplier),
            trailing: Text(
              '₹${e.amount.toStringAsFixed(0)}',
              style: const TextStyle(
                  color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  // ================= DRAWER =================
  Widget _buildInventoryDrawer() {
    // replace with logged-in user data
    final userName = user?.username ?? "";
    final userRole = user?.role ?? "";
    final userEmail = user?.name ?? "";
    final hotelName = user?.propertyName ?? "";

    return Drawer(
      child: ListView(
        children: [
          // ================= HEADER =================
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
            ),
            currentAccountPicture: CircleAvatar(
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: userName.isNotEmpty
                    ? Text(
                        userName.substring(0, 1).toUpperCase() ?? "",
                        style: const TextStyle(color: Colors.black),
                      )
                    : const Icon(Icons.person)),
            accountName: Text(
              userRole,
              style: const TextStyle(
                  color: Colors.black, fontWeight: FontWeight.bold),
            ),
            accountEmail: Text(
              '$userEmail • $userName',
              style: const TextStyle(color: Colors.black),
            ),
            otherAccountsPictures: [
              IconButton(
                tooltip: 'Profile',
                onPressed: () {
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  // );
                },
                icon: const Icon(Icons.person),
              ),
            ],
          ),

          // ================= STOCK OPERATIONS =================
          if (_hasAnyPermission([
            'PURCHASE_ORDER',
            'ITEM_REQUEST',
            'STOCK_IN',
            'STOCK_OUT',
            'RETURN',
            'SUPPLIER_RETURN',
            'DAMAGE',
            'SUPPLIER_PAYMENT'
          ])) ...[
            _sectionTitle('Stock Operations'),
            _drawerItem(Icons.shopping_cart_checkout, 'Purchase Order',
                permission: 'PURCHASE_ORDER', onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PurchaseOrderScreen()),
              );
            }),
            _drawerItem(Icons.assignment_outlined, 'Item Request',
                permission: 'ITEM_REQUEST', onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RequestItemScreen()),
              );
            }),
            _drawerItem(Icons.verified_outlined, 'Approvals',
                permission: 'APPROVALS', onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ApprovalScreen()),
              );
            }),
            _drawerItem(Icons.download, 'Stock In (Receive)',
                permission: 'STOCK_IN', onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ReceivingScreen()));
            }),
            _drawerItem(Icons.upload, 'Stock Out (Issue)',
                permission: 'STOCK_OUT', onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const IssueScreen()));
            }),
            _drawerItem(Icons.undo, 'Return Issued Items', permission: 'RETURN',
                onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ReturnIssuedItemScreen()));
            }),
            _drawerItem(Icons.keyboard_return, 'Supplier Return',
                permission: 'SUPPLIER_RETURN', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SupplierReturnScreen()));
            }),
            _drawerItem(Icons.warning_amber, 'Damage Items',
                permission: 'DAMAGE', onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DamageItemScreen()));
            }),
            _drawerItem(Icons.payment, 'Supplier Payment',
                permission: 'SUPPLIER_PAYMENT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SupplierPaymentScreen()));
            }),
            const Divider(),
          ],

          if (_hasAnyPermission([
            'MODIFY_REQUEST',
            'MODIFY_PURCHASE',
            'MODIFY_RECEIVING',
            'MODIFY_ISSUE'
          ])) ...[
            _sectionTitle('Modify'),
            _drawerItem(
              Icons.edit_note,
              'Modify Request',
              permission: 'MODIFY_REQUEST',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const RequestModifyScreen()),
                );
              },
            ),
            _drawerItem(
              Icons.assignment,
              'Modify Purchase Order',
              permission: 'MODIFY_PURCHASE',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PurchaseOrderModifyScreen()),
                );
              },
            ),
            _drawerItem(
              Icons.inventory_2,
              'Modify Receiving (GRN)',
              permission: 'MODIFY_RECEIVING',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ModifyReceivingScreen()),
                );
              },
            ),
            _drawerItem(
              Icons.outbox,
              'Modify Issue',
              permission: 'MODIFY_ISSUE',
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const IssueModifyScreen()),
                );
              },
            ),
            const Divider(),
          ],

          if (_hasAnyPermission([
            'ITEM_MASTER',
            'SUPPLIER_MASTER',
            'NUMBERING_SETTINGS',
            'PROPERTY_INFORMATION',
            'STOCK_LOCATION',
            'USER_MANAGEMENT'
          ])) ...[
            // ================= MASTERS =================
            _sectionTitle('Masters'),

            _drawerItem(Icons.inventory_2_outlined, 'Item Master',
                permission: 'ITEM_MASTER', onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const ItemMasterScreen()));
            }),
            _drawerItem(Icons.store, 'Supplier Master',
                permission: 'SUPPLIER_MASTER', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SupplierMasterScreen()));
            }),

            _drawerItem(Icons.settings_suggest_outlined, 'Numbering Settings',
                permission: 'NUMBERING_SETTINGS', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const NumberingSettingsScreen()));
            }),

            _drawerItem(Icons.business_outlined, 'Property Information',
                permission: 'PROPERTY_INFORMATION', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PropertyInfoScreen(
                            outletid: 0,
                          )));
            }),

            _drawerItem(Icons.location_on_outlined, 'Departments',
                permission: 'STOCK_LOCATION', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const StockLocationScreen()));
            }),

            _drawerItem(Icons.supervised_user_circle, 'User Management',
                permission: 'USER_MANAGEMENT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const UserManagementScreen()));
            }),

            const Divider(),
          ],

          if (_hasAnyPermission([
            'STOCK_BALANCE',
            'DAMAGE_SUMMARY',
          ])) ...[
            _sectionTitle('Stock View'),
            _drawerItem(Icons.inventory_2, 'Stock Balance',
                permission: 'STOCK_BALANCE', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const StockBalanceScreen()));
            }),
            _drawerItem(Icons.warning, 'Damage Summary',
                permission: 'DAMAGE_SUMMARY', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const DamageReportScreen()));
            }),
            const Divider(),
          ],

          if (_hasAnyPermission([
            'STOCK_IN_REPORT',
            'STOCK_OUT_REPORT',
            'CLOSING_REPORT',
            'PURCHASE_REPORT',
            'RETURN_REPORT',
            'REQUEST_REPORT',
            'DAMAGE_REPORT',
            'SUPPLIER_RETURN_REPORT'
          ])) ...[
            // ================= REPORTS =================
            _sectionTitle('Reports'),
            _drawerItem(Icons.receipt_long, 'Stock In Report',
                permission: 'STOCK_IN_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const StockInReportScreen()));
            }),
            _drawerItem(Icons.receipt, 'Stock Out Report',
                permission: 'STOCK_OUT_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const StockOutReportScreen()));
            }),
            _drawerItem(Icons.list_alt, 'Stock Ledger Report',
                permission: 'REPORTS', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const StockLedgerReportScreen()));
            }),

            _drawerItem(Icons.inventory, 'Closing Report',
                permission: 'CLOSING_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ClosingReportScreen()));
            }),
            _drawerItem(Icons.store, 'Purchase Report',
                permission: 'PURCHASE_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const PurchaseOrderReportScreen()));
            }),
            _drawerItem(Icons.refresh, 'Return Report',
                permission: 'RETURN_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ReturnReportScreen()));
            }),
            _drawerItem(Icons.outbond_rounded, 'Request Report',
                permission: 'REQUEST_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const RequestReportScreen()));
            }),
            _drawerItem(Icons.event_busy, 'Expiry Report',
                permission: 'REPORTS', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ExpiryReportScreen()));
            }),
            _drawerItem(Icons.warehouse, 'Damage Report',
                permission: 'DAMAGE_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const DamageReportSumScreen()));
            }),
            _drawerItem(Icons.keyboard_return, 'Supplier Return Report',
                permission: 'SUPPLIER_RETURN_REPORT', onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const SupplierReturnReportScreen()));
            }),
            if (_userRole.toUpperCase() == 'ADMIN')
              _drawerItem(Icons.manage_search, 'Audit Report',
                  permission: 'REPORTS', onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const AuditReportScreen()));
              }),

            const Divider(),
          ],

          if (_hasAnyPermission(['SETTINGS'])) ...[
            _sectionTitle('System'),
            _drawerItem(Icons.help_outline, 'Help', onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const HelpScreen()));
            }),
            _drawerItem(Icons.settings, 'Settings', permission: 'SETTINGS',
                onTap: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()));
            }),
            _drawerItem(Icons.lock_reset, 'Change Password', onTap: () async {
              Navigator.pop(context);
              _changePassword(userName);
            }),
            _drawerItem(Icons.logout, 'Logout', onTap: () async {
              await TokenStorage.clear();
              _notificationTimer?.cancel();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const InventoryLoginScreen()),
              );
            }),
          ],
          // ================= FOOTER =================

          const Divider(),
          _drawerItem(
            Icons.system_update_alt,
            'Check for Updates',
            permission: 'SYSTEM_UPDATE',
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const SystemUpdateScreen()));
            },
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    hotelName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('v $currentVersion',
                        style: const TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    const Text('Build: 2025-12-04',
                        style: TextStyle(fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(
    IconData ic,
    String label, {
    VoidCallback? onTap,
    String? permission,
  }) {
    if (permission != null && !PermissionService.can(permission)) {
      return const SizedBox();
    }

    return ListTile(
      leading: Icon(ic),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: onTap ?? () => Navigator.of(context).pop(),
    );
  }

  void _changePassword(String username) {
    final formKey = GlobalKey<FormState>();
    final oldPass = TextEditingController();
    final newPass = TextEditingController();
    final confirm = TextEditingController();

    bool obscureOld = true;
    bool obscureNew = true;
    bool obscureConfirm = true;
    bool loading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: const Row(
                children: [
                  Icon(Icons.security, color: Colors.blue),
                  SizedBox(width: 12),
                  Text('Change Password', style: TextStyle(fontSize: 18)),
                ],
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 20),
                        decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(8)),
                        child: Text(
                          "Updating password for: $username",
                          style:
                              const TextStyle(color: Colors.blue, fontSize: 13),
                        ),
                      ),

                      // CURRENT PASSWORD
                      TextFormField(
                        controller: oldPass,
                        obscureText: obscureOld,
                        decoration: InputDecoration(
                          labelText: 'Current Password *',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(obscureOld
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () =>
                                setDialogState(() => obscureOld = !obscureOld),
                          ),
                        ),
                        validator: (v) =>
                            v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 16),

                      // NEW PASSWORD
                      TextFormField(
                        controller: newPass,
                        obscureText: obscureNew,
                        decoration: InputDecoration(
                          labelText: 'New Password *',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.lock_reset),
                          suffixIcon: IconButton(
                            icon: Icon(obscureNew
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () =>
                                setDialogState(() => obscureNew = !obscureNew),
                          ),
                        ),
                        validator: (v) => v == null || v.length < 8
                            ? 'Must be at least 8 characters'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // CONFIRM PASSWORD
                      TextFormField(
                        controller: confirm,
                        obscureText: obscureConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm New Password *',
                          border: const OutlineInputBorder(),
                          prefixIcon: const Icon(Icons.check_circle_outline),
                          suffixIcon: IconButton(
                            icon: Icon(obscureConfirm
                                ? Icons.visibility
                                : Icons.visibility_off),
                            onPressed: () => setDialogState(
                                () => obscureConfirm = !obscureConfirm),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (v != newPass.text)
                            return 'Passwords do not match';
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              actionsAlignment: MainAxisAlignment.spaceBetween,
              actions: [
                TextButton(
                  onPressed: loading ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: loading
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) return;

                          setDialogState(() => loading = true);

                          try {
                            await userCtrl.changePassword(
                                username, oldPass.text, newPass.text);

                            if (!context.mounted) return;
                            Navigator.pop(ctx); // Close dialog

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content:
                                      Text('Password updated successfully.'),
                                  backgroundColor: Colors.green),
                            );
                            await TokenStorage.clear();
                            _notificationTimer?.cancel();
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const InventoryLoginScreen()));
                          } catch (e) {
                            setDialogState(() => loading = false);

                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content: Text(e
                                      .toString()
                                      .replaceAll("Exception: ", "")),
                                  backgroundColor: Colors.red),
                            );
                          }
                        },
                  child: loading
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Update Password'),
                ),
              ],
            );
          },
        );
      },
    );
  }
  // Widget _drawerItem(IconData ic, String label, {VoidCallback? onTap}) {
  //   return ListTile(
  //     leading: Icon(ic),
  //     title: Text(label),
  //     trailing: const Icon(Icons.chevron_right, size: 20),
  //     onTap: onTap ?? () => Navigator.of(context).pop(),
  //   );
  // }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: Theme.of(context)
              .textTheme
              .labelSmall
              ?.copyWith(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  bool _hasAnyPermission(List<String> perms) {
    for (final p in perms) {
      if (PermissionService.can(p)) {
        return true;
      }
    }
    return false;
  }

  bool _hasAnyHrmsPermission() {
    return _hasAnyPermission([
      'EMPLOYEE_MANAGEMENT',
      'HRMS_MASTERS',
      'ATTENDANCE_ENTRY',
      'ATTENDANCE_APPROVAL',
      'PAYROLL',
      'LEAVE_APPROVAL',
      'BONUS_INCREMENT',
      'HRMS_USERS',
      'LOAN_MANAGEMENT',
      'HRMS_REPORTS',
    ]);
  }

  // ================= KPI =================
  Widget _kpiRow() {
    return Row(
      children: [
        _kpi('Today In', '$todayIn', Icons.input, Colors.green),
        const SizedBox(width: 12),
        _kpi('Today Out', '$todayOut', Icons.output, Colors.orange),
        const SizedBox(width: 12),
        _kpi('Low Stock', '$lowStock', Icons.warning, Colors.red),
        const SizedBox(width: 12),
        _kpi('Stock Value', '₹${stockValue.toStringAsFixed(0)}',
            Icons.currency_rupee, Colors.purple),
      ],
    );
  }

  Widget _kpi(String t, String v, IconData i, Color c) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: c.withOpacity(.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            CircleAvatar(
                backgroundColor: c, child: Icon(i, color: Colors.white)),
            const SizedBox(width: 14),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 6),
                Text(v,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            )
          ],
        ),
      ),
    );
  }

  // ================= ALERT =================
  Widget _lowStockAlert() {
    return _card(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('⚠ Low Stock / Reorder Alert',
              style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            children: lowStockItems
                .map((e) => Chip(
                      label: Text(e),
                      backgroundColor: Colors.red.shade50,
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  // ================= CHARTS =================
  Widget _issueReceiveChart() {
    return SfCartesianChart(
      title: const ChartTitle(text: 'Issue vs Receive (7 Days)'),
      primaryXAxis: const CategoryAxis(),
      legend: const Legend(isVisible: true),
      series: [
        ColumnSeries<_TxnDay, String>(
          name: 'Received',
          dataSource: issueReceive7,
          xValueMapper: (d, _) => d.day,
          yValueMapper: (d, _) => d.received,
        ),
        ColumnSeries<_TxnDay, String>(
          name: 'Issued',
          dataSource: issueReceive7,
          xValueMapper: (d, _) => d.day,
          yValueMapper: (d, _) => d.issued,
        ),
      ],
    );
  }

  Widget _deptIssueChart() {
    return SfCartesianChart(
      title: const ChartTitle(text: 'Department-wise Issue'),
      primaryXAxis: const CategoryAxis(),
      series: [
        BarSeries<_DeptIssue, String>(
          dataSource: deptIssue,
          xValueMapper: (d, _) => d.dept,
          yValueMapper: (d, _) => d.qty,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        ),
      ],
    );
  }

  Widget _damageChart() {
    return SfCartesianChart(
      title: const ChartTitle(text: 'Damage / Wastage (7 Days)'),
      primaryXAxis: const CategoryAxis(),
      series: [
        LineSeries<_DamageDay, String>(
          dataSource: damage7,
          xValueMapper: (d, _) => d.day,
          yValueMapper: (d, _) => d.qty,
          markerSettings: const MarkerSettings(isVisible: true),
        ),
      ],
    );
  }

  Widget _categoryStockChart() {
    return SfCircularChart(
      title: const ChartTitle(text: 'Stock Balance'),
      legend: const Legend(isVisible: true),
      series: [
        DoughnutSeries<_CategoryStock, String>(
          dataSource: categoryStock,
          xValueMapper: (d, _) => d.category,
          yValueMapper: (d, _) => d.percent,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        ),
      ],
    );
  }

  Widget _card(Widget c) => Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(padding: const EdgeInsets.all(12), child: c),
      );
}

// ================= MODELS =================
class _TxnDay {
  final String day;
  final double received;
  final double issued;
  _TxnDay(this.day, this.received, this.issued);
}

class _DeptIssue {
  final String dept;
  final double qty;
  _DeptIssue(this.dept, this.qty);
}

class _DamageDay {
  final String day;
  final double qty;
  _DamageDay(this.day, this.qty);
}

class _CategoryStock {
  final String category;
  final int percent;
  _CategoryStock(this.category, this.percent);
}

class _SupplierPayment {
  final String supplier;
  final double paid;
  final double unpaid;
  _SupplierPayment(this.supplier, this.paid, this.unpaid);
}

class _UnpaidSupplier {
  final String supplier;
  final double amount;
  _UnpaidSupplier(this.supplier, this.amount);
}
