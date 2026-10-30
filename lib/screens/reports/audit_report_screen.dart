import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';
import '../../core/auth/token_storage.dart';
import '../../widgets/scrollable_data_table.dart';

class AuditReportScreen extends StatefulWidget {
  const AuditReportScreen({super.key});

  @override
  State<AuditReportScreen> createState() => _AuditReportScreenState();
}

class _AuditReportScreenState extends State<AuditReportScreen> {
  final _searchCtrl = TextEditingController();
  List<Map<String, dynamic>> _logs = [];
  bool _loading = true;
  bool _isAdmin = false;
  String? _error;

  List<Map<String, dynamic>> get _filteredLogs {
    final query = _searchCtrl.text.trim().toLowerCase();
    if (query.isEmpty) return _logs;
    return _logs.where((log) {
      final user = log['user'] as Map<String, dynamic>?;
      final haystack = [
        log['module'],
        log['action'],
        log['table_name'],
        log['record_id'],
        user?['full_name'],
        user?['username'],
        _details(log),
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final role = await TokenStorage.getRole();
      _isAdmin = (role ?? '').toUpperCase() == 'ADMIN';
      if (!_isAdmin) {
        setState(() => _loading = false);
        return;
      }

      final response = await ApiClient.get(ApiEndpoints.auditReport);
      _logs = (response['data'] as List? ?? [])
          .map((entry) => Map<String, dynamic>.from(entry as Map))
          .toList();
      if (!mounted) return;
      setState(() => _loading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  String _userName(Map<String, dynamic> log) {
    final user = log['user'] as Map<String, dynamic>?;
    final fullName = user?['full_name']?.toString().trim() ?? '';
    final username = user?['username']?.toString().trim() ?? '';
    if (fullName.isNotEmpty && username.isNotEmpty) {
      return '$fullName ($username)';
    }
    if (fullName.isNotEmpty) return fullName;
    if (username.isNotEmpty) return username;
    return log['user_id']?.toString() ?? '';
  }

  String _details(Map<String, dynamic> log) {
    final data = log['new_data'] ?? log['old_data'];
    if (data == null) return '';
    if (data is String) return data;
    try {
      return const JsonEncoder.withIndent('  ').convert(data);
    } catch (_) {
      return data.toString();
    }
  }

  String _dateTime(Map<String, dynamic> log) {
    final date = DateTime.tryParse(log['created_at']?.toString() ?? '');
    return date == null
        ? ''
        : DateFormat('dd-MMM-yyyy HH:mm').format(date.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final logs = _filteredLogs;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Report'),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Export PDF',
            onPressed: _loading || !_isAdmin || logs.isEmpty ? null : _exportPdf,
            icon: const Icon(Icons.picture_as_pdf),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 360,
                child: TextField(
                  controller: _searchCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Search audit entries',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(child: _body(logs)),
          ],
        ),
      ),
    );
  }

  Widget _body(List<Map<String, dynamic>> logs) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (!_isAdmin) return const Center(child: Text('Admin access required.'));
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Could not load audit report: $_error'),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    if (logs.isEmpty) return const Center(child: Text('No audit entries found.'));

    return ScrollableDataTable(
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        columns: const [
          DataColumn(label: Text('Date / Time')),
          DataColumn(label: Text('User')),
          DataColumn(label: Text('Module')),
          DataColumn(label: Text('Action')),
          DataColumn(label: Text('Table')),
          DataColumn(label: Text('Record ID')),
          DataColumn(label: Text('Details')),
        ],
        rows: logs.map((log) {
          final details = _details(log);
          return DataRow(cells: [
            DataCell(Text(_dateTime(log))),
            DataCell(Text(_userName(log))),
            DataCell(Text(log['module']?.toString() ?? '')),
            DataCell(Text(log['action']?.toString() ?? '')),
            DataCell(Text(log['table_name']?.toString() ?? '')),
            DataCell(Text(log['record_id']?.toString() ?? '')),
            DataCell(
              SizedBox(
                width: 360,
                child: SelectableText(details, maxLines: 3),
              ),
            ),
          ]);
        }).toList(),
      ),
    );
  }

  Future<void> _exportPdf() async {
    final logs = _filteredLogs;
    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        header: (_) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Audit Report',
              style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
            pw.Text('Generated: ${DateFormat('dd-MMM-yyyy HH:mm').format(DateTime.now())}'),
          ],
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text('Page ${context.pageNumber} of ${context.pagesCount}'),
        ),
        build: (_) => [
          pw.SizedBox(height: 16),
          pw.Table.fromTextArray(
            headers: const [
              'Date / Time', 'User', 'Module', 'Action', 'Table', 'Record ID',
              'Details',
            ],
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.blueGrey700),
            headerStyle: pw.TextStyle(
              color: PdfColors.white,
              fontWeight: pw.FontWeight.bold,
              fontSize: 8,
            ),
            cellStyle: const pw.TextStyle(fontSize: 7),
            data: logs.map((log) {
              return [
                _dateTime(log),
                _userName(log),
                log['module']?.toString() ?? '',
                log['action']?.toString() ?? '',
                log['table_name']?.toString() ?? '',
                log['record_id']?.toString() ?? '',
                _details(log),
              ];
            }).toList(),
          ),
        ],
      ),
    );
    await Printing.layoutPdf(onLayout: (_) async => pdf.save());
  }
}
