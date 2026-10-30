import 'package:flutter/material.dart';

import '../../controllers/hrms/hrms_controller.dart';
import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';

enum HrmsSection { dashboard, employees, masters, attendance, payroll }

class HrmsDashboardScreen extends StatefulWidget {
  final HrmsSection initialSection;

  const HrmsDashboardScreen({
    super.key,
    this.initialSection = HrmsSection.dashboard,
  });

  @override
  State<HrmsDashboardScreen> createState() => _HrmsDashboardScreenState();
}

class _HrmsDashboardScreenState extends State<HrmsDashboardScreen> {
  final HrmsController controller = HrmsController();
  int selectedMonth = DateTime.now().month;
  int selectedYear = DateTime.now().year;
  late HrmsSection selectedSection;

  @override
  void initState() {
    super.initState();
    selectedSection = widget.initialSection;
    controller.loadAll();
    controller.previewPayroll(selectedMonth, selectedYear);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: const Color(0xFFF6F7F9),
          appBar: AppBar(
            title: Text(_sectionTitle(selectedSection)),
            actions: [
              IconButton(
                onPressed: controller.loadAll,
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh HRMS',
              ),
            ],
          ),
          body: controller.loading
              ? const Center(child: CircularProgressIndicator())
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  child: _sectionBody(
                    key: ValueKey(selectedSection),
                    section: selectedSection,
                  ),
                ),
        );
      },
    );
  }

  String _sectionTitle(HrmsSection section) {
    switch (section) {
      case HrmsSection.dashboard:
        return 'HRMS Dashboard';
      case HrmsSection.employees:
        return 'Employee Master';
      case HrmsSection.masters:
        return 'Masters';
      case HrmsSection.attendance:
        return 'Attendance';
      case HrmsSection.payroll:
        return 'Payroll';
    }
  }

  Widget _sectionBody({required HrmsSection section, Key? key}) {
    switch (section) {
      case HrmsSection.dashboard:
        return KeyedSubtree(key: key, child: _dashboardSection());
      case HrmsSection.employees:
        return KeyedSubtree(key: key, child: _employeesTab());
      case HrmsSection.masters:
        return KeyedSubtree(key: key, child: _mastersTab());
      case HrmsSection.attendance:
        return KeyedSubtree(key: key, child: _attendanceTab());
      case HrmsSection.payroll:
        return KeyedSubtree(key: key, child: _payrollTab());
    }
  }

  Widget _summaryCard(String title, dynamic value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: color.withOpacity(0.08),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              Text('$value',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ],
          )
        ],
      ),
    );
  }

  Widget _dashboardSection() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: _summaryCard(
                    'Employees',
                    controller.summary['employees'] ?? 0,
                    Icons.badge,
                    Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryCard(
                    'Attendance',
                    controller.summary['attendance'] ?? 0,
                    Icons.event_note,
                    Colors.teal,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryCard(
                    'Leaves',
                    controller.summary['leaveRequests'] ?? 0,
                    Icons.event_busy,
                    Colors.orange,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _summaryCard(
                    'Payroll',
                    controller.summary['payrollRuns'] ?? 0,
                    Icons.payments,
                    Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _statusChip(
                        'Master Ready',
                        controller.leaveTypes.isNotEmpty &&
                                controller.shifts.isNotEmpty &&
                                controller.salaryGrades.isNotEmpty
                            ? 'Ready'
                            : 'Setup pending',
                        controller.leaveTypes.isNotEmpty &&
                                controller.shifts.isNotEmpty &&
                                controller.salaryGrades.isNotEmpty
                            ? Colors.green
                            : Colors.orange,
                      ),
                    ),
                    Expanded(
                      child: _statusChip(
                        'Attendance Month',
                        '$selectedMonth/$selectedYear',
                        Colors.blue,
                      ),
                    ),
                    Expanded(
                      child: _statusChip(
                        'Payroll Preview',
                        '${controller.payrollPreview.length} rows',
                        Colors.teal,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Month Analytics',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _statusChip(
                          'Present',
                          controller.attendance
                              .where((a) => '${a['status']}' == 'P')
                              .length.toString(),
                          Colors.green,
                        ),
                        _statusChip(
                          'Absent',
                          controller.attendance
                              .where((a) => '${a['status']}' == 'A')
                              .length.toString(),
                          Colors.red,
                        ),
                        _statusChip(
                          'Paid Leave',
                          controller.attendance
                              .where((a) => '${a['status']}' == 'L')
                              .length.toString(),
                          Colors.teal,
                        ),
                        _statusChip(
                          'Unpaid Leave',
                          controller.attendance
                              .where((a) => '${a['status']}' == 'UL')
                              .length.toString(),
                          Colors.orange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusChip(String label, String value, Color color) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _employeesTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  'Employees',
                  controller.summary['employees'] ?? 0,
                  Icons.badge,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Present',
                  controller.attendance
                      .where((a) => '${a['status']}' == 'P')
                      .length,
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Absent',
                  controller.attendance
                      .where((a) => '${a['status']}' == 'A')
                      .length,
                  Icons.cancel,
                  Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Payroll Runs',
                  controller.summary['payrollRuns'] ?? 0,
                  Icons.payments,
                  Colors.purple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _summaryCard(
                  'Paid Leave',
                  controller.attendance
                      .where((a) => '${a['status']}' == 'L')
                      .length,
                  Icons.beenhere,
                  Colors.teal,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Unpaid Leave',
                  controller.attendance
                      .where((a) => '${a['status']}' == 'UL')
                      .length,
                  Icons.do_not_disturb_on,
                  Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Half Day',
                  controller.attendance
                      .where((a) => '${a['status']}' == 'HD')
                      .length,
                  Icons.hourglass_bottom,
                  Colors.deepPurple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryCard(
                  'Holiday',
                  controller.attendance
                      .where((a) => '${a['status']}' == 'H')
                      .length,
                  Icons.celebration,
                  Colors.amber,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              FilledButton.icon(
                onPressed: _openEmployeeDialog,
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text('Add Employee'),
              ),
              const SizedBox(width: 12),
              Text(
                'Manage employee creation, updates, loans, and termination here.',
                style: TextStyle(color: Colors.grey.shade700),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: _employeesTable(),
          ),
        ],
      ),
    );
  }

  Widget _employeesTable() {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          columns: const [
            DataColumn(label: Text('Code')),
            DataColumn(label: Text('Name')),
            DataColumn(label: Text('Father')),
            DataColumn(label: Text('Designation')),
            DataColumn(label: Text('Phone')),
            DataColumn(label: Text('Employee Status')),
            DataColumn(label: Text('Salary')),
            DataColumn(label: Text('Action')),
          ],
          rows: controller.employees.map((e) {
            final employeeStatus = '${e['status'] ?? 'ACTIVE'}';
            return DataRow(
              cells: [
                DataCell(Text('${e['employee_code'] ?? ''}')),
                DataCell(Text('${e['employee_name'] ?? ''}')),
                DataCell(Text('${e['father_name'] ?? ''}')),
                DataCell(Text('${e['designation'] ?? ''}')),
                DataCell(Text('${e['phone'] ?? ''}')),
                DataCell(
                  Chip(
                    label: Text(employeeStatus),
                    backgroundColor: _statusColor(employeeStatus).withOpacity(0.15),
                  ),
                ),
                DataCell(Text('${e['salary_amount'] ?? 0}')),
                DataCell(Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _openEmployeeDialog(existing: e),
                    ),
                    IconButton(
                      icon: const Icon(Icons.block, color: Colors.red),
                      tooltip: 'Terminate Employee',
                      onPressed: employeeStatus == 'TERMINATED'
                          ? null
                          : () async {
                              final confirm = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  title: const Text('Terminate Employee'),
                                  content: Text(
                                    'Terminate ${e['employee_name'] ?? 'this employee'}?',
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(ctx, false),
                                      child: const Text('Cancel'),
                                    ),
                                    FilledButton(
                                      onPressed: () => Navigator.pop(ctx, true),
                                      child: const Text('Terminate'),
                                    ),
                                  ],
                                ),
                              );
                              if (confirm == true) {
                                await controller.terminateEmployee(e['id']);
                              }
                            },
                    ),
                    IconButton(
                      icon: const Icon(Icons.payment),
                      tooltip: 'Assign Loan',
                      onPressed: () => _openLoanDialog(e),
                    ),
                  ],
                )),
              ],
            );
          }).toList(),
        ),
      )),
    );
  }

  Widget _mastersTab() {
    return DefaultTabController(
      length: 7,
      child: Column(
        children: [
          const TabBar(
            isScrollable: true,
            tabs: [
              Tab(text: 'Leave'),
              Tab(text: 'Shift'),
              Tab(text: 'Grades'),
              Tab(text: 'Components'),
              Tab(text: 'Departments'),
              Tab(text: 'Designations'),
              Tab(text: 'Holiday'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _crudMasterSection(
                  title: 'Leave Master',
                  addLabel: 'Create Leave',
                  onAdd: _openLeaveDialog,
                  headers: const ['Code', 'Name', 'Type', 'Quota'],
                  rows: controller.leaveTypes,
                  cells: (e) => [
                    '${e['leave_code'] ?? ''}',
                    '${e['leave_name'] ?? ''}',
                    e['is_paid'] == true ? 'Paid' : 'Unpaid',
                    '${e['quota_days'] ?? 0}',
                  ],
                  onEdit: (e) => _openLeaveDialog(existing: e),
                  onDelete: (e) => controller.deleteLeaveType(e['id']),
                ),
                _crudMasterSection(
                  title: 'Shift Master',
                  addLabel: 'Create Shift',
                  onAdd: _openShiftDialog,
                  headers: const ['Code', 'Name', 'Timing', 'Required Hours'],
                  rows: controller.shifts,
                  cells: (e) => [
                    '${e['shift_code'] ?? ''}',
                    '${e['shift_name'] ?? ''}',
                    '${e['start_time'] ?? ''} - ${e['end_time'] ?? ''}',
                    '${e['required_hours'] ?? 0}',
                  ],
                  onEdit: (e) => _openShiftDialog(existing: e),
                  onDelete: (e) => controller.deleteShift(e['id']),
                ),
                _crudMasterSection(
                  title: 'Salary Grades',
                  addLabel: 'Create Grade',
                  onAdd: _openGradeDialog,
                  headers: const ['Code', 'Name', 'Basic', 'Components'],
                  rows: controller.salaryGrades,
                  cells: (e) => [
                    '${e['grade_code'] ?? ''}',
                    '${e['grade_name'] ?? ''}',
                    '${e['basic_salary'] ?? 0}',
                    '${(e['component_ids'] as List?)?.length ?? 0}',
                  ],
                  onEdit: (e) => _openGradeDialog(existing: e),
                  onDelete: (e) => controller.deleteSalaryGrade(e['id']),
                ),
                _crudMasterSection(
                  title: 'Salary Components',
                  addLabel: 'Create Component',
                  onAdd: _openComponentDialog,
                  headers: const ['Code', 'Name', 'Type', 'Calc'],
                  rows: controller.salaryComponents,
                  cells: (e) => [
                    '${e['component_code'] ?? ''}',
                    '${e['component_name'] ?? ''}',
                    '${e['component_type'] ?? ''}',
                    '${e['calculation_type'] ?? 'AMOUNT'} ${e['amount'] ?? 0}',
                  ],
                  onEdit: (e) => _openComponentDialog(existing: e),
                  onDelete: (e) => controller.deleteSalaryComponent(e['id']),
                ),
                _crudMasterSection(
                  title: 'Departments',
                  addLabel: 'Create Department',
                  onAdd: _openDepartmentDialog,
                  headers: const ['Code', 'Name'],
                  rows: controller.departments,
                  cells: (e) => [
                    '${e['department_code'] ?? ''}',
                    '${e['department_name'] ?? ''}',
                  ],
                  onEdit: (e) => _openDepartmentDialog(existing: e),
                  onDelete: (e) => controller.deleteDepartment(e['id']),
                ),
                _crudMasterSection(
                  title: 'Designations',
                  addLabel: 'Create Designation',
                  onAdd: _openDesignationDialog,
                  headers: const ['Code', 'Name'],
                  rows: controller.designations,
                  cells: (e) => [
                    '${e['designation_code'] ?? ''}',
                    '${e['designation_name'] ?? ''}',
                  ],
                  onEdit: (e) => _openDesignationDialog(existing: e),
                  onDelete: (e) => controller.deleteDesignation(e['id']),
                ),
                _crudMasterSection(
                  title: 'Holidays',
                  addLabel: 'Create Holiday',
                  onAdd: _openHolidayDialog,
                  headers: const ['Date', 'Name', 'Applies To', 'Type'],
                  rows: controller.holidays,
                  cells: (e) => [
                    '${e['holiday_date'] ?? ''}',
                    '${e['holiday_name'] ?? ''}',
                    '${e['applies_to'] ?? 'ALL'}',
                    e['is_paid'] == true ? 'Paid' : 'Unpaid',
                  ],
                  onEdit: (e) => _openHolidayDialog(existing: e),
                  onDelete: (e) => controller.deleteHoliday(e['id']),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _crudMasterSection({
    required String title,
    required String addLabel,
    required VoidCallback onAdd,
    required List<String> headers,
    required List<Map<String, dynamic>> rows,
    required List<String> Function(Map<String, dynamic>) cells,
    required Future<void> Function(Map<String, dynamic>) onEdit,
    required Future<void> Function(Map<String, dynamic>) onDelete,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              FilledButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: Text(addLabel),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: [
                    ...headers.map((h) => DataColumn(label: Text(h))),
                    const DataColumn(label: Text('Actions')),
                  ],
                  rows: rows.map((row) {
                    final values = cells(row);
                    return DataRow(
                      cells: [
                        ...values.map((cell) => DataCell(Text(cell))),
                        DataCell(Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              tooltip: 'Edit',
                              onPressed: () => onEdit(row),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              tooltip: 'Delete',
                              onPressed: () => onDelete(row),
                            ),
                          ],
                        )),
                      ],
                    );
                  }).toList(),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _attendanceTab() {
    final days = _daysInMonth(selectedYear, selectedMonth);
    final employees = controller.employees;

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                DropdownButton<int>(
                  value: selectedMonth,
                  items: List.generate(
                    12,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(_monthName(i + 1)),
                    ),
                  ),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => selectedMonth = v);
                    controller.loadAttendance(month: selectedMonth, year: selectedYear);
                    controller.previewPayroll(selectedMonth, selectedYear);
                  },
                ),
                const SizedBox(width: 12),
                DropdownButton<int>(
                  value: selectedYear,
                  items: List.generate(
                    5,
                    (i) => DropdownMenuItem(
                      value: DateTime.now().year - 2 + i,
                      child: Text('${DateTime.now().year - 2 + i}'),
                    ),
                  ),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => selectedYear = v);
                    controller.loadAttendance(month: selectedMonth, year: selectedYear);
                    controller.previewPayroll(selectedMonth, selectedYear);
                  },
                ),
                const Spacer(),
                const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Entry'),
                    Tab(text: 'Logs'),
                    Tab(text: 'Leave Approval'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _attendanceGrid(employees, days),
                _attendanceLogs(),
                _leaveApprovalTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _attendanceGrid(List<Map<String, dynamic>> employees, List<int> days) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SingleChildScrollView(
            child: DataTable(
              columns: [
                const DataColumn(label: Text('Employee')),
                ...days.map((day) => DataColumn(label: Text('$day'))),
              ],
              rows: employees.map((employee) {
                final empId = employee['id'];
                final monthPrefix =
                    '$selectedYear-${selectedMonth.toString().padLeft(2, '0')}';
                final monthRecords = controller.attendance
                    .where((a) =>
                        '${a['employee_id']}' == '$empId' &&
                        '${a['attendance_date']}'.startsWith(monthPrefix))
                    .toList();
                return DataRow(
                  cells: [
                    DataCell(Text('${employee['employee_name'] ?? ''}')),
                ...List.generate(days.length, (dayIndex) {
                      final date =
                          '$selectedYear-${selectedMonth.toString().padLeft(2, '0')}-${(dayIndex + 1).toString().padLeft(2, '0')}';
                      final record = monthRecords.firstWhere(
                        (r) => '${r['attendance_date']}' == date,
                        orElse: () => <String, dynamic>{},
                      );
                      final isHoliday = controller.holidays.any(
                        (h) => '${h['holiday_date']}' == date,
                      );
                      final isPast = DateTime.tryParse(date)?.isBefore(DateTime.now()) ?? false;
                      final cellRecord = record.isEmpty && isHoliday
                          ? <String, dynamic>{'status': 'H'}
                          : record;
                      final label = record.isNotEmpty
                          ? '${record['status'] ?? '-'}'
                          : isHoliday
                              ? 'H'
                              : isPast
                                  ? 'A'
                                  : '-';
                      return DataCell(
                        InkWell(
                          onTap: () => _openAttendanceDialog(employee, date, cellRecord),
                          child: Container(
                            width: 42,
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _statusColor(label).withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(label),
                          ),
                        ),
                      );
                    })
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _attendanceLogs() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Date')),
              DataColumn(label: Text('Employee ID')),
              DataColumn(label: Text('Action')),
              DataColumn(label: Text('Payload')),
            ],
            rows: controller.attendanceLogs.map((log) {
              return DataRow(
                cells: [
                  DataCell(Text('${log['attendance_date'] ?? ''}')),
                  DataCell(Text('${log['employee_id'] ?? ''}')),
                  DataCell(Text('${log['action_type'] ?? ''}')),
                  DataCell(SizedBox(
                    width: 320,
                    child: Text(
                      '${log['payload'] ?? {}}',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )),
                ],
              );
            }).toList(),
          ),
        )),
      ),
    );
  }

  Widget _leaveApprovalTab() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _openLeaveRequestDialog,
              icon: const Icon(Icons.playlist_add),
              label: const Text('Bulk Leave / Request'),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Employee')),
                    DataColumn(label: Text('From')),
                    DataColumn(label: Text('To')),
                    DataColumn(label: Text('Type')),
                    DataColumn(label: Text('Days')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Action')),
                  ],
                  rows: controller.leaveRequests.map((leave) {
                    final employee = controller.employees.firstWhere(
                        (e) => '${e['id']}' == '${leave['employee_id']}',
                        orElse: () => <String, dynamic>{});
                    return DataRow(
                      cells: [
                        DataCell(Text('${employee['employee_name'] ?? leave['employee_id']}')),
                        DataCell(Text('${leave['from_date'] ?? ''}')),
                        DataCell(Text('${leave['to_date'] ?? ''}')),
                        DataCell(Text('${leave['leave_type_id'] ?? ''}')),
                        DataCell(Text('${leave['total_days'] ?? 0}')),
                        DataCell(Text('${leave['status'] ?? ''}')),
                        DataCell(Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.check_circle, color: Colors.green),
                              onPressed: () => controller.approveLeave(
                                leave['id'],
                                approve: true,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.cancel, color: Colors.red),
                              onPressed: () => controller.approveLeave(
                                leave['id'],
                                approve: false,
                              ),
                            ),
                          ],
                        )),
                      ],
                    );
                  }).toList(),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _payrollTab() {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                DropdownButton<int>(
                  value: selectedMonth,
                  items: List.generate(
                    12,
                    (i) => DropdownMenuItem(
                      value: i + 1,
                      child: Text(_monthName(i + 1)),
                    ),
                  ),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => selectedMonth = v);
                    controller.previewPayroll(selectedMonth, selectedYear);
                  },
                ),
                const SizedBox(width: 12),
                DropdownButton<int>(
                  value: selectedYear,
                  items: List.generate(
                    5,
                    (i) => DropdownMenuItem(
                      value: DateTime.now().year - 2 + i,
                      child: Text('${DateTime.now().year - 2 + i}'),
                    ),
                  ),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() => selectedYear = v);
                    controller.previewPayroll(selectedMonth, selectedYear);
                  },
                ),
                const Spacer(),
                const TabBar(
                  isScrollable: true,
                  tabs: [
                    Tab(text: 'Payroll Entry'),
                    Tab(text: 'Bonus'),
                    Tab(text: 'Increment'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _payrollPreview(),
                _bonusTab('BONUS'),
                _bonusTab('INCREMENT'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _payrollPreview() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: _summaryCard('Run Count', controller.payrollRuns.length, Icons.receipt_long, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _summaryCard('Preview Rows', controller.payrollPreview.length, Icons.table_chart, Colors.green)),
              const SizedBox(width: 12),
              Expanded(child: _summaryCard('Leaves', controller.leaveRequests.length, Icons.event_busy, Colors.orange)),
            ],
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: _createPayrollRun,
              icon: const Icon(Icons.payments),
              label: const Text('Create Payroll Run'),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Employee')),
                    DataColumn(label: Text('Basic')),
                    DataColumn(label: Text('Present')),
                    DataColumn(label: Text('Absent')),
                    DataColumn(label: Text('Paid Leave')),
                    DataColumn(label: Text('Unpaid Leave')),
                    DataColumn(label: Text('OT Mins')),
                    DataColumn(label: Text('Less Mins')),
                    DataColumn(label: Text('Gross')),
                    DataColumn(label: Text('Net')),
                  ],
                  rows: controller.payrollPreview.map((row) {
                    return DataRow(
                      cells: [
                        DataCell(Text('${row['employee_name'] ?? ''}')),
                        DataCell(Text('${row['basic_salary'] ?? 0}')),
                        DataCell(Text('${row['present_count'] ?? 0}')),
                        DataCell(Text('${row['absent_count'] ?? 0}')),
                        DataCell(Text('${row['paid_leave_count'] ?? 0}')),
                        DataCell(Text('${row['unpaid_leave_count'] ?? 0}')),
                        DataCell(Text('${row['overtime_minutes'] ?? 0}')),
                        DataCell(Text('${row['less_minutes'] ?? 0}')),
                        DataCell(Text('${row['gross_salary'] ?? 0}')),
                        DataCell(Text('${row['net_salary'] ?? 0}')),
                      ],
                    );
                  }).toList(),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bonusTab(String type) {
    final title = type == 'BONUS' ? 'Bonus Assign' : 'Increment Approval';
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: FilledButton.icon(
              onPressed: () => _openBonusDialog(type),
              icon: const Icon(Icons.add),
              label: Text(type == 'BONUS' ? 'Assign Bonus' : 'Create Increment'),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: Card(
              child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Type')),
                    DataColumn(label: Text('Employee / Grade')),
                    DataColumn(label: Text('Amount')),
                    DataColumn(label: Text('Percent')),
                    DataColumn(label: Text('Status')),
                  ],
                  rows: controller.payrollRuns.map((run) {
                    return DataRow(
                      cells: [
                        DataCell(Text(title)),
                        const DataCell(Text('-')),
                        const DataCell(Text('-')),
                        const DataCell(Text('-')),
                        DataCell(Text('${run['status'] ?? ''}')),
                      ],
                    );
                  }).toList(),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openEmployeeDialog({Map<String, dynamic>? existing}) async {
    final pageCtrl = PageController();
    final formKey = GlobalKey<FormState>();

    final code = TextEditingController(text: '${existing?['employee_code'] ?? controller.nextCodes['employee_code'] ?? ''}');
    final name = TextEditingController(text: '${existing?['employee_name'] ?? ''}');
    final father = TextEditingController(text: '${existing?['father_name'] ?? ''}');
    final dob = TextEditingController(text: '${existing?['dob'] ?? ''}');
    final phone = TextEditingController(text: '${existing?['phone'] ?? ''}');
    final email = TextEditingController(text: '${existing?['email'] ?? ''}');
    final joinDate = TextEditingController(text: '${existing?['join_date'] ?? ''}');
    final city = TextEditingController(text: '${existing?['city'] ?? ''}');
    final stateCtrl = TextEditingController(text: '${existing?['state'] ?? ''}');
    final pincode = TextEditingController(text: '${existing?['pincode'] ?? ''}');
    final bankName = TextEditingController(text: '${existing?['bank_name'] ?? ''}');
    final ifsc = TextEditingController(text: '${existing?['ifsc'] ?? ''}');
    final bankAccount = TextEditingController(text: '${existing?['bank_account'] ?? ''}');
    final epfNo = TextEditingController(text: '${existing?['epf_no'] ?? ''}');
    final panNo = TextEditingController(text: '${existing?['pan_no'] ?? ''}');
    final aadharNo = TextEditingController(text: '${existing?['aadhar_no'] ?? ''}');
    final salary = TextEditingController(text: '${existing?['salary_amount'] ?? ''}');
    final loanLimit = TextEditingController(text: '${existing?['loan_limit'] ?? ''}');
    final address = TextEditingController(text: '${existing?['address'] ?? ''}');
    int? salaryGradeId = existing?['salary_grade_id'];
    int? shiftId = existing?['shift_id'];
    int? leavePolicyId = existing?['leave_policy_id'];
    int? designationId = existing?['designation_id'];
    int? departmentId = existing?['department_id'];
    String status = '${existing?['status'] ?? 'ACTIVE'}';
    bool saving = false;
    int step = 0;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            Future<void> next() async {
              if (step == 2) {
                if (!formKey.currentState!.validate()) return;
                setDialogState(() => saving = true);
                try {
                  await controller.saveEmployee({
                    if (existing?['id'] != null) 'id': existing!['id'],
                    'employee_code': code.text.trim(),
                    'employee_name': name.text.trim(),
                    'father_name': father.text.trim(),
                    'dob': dob.text.trim(),
                    'phone': phone.text.trim(),
                    'email': email.text.trim(),
                    'join_date': joinDate.text.trim(),
                    'designation_id': designationId,
                    'department_id': departmentId,
                    'designation': _designationName(designationId),
                    'department': _departmentName(departmentId),
                    'city': city.text.trim(),
                    'state': stateCtrl.text.trim(),
                    'pincode': pincode.text.trim(),
                    'bank_name': bankName.text.trim(),
                    'ifsc': ifsc.text.trim(),
                    'bank_account': bankAccount.text.trim(),
                    'epf_no': epfNo.text.trim(),
                    'pan_no': panNo.text.trim(),
                    'aadhar_no': aadharNo.text.trim(),
                    'salary_grade_id': salaryGradeId,
                    'shift_id': shiftId,
                    'leave_policy_id': leavePolicyId,
                    'salary_amount': double.tryParse(salary.text) ?? 0,
                    'loan_limit': double.tryParse(loanLimit.text) ?? 0,
                    'address': address.text.trim(),
                    'status': status,
                  });
                  if (ctx.mounted) Navigator.pop(ctx);
                } finally {
                  setDialogState(() => saving = false);
                }
                return;
              }
              setDialogState(() => step += 1);
              pageCtrl.nextPage(duration: const Duration(milliseconds: 240), curve: Curves.easeOut);
            }

            return AlertDialog(
              title: Text(existing == null ? 'Register Employee' : 'Edit Employee'),
              content: SizedBox(
                width: 760,
                height: 560,
                child: Form(
                  key: formKey,
                  child: Column(
                    children: [
                      Expanded(
                        child: PageView(
                          controller: pageCtrl,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            _employeePersonalTab(code, name, father, dob, phone, email, joinDate, city, stateCtrl, pincode, bankName, ifsc, bankAccount, epfNo, panNo, aadharNo),
                            _employeeEmploymentTab(
                              designationId,
                              departmentId,
                              salary,
                              salaryGradeId,
                              shiftId,
                              leavePolicyId,
                              (v) => setDialogState(() => designationId = v),
                              (v) => setDialogState(() => departmentId = v),
                              (v) => setDialogState(() => salaryGradeId = v),
                              (v) => setDialogState(() => shiftId = v),
                              (v) => setDialogState(() => leavePolicyId = v),
                              status,
                              (v) => setDialogState(() => status = v),
                            ),
                            _employeeLoanTab(loanLimit, address),
                          ],
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: saving ? null : () => Navigator.pop(ctx),
                            child: const Text('Cancel'),
                          ),
                          Row(
                            children: [
                              if (step > 0)
                                TextButton(
                                  onPressed: saving
                                      ? null
                                      : () {
                                          setDialogState(() => step -= 1);
                                          pageCtrl.previousPage(
                                            duration: const Duration(milliseconds: 240),
                                            curve: Curves.easeOut,
                                          );
                                        },
                                  child: const Text('Back'),
                                ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: saving ? null : next,
                                child: Text(step == 2 ? 'Save' : 'Next'),
                              ),
                            ],
                          )
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _employeePersonalTab(
    TextEditingController code,
    TextEditingController name,
    TextEditingController father,
    TextEditingController dob,
    TextEditingController phone,
    TextEditingController email,
    TextEditingController joinDate,
    TextEditingController city,
    TextEditingController stateCtrl,
    TextEditingController pincode,
    TextEditingController bankName,
    TextEditingController ifsc,
    TextEditingController bankAccount,
    TextEditingController epfNo,
    TextEditingController panNo,
    TextEditingController aadharNo,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _field(code, 'Employee ID'),
          _field(name, 'Name'),
          _field(father, 'Father Name'),
          Row(
            children: [
              Expanded(child: _dateField(dob, 'DOB')),
              const SizedBox(width: 12),
              Expanded(child: _dateField(joinDate, 'Join Date')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _field(phone, 'Phone')),
              const SizedBox(width: 12),
              Expanded(child: _field(email, 'Email')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _field(city, 'City')),
              const SizedBox(width: 12),
              Expanded(child: _field(stateCtrl, 'State')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _field(pincode, 'Pincode')),
              const SizedBox(width: 12),
              Expanded(child: _field(bankName, 'Bank Name')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _field(ifsc, 'IFSC')),
              const SizedBox(width: 12),
              Expanded(child: _field(bankAccount, 'Bank Account')),
            ],
          ),
          Row(
            children: [
              Expanded(child: _field(epfNo, 'EPF No')),
              const SizedBox(width: 12),
              Expanded(child: _field(panNo, 'PAN')),
            ],
          ),
          _field(aadharNo, 'Aadhar'),
        ],
      ),
    );
  }

  Widget _employeeEmploymentTab(
    int? designationId,
    int? departmentId,
    TextEditingController salary,
    int? salaryGradeId,
    int? shiftId,
    int? leavePolicyId,
    ValueChanged<int?> onDesignationChanged,
    ValueChanged<int?> onDepartmentChanged,
    ValueChanged<int?> onSalaryGrade,
    ValueChanged<int?> onShift,
    ValueChanged<int?> onLeave,
    String status,
    ValueChanged<String> onStatus,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          DropdownButtonFormField<int?>(
            value: designationId,
            decoration: const InputDecoration(labelText: 'Designation'),
            items: controller.designations
                .map((e) => DropdownMenuItem<int?>(
                      value: e['id'] as int?,
                      child: Text('${e['designation_name']}'),
                    ))
                .toList(),
            onChanged: onDesignationChanged,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            value: departmentId,
            decoration: const InputDecoration(labelText: 'Department'),
            items: controller.departments
                .map((e) => DropdownMenuItem<int?>(
                      value: e['id'] as int?,
                      child: Text('${e['department_name']}'),
                    ))
                .toList(),
            onChanged: onDepartmentChanged,
          ),
          _field(salary, 'Salary'),
          DropdownButtonFormField<int?>(
            value: salaryGradeId,
            decoration: const InputDecoration(labelText: 'Salary Grade'),
            items: controller.salaryGrades
                .map((e) => DropdownMenuItem<int?>(
                      value: e['id'] as int?,
                      child: Text('${e['grade_name']}'),
                    ))
                .toList(),
            onChanged: onSalaryGrade,
          ),
          DropdownButtonFormField<int?>(
            value: shiftId,
            decoration: const InputDecoration(labelText: 'Shift'),
            items: controller.shifts
                .map((e) => DropdownMenuItem<int?>(
                      value: e['id'] as int?,
                      child: Text('${e['shift_name']}'),
                    ))
                .toList(),
            onChanged: onShift,
          ),
          DropdownButtonFormField<int?>(
            value: leavePolicyId,
            decoration: const InputDecoration(labelText: 'Leave Policy'),
            items: controller.leaveTypes
                .map((e) => DropdownMenuItem<int?>(
                      value: e['id'] as int?,
                      child: Text('${e['leave_name']}'),
                    ))
                .toList(),
            onChanged: onLeave,
          ),
          DropdownButtonFormField<String>(
            value: status,
            decoration: const InputDecoration(labelText: 'Status'),
            items: const ['ACTIVE', 'INACTIVE']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) {
              if (v != null) onStatus(v);
            },
          ),
        ],
      ),
    );
  }

  Widget _employeeLoanTab(
    TextEditingController loanLimit,
    TextEditingController address,
  ) {
    return SingleChildScrollView(
      child: Column(
        children: [
          _field(loanLimit, 'Loan Limit'),
          _field(address, 'Address', maxLines: 4),
          const SizedBox(height: 8),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Loan tab is used to set max limit and later assign loan records from the employee row.',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openLeaveDialog({Map<String, dynamic>? existing}) async {
    final code = TextEditingController(text: '${existing?['leave_code'] ?? controller.nextCodes['leave_code'] ?? ''}');
    final name = TextEditingController(text: '${existing?['leave_name'] ?? ''}');
    final quota = TextEditingController(text: '${existing?['quota_days'] ?? '0'}');
    bool paid = existing?['is_paid'] == true;
    bool carry = existing?['carry_forward'] == true;

    await _openSimpleDialog(
      title: existing == null ? 'Create Leave' : 'Edit Leave',
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(code, 'Leave Code', readOnly: true),
              _field(name, 'Leave Name'),
              _field(quota, 'Quota Days'),
              SwitchListTile(
                value: paid,
                onChanged: (v) => setDialogState(() => paid = v),
                title: const Text('Paid Leave'),
              ),
              SwitchListTile(
                value: carry,
                onChanged: (v) => setDialogState(() => carry = v),
                title: const Text('Carry Forward'),
              ),
            ],
          );
        },
      ),
      onSave: () => controller.saveLeaveType({
        if (existing?['id'] != null) 'id': existing!['id'],
        'leave_code': code.text.trim(),
        'leave_name': name.text.trim(),
        'quota_days': double.tryParse(quota.text) ?? 0,
        'is_paid': paid,
        'carry_forward': carry,
      }),
    );
  }

  Future<void> _openShiftDialog({Map<String, dynamic>? existing}) async {
    final code = TextEditingController(text: '${existing?['shift_code'] ?? controller.nextCodes['shift_code'] ?? ''}');
    final name = TextEditingController(text: '${existing?['shift_name'] ?? ''}');
    final start = TextEditingController(text: '${existing?['start_time'] ?? '09:00'}');
    final end = TextEditingController(text: '${existing?['end_time'] ?? '18:00'}');
    final breakMins = TextEditingController(text: '${existing?['break_minutes'] ?? '60'}');
    final reqHours = TextEditingController(text: '${existing?['required_hours'] ?? '8'}');
    final otAfter = TextEditingController(text: '${existing?['overtime_after_hours'] ?? '8'}');
    final halfDay = TextEditingController(text: '${existing?['half_day_hours'] ?? '4'}');
    final days = <String, bool>{for (final d in const ['Mon','Tue','Wed','Thu','Fri','Sat','Sun']) d: true};

    await _openSimpleDialog(
      title: existing == null ? 'Create Shift' : 'Edit Shift',
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _field(code, 'Shift Code', readOnly: true),
                _field(name, 'Shift Name'),
                Row(
                  children: [
                    Expanded(child: _timeField(start, 'Start Time')),
                    const SizedBox(width: 12),
                    Expanded(child: _timeField(end, 'End Time')),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _field(breakMins, 'Break Minutes')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(reqHours, 'Required Hours')),
                  ],
                ),
                Row(
                  children: [
                    Expanded(child: _field(otAfter, 'OT After Hours')),
                    const SizedBox(width: 12),
                    Expanded(child: _field(halfDay, 'Half Day Hours')),
                  ],
                ),
                Wrap(
                  spacing: 8,
                  children: days.keys.map((day) {
                    return FilterChip(
                      label: Text(day),
                      selected: days[day] ?? false,
                      onSelected: (v) => setDialogState(() => days[day] = v),
                    );
                  }).toList(),
                )
              ],
            ),
          );
        },
      ),
      onSave: () => controller.saveShift({
        if (existing?['id'] != null) 'id': existing!['id'],
        'shift_code': code.text.trim(),
        'shift_name': name.text.trim(),
        'start_time': start.text.trim(),
        'end_time': end.text.trim(),
        'break_minutes': double.tryParse(breakMins.text) ?? 0,
        'required_hours': double.tryParse(reqHours.text) ?? 8,
        'overtime_after_hours': double.tryParse(otAfter.text) ?? 8,
        'half_day_hours': double.tryParse(halfDay.text) ?? 4,
        'weekdays': days.entries.where((e) => e.value).map((e) => e.key).toList(),
      }),
    );
  }

  Future<void> _openComponentDialog({Map<String, dynamic>? existing}) async {
    final code = TextEditingController(text: '${existing?['component_code'] ?? controller.nextCodes['component_code'] ?? ''}');
    final name = TextEditingController(text: '${existing?['component_name'] ?? ''}');
    final amount = TextEditingController(text: '${existing?['amount'] ?? '0'}');
    final percent = TextEditingController(text: '${existing?['percentage'] ?? '0'}');
    String componentType = '${existing?['component_type'] ?? 'EARNING'}';
    String calcType = '${existing?['calculation_type'] ?? 'AMOUNT'}';

    await _openSimpleDialog(
      title: existing == null ? 'Create Salary Component' : 'Edit Salary Component',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field(code, 'Component Code', readOnly: true),
          _field(name, 'Component Name'),
          DropdownButtonFormField<String>(
            value: componentType,
            decoration: const InputDecoration(labelText: 'Type'),
            items: const ['EARNING', 'DEDUCTION']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => componentType = v ?? componentType,
          ),
          DropdownButtonFormField<String>(
            value: calcType,
            decoration: const InputDecoration(labelText: 'Calculation'),
            items: const ['AMOUNT', 'PERCENTAGE']
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (v) => calcType = v ?? calcType,
          ),
          _field(amount, 'Amount'),
          _field(percent, 'Percentage'),
        ],
      ),
      onSave: () => controller.saveSalaryComponent({
        if (existing?['id'] != null) 'id': existing!['id'],
        'component_code': code.text.trim(),
        'component_name': name.text.trim(),
        'component_type': componentType,
        'calculation_type': calcType,
        'amount': double.tryParse(amount.text) ?? 0,
        'percentage': double.tryParse(percent.text) ?? 0,
      }),
    );
  }

  Future<void> _openGradeDialog({Map<String, dynamic>? existing}) async {
    final code = TextEditingController(text: '${existing?['grade_code'] ?? controller.nextCodes['grade_code'] ?? ''}');
    final name = TextEditingController(text: '${existing?['grade_name'] ?? ''}');
    final basic = TextEditingController(text: '${existing?['basic_salary'] ?? '0'}');
    final selected = <int>{
      ...(existing?['component_ids'] is List
          ? List<int>.from(existing?['component_ids'] as List)
          : <int>{})
    };

    await _openSimpleDialog(
      title: existing == null ? 'Create Salary Grade' : 'Edit Salary Grade',
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(code, 'Grade Code', readOnly: true),
              _field(name, 'Grade Name'),
              _field(basic, 'Basic Salary'),
              const Align(
                  alignment: Alignment.centerLeft,
                  child: Text('Select Components')),
              SizedBox(
                height: 220,
                child: ListView(
                  children: controller.salaryComponents.map((component) {
                    final id = component['id'] as int;
                    final checked = selected.contains(id);
                    return CheckboxListTile(
                      value: checked,
                      title: Text('${component['component_name']}'),
                      subtitle: Text('${component['component_type']}'),
                      onChanged: (v) => setDialogState(() {
                        if (v == true) {
                          selected.add(id);
                        } else {
                          selected.remove(id);
                        }
                      }),
                    );
                  }).toList(),
                ),
              ),
            ],
          );
        },
      ),
      onSave: () => controller.saveSalaryGrade({
        if (existing?['id'] != null) 'id': existing!['id'],
        'grade_code': code.text.trim(),
        'grade_name': name.text.trim(),
        'basic_salary': double.tryParse(basic.text) ?? 0,
        'component_ids': selected.toList(),
      }),
    );
  }

  Future<void> _openDepartmentDialog({Map<String, dynamic>? existing}) async {
    final code = TextEditingController(text: '${existing?['department_code'] ?? controller.nextCodes['department_code'] ?? ''}');
    final name = TextEditingController(text: '${existing?['department_name'] ?? ''}');

    await _openSimpleDialog(
      title: existing == null ? 'Create Department' : 'Edit Department',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field(code, 'Department Code', readOnly: true),
          _field(name, 'Department Name'),
        ],
      ),
      onSave: () => controller.saveDepartment({
        if (existing?['id'] != null) 'id': existing!['id'],
        'department_code': code.text.trim(),
        'department_name': name.text.trim(),
      }),
    );
  }

  Future<void> _openDesignationDialog({Map<String, dynamic>? existing}) async {
    final code = TextEditingController(text: '${existing?['designation_code'] ?? controller.nextCodes['designation_code'] ?? ''}');
    final name = TextEditingController(text: '${existing?['designation_name'] ?? ''}');

    await _openSimpleDialog(
      title: existing == null ? 'Create Designation' : 'Edit Designation',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field(code, 'Designation Code', readOnly: true),
          _field(name, 'Designation Name'),
        ],
      ),
      onSave: () => controller.saveDesignation({
        if (existing?['id'] != null) 'id': existing!['id'],
        'designation_code': code.text.trim(),
        'designation_name': name.text.trim(),
      }),
    );
  }

  Future<void> _openHolidayDialog({Map<String, dynamic>? existing}) async {
    final name = TextEditingController(text: '${existing?['holiday_name'] ?? ''}');
    final date = TextEditingController(text: '${existing?['holiday_date'] ?? _todayIso()}');
    final notes = TextEditingController(text: '${existing?['notes'] ?? ''}');
    bool paid = existing?['is_paid'] != false;
    String appliesTo = '${existing?['applies_to'] ?? 'ALL'}';

    await _openSimpleDialog(
      title: existing == null ? 'Create Holiday' : 'Edit Holiday',
      content: StatefulBuilder(
        builder: (context, setDialogState) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(name, 'Holiday Name'),
              _field(date, 'Holiday Date (YYYY-MM-DD)'),
              DropdownButtonFormField<String>(
                value: appliesTo,
                decoration: const InputDecoration(labelText: 'Applies To'),
                items: const ['ALL', 'DEPARTMENT', 'COMPANY']
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (v) => setDialogState(() => appliesTo = v ?? appliesTo),
              ),
              _field(notes, 'Notes', maxLines: 3),
              SwitchListTile(
                value: paid,
                title: const Text('Paid Holiday'),
                onChanged: (v) => setDialogState(() => paid = v),
              ),
            ],
          );
        },
      ),
      onSave: () => controller.saveHoliday({
        if (existing?['id'] != null) 'id': existing!['id'],
        'holiday_name': name.text.trim(),
        'holiday_date': date.text.trim(),
        'applies_to': appliesTo,
        'notes': notes.text.trim(),
        'is_paid': paid,
      }),
    );
  }

  Future<void> _openAttendanceDialog(
    Map<String, dynamic> employee,
    String date,
    Map<String, dynamic> existing,
  ) async {
    final shift = _shiftById(employee['shift_id']);
    final inTime = TextEditingController(text: '${existing['in_time'] ?? shift?['start_time'] ?? ''}');
    final outTime = TextEditingController(text: '${existing['out_time'] ?? shift?['end_time'] ?? ''}');
    final remarks = TextEditingController(text: '${existing['remarks'] ?? ''}');
    final worked = TextEditingController(text: '${existing['worked_minutes'] ?? ''}');
    final overtime = TextEditingController(text: '${existing['overtime_minutes'] ?? ''}');
    final less = TextEditingController(text: '${existing['less_minutes'] ?? ''}');
    String status = '${existing['status'] ?? 'P'}';
    int? leaveTypeId = existing['leave_type_id'];
    bool saving = false;
    String balanceHint = '';

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            Future<void> pickBalance() async {
              if (leaveTypeId == null) {
                setDialogState(() => balanceHint = '');
                return;
              }
              final res = await ApiClient.get(
                '/api/hrms/employees/${employee['id']}/balance?leave_type_id=$leaveTypeId',
              );
              final data = Map<String, dynamic>.from(res['data'] ?? {});
              setDialogState(() {
                balanceHint =
                    'Balance: ${data['available'] ?? 0} of ${data['quota'] ?? 0}';
              });
            }

            return AlertDialog(
              title: Text('${employee['employee_name']} - $date'),
              content: SizedBox(
                width: 460,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<String>(
                        value: status,
                        decoration: const InputDecoration(labelText: 'Status'),
                        items: const ['P', 'A', 'L', 'UL', 'HD', 'H']
                            .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                            .toList(),
                        onChanged: (v) => setDialogState(() {
                          status = v ?? status;
                          if (status == 'H') {
                            leaveTypeId = null;
                          }
                        }),
                      ),
                      DropdownButtonFormField<int?>(
                        value: leaveTypeId,
                        decoration: const InputDecoration(labelText: 'Leave Type'),
                        items: [
                          const DropdownMenuItem<int?>(
                            value: null,
                            child: Text('None'),
                          ),
                          ...controller.leaveTypes.map((e) {
                            return DropdownMenuItem<int?>(
                              value: e['id'],
                              child: Text('${e['leave_name']}'),
                            );
                          }),
                        ],
                        onChanged: (v) {
                          setDialogState(() {
                            leaveTypeId = v;
                          });
                          pickBalance();
                        },
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(balanceHint.isEmpty ? 'Shift time is editable below.' : balanceHint),
                      ),
                      _timeField(inTime, 'In Time'),
                      _timeField(outTime, 'Out Time'),
                      Row(
                        children: [
                          Expanded(child: _field(worked, 'Worked Minutes')),
                          const SizedBox(width: 8),
                          Expanded(child: _field(overtime, 'Overtime Minutes')),
                          const SizedBox(width: 8),
                          Expanded(child: _field(less, 'Less Minutes')),
                        ],
                      ),
                      _field(remarks, 'Remarks', maxLines: 3),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialogState(() => saving = true);
                          try {
                            String resolvedStatus = status;
                            if (status == 'L' && leaveTypeId != null) {
                              final res = await ApiClient.get(
                                '/api/hrms/employees/${employee['id']}/balance?leave_type_id=$leaveTypeId',
                              );
                              final data = Map<String, dynamic>.from(res['data'] ?? {});
                              if ((data['available'] ?? 0) <= 0) {
                                resolvedStatus = 'UL';
                              }
                            }

                            await controller.saveAttendance({
                              'employee_id': employee['id'],
                              'attendance_date': date,
                              'status': resolvedStatus,
                              'leave_type_id': leaveTypeId,
                              'in_time': inTime.text.trim(),
                              'out_time': outTime.text.trim(),
                              'worked_minutes': double.tryParse(worked.text) ?? 0,
                              'overtime_minutes': double.tryParse(overtime.text) ?? 0,
                              'less_minutes': double.tryParse(less.text) ?? 0,
                              'remarks': remarks.text.trim(),
                            });
                            if (ctx.mounted) Navigator.pop(ctx);
                          } finally {
                            setDialogState(() => saving = false);
                          }
                        },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _openLeaveRequestDialog() async {
    int? employeeId = controller.employees.isNotEmpty ? controller.employees.first['id'] : null;
    final from = TextEditingController(text: _todayIso());
    final to = TextEditingController(text: _todayIso());
    final reason = TextEditingController();
    int? leaveTypeId = controller.leaveTypes.isNotEmpty ? controller.leaveTypes.first['id'] : null;

    await _openSimpleDialog(
      title: 'Bulk Leave Request',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int?>(
            value: employeeId,
            decoration: const InputDecoration(labelText: 'Employee'),
            items: controller.employees
                .map((e) => DropdownMenuItem<int?>(
                      value: e['id'] as int?,
                      child: Text('${e['employee_code']} - ${e['employee_name']}'),
                    ))
                .toList(),
            onChanged: (v) => employeeId = v,
          ),
          const SizedBox(height: 12),
          _dateField(from, 'From Date'),
          _dateField(to, 'To Date'),
          DropdownButtonFormField<int?>(
            value: leaveTypeId,
            decoration: const InputDecoration(labelText: 'Leave Type'),
            items: controller.leaveTypes
                .map((e) => DropdownMenuItem<int?>(
                      value: e['id'],
                      child: Text('${e['leave_name']}'),
                    ))
                .toList(),
            onChanged: (v) => leaveTypeId = v,
          ),
          _field(reason, 'Reason', maxLines: 3),
        ],
      ),
      onSave: () => controller.saveLeaveRequest({
        'employee_id': employeeId,
        'from_date': from.text.trim(),
        'to_date': to.text.trim(),
        'leave_type_id': leaveTypeId,
        'reason': reason.text.trim(),
      }),
    );
  }

  Future<void> _openLoanDialog(Map<String, dynamic> employee) async {
    final title = TextEditingController();
    final amount = TextEditingController(text: '0');
    final emi = TextEditingController(text: '0');
    final start = TextEditingController(text: _todayIso());
    final balance = TextEditingController(text: '0');

    await _openSimpleDialog(
      title: 'Assign Loan',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _field(title, 'Loan Title'),
          _field(amount, 'Amount'),
          _field(emi, 'EMI Amount'),
          _field(start, 'Start Date'),
          _field(balance, 'Balance Amount'),
        ],
      ),
      onSave: () => controller.saveLoan({
        'employee_id': employee['id'],
        'loan_title': title.text.trim(),
        'amount': double.tryParse(amount.text) ?? 0,
        'emi_amount': double.tryParse(emi.text) ?? 0,
        'start_date': start.text.trim(),
        'balance_amount': double.tryParse(balance.text) ?? 0,
      }),
    );
  }

  Future<void> _openBonusDialog(String type) async {
    int? employeeId = controller.employees.isNotEmpty ? controller.employees.first['id'] : null;
    int? gradeId = controller.salaryGrades.isNotEmpty ? controller.salaryGrades.first['id'] : null;
    final amount = TextEditingController(text: '0');
    final percentage = TextEditingController(text: '0');
    final month = TextEditingController(text: selectedMonth.toString());
    final year = TextEditingController(text: selectedYear.toString());
    final reason = TextEditingController();

    await _openSimpleDialog(
      title: type == 'BONUS' ? 'Assign Bonus' : 'Create Increment',
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<int?>(
            value: employeeId,
            decoration: const InputDecoration(labelText: 'Employee'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('All Employees'),
              ),
              ...controller.employees.map((e) {
                return DropdownMenuItem<int?>(
                  value: e['id'] as int?,
                  child: Text('${e['employee_code']} - ${e['employee_name']}'),
                );
              }),
            ],
            onChanged: (v) => employeeId = v,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int?>(
            value: gradeId,
            decoration: const InputDecoration(labelText: 'Salary Grade'),
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('All Grades'),
              ),
              ...controller.salaryGrades.map((e) {
                return DropdownMenuItem<int?>(
                  value: e['id'] as int?,
                  child: Text('${e['grade_code']} - ${e['grade_name']}'),
                );
              }),
            ],
            onChanged: (v) => gradeId = v,
          ),
          const SizedBox(height: 12),
          _field(amount, 'Amount'),
          _field(percentage, 'Percentage'),
          Row(
            children: [
              Expanded(child: _field(month, 'Effective Month')),
              const SizedBox(width: 12),
              Expanded(child: _field(year, 'Effective Year')),
            ],
          ),
          _field(reason, 'Reason', maxLines: 3),
        ],
      ),
      onSave: () => ApiClient.post(ApiEndpoints.hrmsBonusAdjustments, {
        'employee_id': employeeId,
        'salary_grade_id': gradeId,
        'adjustment_type': type,
        'amount': double.tryParse(amount.text) ?? 0,
        'percentage': double.tryParse(percentage.text) ?? 0,
        'effective_month': int.tryParse(month.text) ?? selectedMonth,
        'effective_year': int.tryParse(year.text) ?? selectedYear,
        'reason': reason.text.trim(),
      }),
    );
  }

  Future<void> _createPayrollRun() async {
    await controller.createPayrollRun({
      'payroll_month': selectedMonth,
      'payroll_year': selectedYear,
      'status': 'DRAFT',
      'total_employees': controller.payrollPreview.length,
    });
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    int maxLines = 1,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        readOnly: readOnly,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: onTap != null ? const Icon(Icons.calendar_month) : null,
        ),
      ),
    );
  }

  Widget _dateField(TextEditingController controller, String label) {
    return _field(
      controller,
      label,
      readOnly: true,
      onTap: () async {
        final current = _parseDate(controller.text) ?? DateTime.now();
        final picked = await showDatePicker(
          context: context,
          initialDate: current,
          firstDate: DateTime(1950),
          lastDate: DateTime(2100),
        );
        if (picked != null) {
          controller.text = _formatDate(picked);
          setState(() {});
        }
      },
    );
  }

  Widget _timeField(TextEditingController controller, String label) {
    return _field(
      controller,
      label,
      readOnly: true,
      onTap: () async {
        final current = _parseTimeOfDay(controller.text) ?? const TimeOfDay(hour: 9, minute: 0);
        final picked = await showTimePicker(
          context: context,
          initialTime: current,
        );
        if (picked != null) {
          controller.text = _formatTimeOfDay(picked);
          setState(() {});
        }
      },
    );
  }

  DateTime? _parseDate(String value) {
    if (value.isEmpty) return null;
    try {
      return DateTime.parse(value);
    } catch (_) {
      return null;
    }
  }

  TimeOfDay? _parseTimeOfDay(String value) {
    if (value.isEmpty || !value.contains(':')) return null;
    final parts = value.split(':');
    final h = int.tryParse(parts.first) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    return TimeOfDay(hour: h, minute: m);
  }

  String _formatDate(DateTime value) {
    return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
  }

  String _formatTimeOfDay(TimeOfDay value) {
    return '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }

  String? _designationName(int? id) {
    if (id == null) return null;
    for (final item in controller.designations) {
      if (item['id'] == id) return '${item['designation_name'] ?? ''}';
    }
    return null;
  }

  String? _departmentName(int? id) {
    if (id == null) return null;
    for (final item in controller.departments) {
      if (item['id'] == id) return '${item['department_name'] ?? ''}';
    }
    return null;
  }

  Map<String, dynamic>? _shiftById(dynamic id) {
    for (final item in controller.shifts) {
      if (item['id'] == id) return item;
    }
    return null;
  }

  Future<void> _openSimpleDialog({
    required String title,
    required Widget content,
    required Future<void> Function() onSave,
  }) async {
    bool saving = false;
    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              title: Text(title),
              content: SizedBox(width: 520, child: content),
              actions: [
                TextButton(
                  onPressed: saving ? null : () => Navigator.pop(ctx),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: saving
                      ? null
                      : () async {
                          setDialogState(() => saving = true);
                          try {
                            await onSave();
                            if (ctx.mounted) Navigator.pop(ctx);
                          } finally {
                            setDialogState(() => saving = false);
                          }
                        },
                  child: saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  List<int> _daysInMonth(int year, int month) {
    final last = DateTime(year, month + 1, 0).day;
    return List<int>.generate(last, (i) => i + 1);
  }

  String _monthName(int month) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[month - 1];
  }

  String _todayIso() {
    final now = DateTime.now();
    return '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Color _statusColor(String label) {
    switch (label) {
      case 'P':
        return Colors.green;
      case 'A':
        return Colors.red;
      case 'L':
        return Colors.blue;
      case 'UL':
        return Colors.orange;
      case 'HD':
        return Colors.purple;
      case 'H':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}
