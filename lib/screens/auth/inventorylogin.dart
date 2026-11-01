import 'package:flutter/material.dart';
import 'package:inventory/core/auth/auth_service.dart';
import 'package:inventory/core/config/app_config.dart';
import 'package:inventory/core/config/server_check.dart';
import 'package:inventory/screens/settings/outlet_setup_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../controllers/security/password_recovery_controller.dart';
import '../../models/auth/user_roles.dart';
import '../../core/auth/token_storage.dart';
import '../dashboard/invdash.dart';
import '../hrms/hrms_dashboard.dart';

class InventoryLoginScreen extends StatefulWidget {
  const InventoryLoginScreen({super.key});

  @override
  State<InventoryLoginScreen> createState() => _InventoryLoginScreenState();
}

class _InventoryLoginScreenState extends State<InventoryLoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  String _role = 'STORE';
  String? _selectedOutlet;
  bool _obscure = true;

  late final AnimationController _logoCtrl;
  late final Animation<double> _logoAnim;

  final List<String> _roles = UserRoles.all;

  bool _isloading = false;
  String currentVersion = "";
  bool _serverConnected = false;
  bool _checkingServer = true;

  // NEW: Focus nodes for keyboard navigation
  final FocusNode _usernameFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _loginBtnFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    getVersion();
    _refreshServerStatus();
    if (AppConfig.outlets.isNotEmpty) {
      _selectedOutlet = AppConfig.outlets.first;
    }

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _logoAnim = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut);
    _logoCtrl.forward();

    // NEW: Auto-focus the username field when the app starts
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _usernameFocus.requestFocus();
    });
  }

  Future<void> _refreshServerStatus() async {
    if (mounted) setState(() => _checkingServer = true);
    final health = await checkServer();
    if (!mounted) return;
    setState(() {
      _serverConnected = health.isRunning;
      _checkingServer = false;
    });
  }

  Future<void> _showServerSettings() async {
    final urlCtrl = TextEditingController(text: AppConfig.baseUrl);
    final formKey = GlobalKey<FormState>();
    bool saving = false;
    String? status;
    bool connected = _serverConnected;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.dns_rounded, color: Color(0xFF2563EB)),
              SizedBox(width: 10),
              Text('Server & Connectivity'),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Configure the active server endpoint URL for this workstation.',
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: urlCtrl,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'Target Server URL / IP',
                      hintText: 'http://192.168.1.100:3000',
                      prefixIcon: Icon(Icons.link),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      final uri = Uri.tryParse(text);
                      if (uri == null ||
                          !{'http', 'https'}.contains(uri.scheme) ||
                          uri.host.isEmpty) {
                        return 'Enter a valid URL, for example http://192.168.1.100:3000';
                      }
                      return null;
                    },
                  ),
                  if (status != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      status!,
                      style: TextStyle(
                        color: connected
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: saving ? null : () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: saving
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      var url = urlCtrl.text.trim();
                      while (url.endsWith('/')) {
                        url = url.substring(0, url.length - 1);
                      }
                      setDialogState(() {
                        saving = true;
                        status = 'Saving and checking server…';
                      });
                      try {
                        await AppConfig.saveConfig(url, AppConfig.outlets);
                        final health = await checkServer();
                        connected = health.isRunning;
                        setDialogState(() {
                          saving = false;
                          status = connected
                              ? 'Connected successfully.'
                              : 'Saved, but the server is still unreachable. Check the URL and server.';
                        });
                        if (mounted) {
                          setState(() {
                            _serverConnected = connected;
                            _checkingServer = false;
                          });
                        }
                      } catch (error) {
                        setDialogState(() {
                          saving = false;
                          status = 'Could not save server settings: $error';
                          connected = false;
                        });
                      }
                    },
              child: saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save & Reconnect'),
            ),
          ],
        ),
      ),
    );
    urlCtrl.dispose();
    if (mounted) _refreshServerStatus();
  }

  void getVersion() async {
    PackageInfo packageInfo = await PackageInfo.fromPlatform();
    currentVersion = packageInfo.version;
    setState(() {});
  }

  @override
  void dispose() {
    _logoCtrl.dispose();
    _usernameCtrl.dispose();
    _passwordCtrl.dispose();

    // NEW: Dispose focus nodes to prevent memory leaks
    _usernameFocus.dispose();
    _passwordFocus.dispose();
    _loginBtnFocus.dispose();

    super.dispose();
  }

  Future<void> _login() async {
    // NEW: Remove focus from the keyboard to dismiss it on mobile when logging in
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;
    if (_selectedOutlet == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please select an outlet'),
            backgroundColor: Colors.red),
      );
      return;
    }

    try {
      setState(() {
        _isloading = true;
      });
      final result = await AuthService.login(
        _usernameCtrl.text.trim(),
        _passwordCtrl.text.trim(),
        _role,
        _selectedOutlet!,
      );
      if (!mounted) return;

      if (result.success) {
        if (result.licenseStatus == 'WARNING') {
          await _showExpiryWarningDialog(result.daysRemaining);
        }

        if (!mounted) return;
        final perms = await _loadPermissions();
        final hasInventory = _hasAnyInventoryPermission(perms);
        final hasHrms =
            _hasAnyHrmsPermission(perms) || _role == 'HR' || _role == 'ACCOUNTS';

        final destination = UserInventoryDashboard(
          outletCode: _selectedOutlet.toString(),
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => destination),
        );
      } else if (result.licenseStatus == 'EXPIRED') {
        _showExpiredDialog(result.message);
      }
    } catch (e) {
      if (e.toString().toLowerCase().contains("expired")) {
        _showExpiredDialog(e.toString());
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );

      // NEW: Focus back on password if login fails so they can quickly retry
      _passwordFocus.requestFocus();
    } finally {
      if (mounted) {
        _isloading = false;
        setState(() {});
      }
    }
  }

  Future<List<String>> _loadPermissions() async {
    try {
      return await TokenStorage.getPermissions();
    } catch (_) {
      return const [];
    }
  }

  bool _hasAnyInventoryPermission(List<String> perms) {
    const inventoryCodes = {
      'ITEM_REQUEST',
      'PURCHASE_ORDER',
      'APPROVALS',
      'STOCK_IN',
      'STOCK_OUT',
      'RETURN',
      'SUPPLIER_RETURN',
      'DAMAGE',
      'SUPPLIER_PAYMENT',
      'ITEM_MASTER',
      'SUPPLIER_MASTER',
      'STOCK_LOCATION',
      'REPORTS',
      'STOCK_BALANCE',
      'DAMAGE_SUMMARY',
      'STOCK_IN_REPORT',
      'STOCK_OUT_REPORT',
      'CLOSING_REPORT',
      'PURCHASE_REPORT',
      'RETURN_REPORT',
      'REQUEST_REPORT',
      'DAMAGE_REPORT',
      'SUPPLIER_RETURN_REPORT',
      'USER_MANAGEMENT',
      'SETTINGS',
    };
    return perms.any(inventoryCodes.contains);
  }

  bool _hasAnyHrmsPermission(List<String> perms) {
    const hrmsCodes = {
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
    };
    return perms.any(hrmsCodes.contains);
  }

  Future<void> _showExpiryWarningDialog(int daysRemaining) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded,
              color: Colors.orange, size: 48),
          title: const Text('License Expiring Soon'),
          content: Text(
            'Your software license will expire in $daysRemaining days.\n\n'
            'Please renew your subscription to avoid any business interruption.',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Continue to Dashboard'),
            ),
          ],
        );
      },
    );
  }

  void _showExpiredDialog(String message) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: const Icon(Icons.lock_clock, color: Colors.red, size: 48),
          title: const Text('License Expired'),
          content: Text(
            message,
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return _isloading
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(
                      height: 5,
                    ),
                    Text("Verifying....")
                  ],
                ),
              )
            : Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: Card(
                    elevation: 14,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    child: isDesktop ? _desktopLayout() : _mobileLayout(),
                  ),
                ),
              );
      }),
    );
  }

  Widget _desktopLayout() {
    return SizedBox(
      height: 580,
      child: Row(
        children: [
          Container(
            width: 420,
            padding: const EdgeInsets.all(36),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScaleTransition(
                  scale: _logoAnim,
                  child: Container(
                    height: 90,
                    width: 350,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [
                        BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 4))
                      ],
                    ),
                    child: Image.asset(
                      'assets/images/company_logo.png',
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Icon(
                          Icons.inventory_2,
                          size: 42,
                          color: Theme.of(context).primaryColor),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'PMS PLUS',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Inventory & Stock Management',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 16, height: 1.4),
                ),
                const Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Powered by',
                      style: TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Webline Infosoft Pvt. Ltd.',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '© ${DateTime.now().year} All Rights Reserved.',
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 12),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: _loginForm(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _mobileLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          ScaleTransition(
            scale: _logoAnim,
            child: Container(
              height: 80,
              width: 80,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Image.asset(
                'assets/images/company_logo.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.inventory_2,
                    size: 36,
                    color: Theme.of(context).colorScheme.onPrimaryContainer),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text('INVINS POS',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          _loginForm(),
          const SizedBox(height: 32),
          const Text(
            'Powered by Webline Infosoft Pvt. Ltd.',
            style: TextStyle(
                color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _loginForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _checkingServer
                  ? Colors.blue.withOpacity(0.08)
                  : _serverConnected
                      ? Colors.green.withOpacity(0.08)
                      : Colors.red.withOpacity(0.08),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: _checkingServer
                    ? Colors.blue.withOpacity(0.3)
                    : _serverConnected
                        ? Colors.green.withOpacity(0.3)
                        : Colors.red.withOpacity(0.3),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.circle,
                  size: 9,
                  color: _checkingServer
                      ? Colors.blue
                      : _serverConnected
                          ? Colors.green
                          : Colors.red,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    _checkingServer
                        ? 'Checking server…'
                        : _serverConnected
                            ? 'Server • Online'
                            : 'Server • Offline',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: _showServerSettings,
                  icon: const Icon(Icons.tune, size: 16),
                  label: Text(_serverConnected ? 'Server' : 'Change server'),
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _selectedOutlet,
                  decoration: const InputDecoration(
                    labelText: 'Outlet Code',
                    prefixIcon: Icon(Icons.storefront),
                  ),
                  items: AppConfig.outlets
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (v) => setState(() => _selectedOutlet = v),
                  validator: (v) => v == null ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const OutletSetupScreen()),
                  ).then((_) {
                    setState(() {
                      if (AppConfig.outlets.isNotEmpty &&
                          _selectedOutlet == null) {
                        _selectedOutlet = AppConfig.outlets.first;
                      }
                    });
                  });
                },
                icon: const Icon(Icons.add_circle_outline),
                tooltip: 'Add new Outlet',
              )
            ],
          ),
          const SizedBox(height: 14),

          // UPDATED: Added Focus Node, Action Next, and onFieldSubmitted
          TextFormField(
            controller: _usernameCtrl,
            focusNode: _usernameFocus,
            textInputAction: TextInputAction.next,
            onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
            decoration: const InputDecoration(
              labelText: 'Username',
              prefixIcon: Icon(Icons.person),
            ),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),

          const SizedBox(height: 14),

          // UPDATED: Added Focus Node, Action Done, and onFieldSubmitted to trigger Login
          TextFormField(
            controller: _passwordCtrl,
            focusNode: _passwordFocus,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _login(),
            obscureText: _obscure,
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.lock),
              suffixIcon: IconButton(
                icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                onPressed: () => setState(() => _obscure = !_obscure),
              ),
            ),
            validator: (v) =>
                v == null || v.length < 4 ? 'Invalid password' : null,
          ),

          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _role,
            decoration: const InputDecoration(
              labelText: 'Role',
              prefixIcon: Icon(Icons.badge),
            ),
            items: _roles
                .map((r) => DropdownMenuItem(value: r, child: Text(r)))
                .toList(),
            onChanged: (v) => setState(() => _role = v ?? _role),
          ),

          const SizedBox(height: 14),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  if (_selectedOutlet == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please select an Outlet Code first.')),
                    );
                    return;
                  }
                  _showForgotUsernameDialog(context);
                },
                style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                child: const Text('Forgot Username?',
                    style: TextStyle(fontSize: 12)),
              ),
              const Text('|', style: TextStyle(color: Colors.grey)),
              TextButton(
                onPressed: () {
                  if (_selectedOutlet == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Please select an Outlet Code first.')),
                    );
                    return;
                  }
                  _showForgotPasswordDialog(context);
                },
                style: TextButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                child: const Text('Forgot Password?',
                    style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,

            // UPDATED: Connected focus node to the login button
            child: FilledButton.icon(
              focusNode: _loginBtnFocus,
              icon: const Icon(Icons.login),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('LOGIN'),
              ),
              onPressed: _login,
            ),
          ),
          const SizedBox(height: 14),
          const Spacer(),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Inventory Module v$currentVersion',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================================
  // FORGOT USERNAME
  // =====================================================================
  Future<void> _showForgotUsernameDialog(BuildContext context) async {
    final passRecoveryCtrl = PasswordRecoveryController();
    bool isProcessing = false;
    final emailCtrl = TextEditingController();
    final dialogFormKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> submitRecovery() async {
              if (!dialogFormKey.currentState!.validate()) return;
              setDialogState(() => isProcessing = true);

              try {
                final msg = await passRecoveryCtrl.recoverUsername(
                  outletCode: _selectedOutlet!,
                  email: emailCtrl.text.trim(),
                );

                // Validate the response message to ensure it is actually a success
                final lowerMsg = msg.toLowerCase();
                if (lowerMsg.contains('wrong') ||
                    lowerMsg.contains('not found') ||
                    lowerMsg.contains('error') ||
                    lowerMsg.contains('invalid')) {
                  throw Exception(msg);
                }

                if (!context.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(msg), backgroundColor: Colors.green));
              } catch (e) {
                if (!context.mounted) return;

                // Clean the exception prefix for a professional UI presentation
                final cleanError = e.toString().replaceAll('Exception: ', '');
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(cleanError), backgroundColor: Colors.red));
              } finally {
                setDialogState(() => isProcessing = false);
              }
            }

            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.person_search,
                      color: Theme.of(context).primaryColor),
                  const SizedBox(width: 12),
                  const Text('Recover Username'),
                ],
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: dialogFormKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(8)),
                        child: const Text(
                            "Enter the registered email for this outlet. We will email you a list of all active usernames.",
                            style: TextStyle(
                                color: Colors.deepOrange, fontSize: 13)),
                      ),
                      const SizedBox(height: 20),
                      TextFormField(
                        controller: emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) =>
                            isProcessing ? null : submitRecovery(),
                        decoration: const InputDecoration(
                            labelText: 'Registered Email *',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.email_outlined)),
                        validator: (v) =>
                            v == null || v.isEmpty || !v.contains('@')
                                ? 'Enter a valid email'
                                : null,
                      ),
                    ],
                  ),
                ),
              ),
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              actions: [
                TextButton(
                  onPressed:
                      isProcessing ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: isProcessing ? null : submitRecovery,
                  child: isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Text('Send Recovery Email'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // =====================================================================
  // FORGOT PASSWORD DIALOG
  // =====================================================================
  Future<void> _showForgotPasswordDialog(BuildContext context) async {
    final passRecoveryCtrl = PasswordRecoveryController();
    int currentStep = 1;
    bool isProcessing = false;
    String backendMessage = "";
    bool obscureNew = true;
    bool obscureConfirm = true;
    final resetUserCtrl =
        TextEditingController(text: _usernameCtrl.text.trim());
    final otpCtrl = TextEditingController();
    final newPassCtrl = TextEditingController();
    final confirmPassCtrl = TextEditingController();
    final dialogFormKey = GlobalKey<FormState>();

    // Focus nodes for the password reset flow
    final otpFocus = FocusNode();
    final newPassFocus = FocusNode();
    final confirmPassFocus = FocusNode();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> requestOtp({bool isResend = false}) async {
              if (resetUserCtrl.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text("Username required"),
                    backgroundColor: Colors.red));
                return;
              }
              setDialogState(() => isProcessing = true);

              try {
                final msg = await passRecoveryCtrl.requestOtp(
                  outletCode: _selectedOutlet!,
                  username: resetUserCtrl.text.trim(),
                );

                // FIX 2: Safeguard just in case your backend returns an error as a string
                // instead of throwing an actual Exception.
                final lowerMsg = msg.toLowerCase();
                if (lowerMsg.contains('wrong') ||
                    lowerMsg.contains('not found') ||
                    lowerMsg.contains('error')) {
                  throw Exception(msg);
                }

                backendMessage = msg;
                setDialogState(() => currentStep = 2);

                // Auto-focus the OTP field on the next step
                Future.delayed(const Duration(milliseconds: 100), () {
                  otpFocus.requestFocus();
                });

                if (isResend && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('OTP Resent!'),
                      backgroundColor: Colors.blue));
                }
              } catch (e) {
                if (!context.mounted) return;

                // FIX 2: Clean up "Exception: " from the error string so it looks professional
                final cleanError = e.toString().replaceAll('Exception: ', '');
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(cleanError), backgroundColor: Colors.red));
              } finally {
                setDialogState(() => isProcessing = false);
              }
            }

            Future<void> submitReset() async {
              if (!dialogFormKey.currentState!.validate()) return;
              if (newPassCtrl.text != confirmPassCtrl.text) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Passwords do not match!'),
                    backgroundColor: Colors.red));
                return;
              }

              setDialogState(() => isProcessing = true);
              try {
                final msg = await passRecoveryCtrl.resetPassword(
                  outletCode: _selectedOutlet!,
                  username: resetUserCtrl.text.trim(),
                  otp: otpCtrl.text.trim(),
                  newPassword: newPassCtrl.text,
                );

                if (!context.mounted) return;
                Navigator.pop(dialogContext);
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(msg), backgroundColor: Colors.green));
              } catch (e) {
                if (!context.mounted) return;

                final cleanError = e.toString().replaceAll('Exception: ', '');
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(cleanError), backgroundColor: Colors.red));
              } finally {
                setDialogState(() => isProcessing = false);
              }
            }

            return AlertDialog(
              title: Row(
                children: [
                  Icon(Icons.lock_reset, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 12),
                  const Text('Password Recovery'),
                ],
              ),
              content: SizedBox(
                width: 400,
                child: Form(
                  key: dialogFormKey,
                  child: currentStep == 1
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8)),
                              child: const Text(
                                  "Enter your username.\nWe will send a secure OTP to the system administrator's registered email.",
                                  style: TextStyle(
                                      color: Colors.blue, fontSize: 13)),
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              initialValue: _selectedOutlet,
                              readOnly: true,
                              decoration: const InputDecoration(
                                  labelText: 'Outlet Code',
                                  filled: true,
                                  fillColor: Color(0xFFF1F5F9),
                                  border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: resetUserCtrl,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) =>
                                  isProcessing ? null : requestOtp(),
                              decoration: const InputDecoration(
                                  labelText: 'Username *',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.person_outline)),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                  border:
                                      Border.all(color: Colors.green.shade200)),
                              child: Row(
                                children: [
                                  const Icon(Icons.mark_email_read,
                                      color: Colors.green),
                                  const SizedBox(width: 12),
                                  Expanded(
                                      child: Text(backendMessage,
                                          style: const TextStyle(
                                              color: Colors.green,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500))),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),

                            // FIX 1: Show the username they are resetting, and let them go back to change it!
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('User: ${resetUserCtrl.text}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87)),
                                TextButton.icon(
                                  onPressed: isProcessing
                                      ? null
                                      : () =>
                                          setDialogState(() => currentStep = 1),
                                  icon: const Icon(Icons.edit, size: 16),
                                  label: const Text('Change'),
                                  style: TextButton.styleFrom(
                                      visualDensity: VisualDensity.compact),
                                )
                              ],
                            ),
                            const SizedBox(height: 12),

                            TextFormField(
                              focusNode: otpFocus,
                              controller: otpCtrl,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.next,
                              onFieldSubmitted: (_) =>
                                  newPassFocus.requestFocus(),
                              decoration: const InputDecoration(
                                  labelText: '6-Digit OTP *',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.password)),
                              validator: (v) => v == null || v.length < 4
                                  ? 'Enter valid OTP'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              focusNode: newPassFocus,
                              controller: newPassCtrl,
                              obscureText: obscureNew,
                              textInputAction: TextInputAction.next,
                              onFieldSubmitted: (_) =>
                                  confirmPassFocus.requestFocus(),
                              decoration: InputDecoration(
                                labelText: 'New Password *',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(obscureNew
                                      ? Icons.visibility
                                      : Icons.visibility_off),
                                  onPressed: () => setDialogState(
                                      () => obscureNew = !obscureNew),
                                ),
                              ),
                              validator: (v) => v == null || v.length < 8
                                  ? 'Min 8 characters'
                                  : null,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              focusNode: confirmPassFocus,
                              controller: confirmPassCtrl,
                              obscureText: obscureConfirm,
                              textInputAction: TextInputAction.done,
                              onFieldSubmitted: (_) =>
                                  isProcessing ? null : submitReset(),
                              decoration: InputDecoration(
                                labelText: 'Confirm Password *',
                                border: const OutlineInputBorder(),
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  icon: Icon(obscureConfirm
                                      ? Icons.visibility
                                      : Icons.visibility_off),
                                  onPressed: () => setDialogState(
                                      () => obscureConfirm = !obscureConfirm),
                                ),
                              ),
                              validator: (v) =>
                                  v == null || v.isEmpty ? 'Required' : null,
                            ),
                          ],
                        ),
                ),
              ),
              actionsAlignment: MainAxisAlignment.spaceBetween,
              actionsPadding:
                  const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              actions: [
                // FIX 1: The Cancel button is now ALWAYS available so the user is never trapped
                TextButton(
                  onPressed:
                      isProcessing ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),

                // Group the progression buttons on the right side
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (currentStep == 2) ...[
                      TextButton.icon(
                        onPressed: isProcessing
                            ? null
                            : () => requestOtp(isResend: true),
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Resend OTP'),
                      ),
                      const SizedBox(width: 8),
                    ],
                    FilledButton(
                      onPressed: isProcessing
                          ? null
                          : () =>
                              currentStep == 1 ? requestOtp() : submitReset(),
                      child: isProcessing
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  color: Colors.white, strokeWidth: 2))
                          : Text(currentStep == 1
                              ? 'Send Recovery Email'
                              : 'Verify & Reset'),
                    ),
                  ],
                ),
              ],
            );
          },
        );
      },
    ).then((_) {
      otpFocus.dispose();
      newPassFocus.dispose();
      confirmPassFocus.dispose();
    });
  }
}
