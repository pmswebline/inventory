import 'package:flutter/material.dart';

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      appBar: AppBar(title: const Text('Help & Support')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _section('Quick Guides', [
            _helpTile(
              Icons.inventory,
              'Stock In (Receiving)',
              'How to receive items from supplier',
            ),
            _helpTile(
              Icons.upload,
              'Stock Out (Issue)',
              'How to issue items to department',
            ),
            _helpTile(
              Icons.undo,
              'Return Issued Items',
              'How to return wrongly issued items',
            ),
            _helpTile(
              Icons.warning,
              'Damage Entry',
              'How to record damaged items',
            ),
          ]),
          _section('Reports', [
            _helpTile(
              Icons.receipt_long,
              'Stock In / Out Reports',
              'View and filter transaction reports',
            ),
            _helpTile(
              Icons.inventory_2,
              'Stock Balance',
              'Understand current stock and reorder alerts',
            ),
            _helpTile(
              Icons.fact_check,
              'Closing Stock',
              'End of day/month stock summary',
            ),
          ]),
          _section('Troubleshooting', [
            _helpTile(
              Icons.error_outline,
              'Why stock mismatch happens?',
              'Common reasons for mismatch and solution',
            ),
            _helpTile(
              Icons.lock,
              'Permission denied',
              'Why some actions are restricted',
            ),
          ]),
          _section('Contact Support', [
            const ListTile(
              leading: Icon(Icons.phone),
              title: Text('Support Phone'),
              subtitle: Text('+91-XXXXXXXXXX'),
            ),
            const ListTile(
              leading: Icon(Icons.email),
              title: Text('Support Email'),
              subtitle: Text('support@webline.in'),
            ),
            const ListTile(
              leading: Icon(Icons.web),
              title: Text('Knowledge Base'),
              subtitle: Text('docs.webline.in'),
            ),
          ]),
          const SizedBox(height: 20),
          const Center(
            child: Column(
              children: [
                Text('PMS PLUS – Inventory Module',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 6),
                Text('Version 2.2.574'),
                SizedBox(height: 2),
                Text('Build Date: 2025-12-04'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- HELPERS ----------------
  Widget _section(String title, List<Widget> children) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Divider(),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _helpTile(IconData icon, String title, String subtitle) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {},
    );
  }
}
