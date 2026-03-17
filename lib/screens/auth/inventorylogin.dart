import 'package:flutter/material.dart';
import 'package:inventory/core/auth/auth_service.dart';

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
  bool _obscure = true;
  final bool _remember = false;

  late final AnimationController _logoCtrl;
  late final Animation<double> _logoAnim;

  final List<String> _roles = [
    'ADMIN',
    'STORE',
    'ACCOUNTS',
  ];

  @override
  void initState() {
    super.initState();
    _logoCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800));
    _logoAnim = CurvedAnimation(parent: _logoCtrl, curve: Curves.elasticOut);
    _logoCtrl.forward();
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

    try {
      final success = await AuthService.login(
        _usernameCtrl.text.trim(),
        _passwordCtrl.text.trim(),
        _role,
      );

      if (!mounted) return;

      if (success) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const UserInventoryDashboard(),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LayoutBuilder(builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        return Center(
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

  // ================= DESKTOP LAYOUT =================
  Widget _desktopLayout() {
    return SizedBox(
      height: 520,
      child: Row(
        children: [
          // LEFT BRAND PANEL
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

          // RIGHT FORM PANEL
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

  // ================= MOBILE / TABLET =================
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

  // ================= LOGIN FORM =================
  Widget _loginForm() {
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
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
          const SizedBox(height: 8),
          Row(
            children: [
              // Checkbox(
              //     value: _remember,
              //     onChanged: (v) => setState(() => _remember = v ?? false)),
              // const Text('Remember this device'),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text('Forgot?'),
              ),
            ],
          ),
          const SizedBox(height: 10),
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
              'Inventory Module v1.0.0',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
