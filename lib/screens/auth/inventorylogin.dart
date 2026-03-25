import 'package:flutter/material.dart';
import 'package:inventory/core/auth/auth_service.dart';
import 'package:inventory/core/config/app_config.dart';
import 'package:inventory/screens/settings/outlet_setup_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../dashboard/invdash.dart';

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

  final List<String> _roles = [
    'ADMIN',
    'STORE',
    'ACCOUNTS',
  ];

  bool _isloading = false;
  String currentVersion = "";

  @override
  void initState() {
    super.initState();
    getVersion();

    if (AppConfig.outlets.isNotEmpty) {
      _selectedOutlet = AppConfig.outlets.first;
    }

    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _logoAnim = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut);
    _logoCtrl.forward();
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
    super.dispose();
  }

  Future<void> _login() async {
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

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const UserInventoryDashboard(),
          ),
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
    } finally {
      if (mounted) {
        _isloading = false;
        setState(() {});
      }
    }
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
              ),
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ScaleTransition(
                  scale: _logoAnim,
                  child: const CircleAvatar(
                    radius: 46,
                    backgroundColor: Colors.white24,
                    child:
                        Icon(Icons.inventory_2, size: 42, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Inventory Management',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Stock • Purchase • Audit',
                  style: TextStyle(color: Colors.white70),
                ),
                const Spacer(),
                const Text(
                  '@PMS PLUS',
                  style: TextStyle(color: Colors.white54),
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
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(Icons.inventory_2,
                  size: 36,
                  color: Theme.of(context).colorScheme.onPrimaryContainer),
            ),
          ),
          const SizedBox(height: 16),
          const Text('Inventory Login',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _loginForm(),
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
          TextFormField(
            controller: _usernameCtrl,
            decoration: const InputDecoration(
              labelText: 'Username / Email',
              prefixIcon: Icon(Icons.person),
            ),
            validator: (v) => v == null || v.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _passwordCtrl,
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
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.login),
              label: const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Text('LOGIN'),
              ),
              onPressed: _login,
            ),
          ),
          const SizedBox(height: 14),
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
}
