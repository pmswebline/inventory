import 'package:flutter/material.dart';

import '../../core/api/api_client.dart';
import '../../core/api/endpoints.dart';

class HrmsController extends ChangeNotifier {
  bool loading = false;
  Map<String, dynamic> summary = {};
  Map<String, dynamic> nextCodes = {};
  List<Map<String, dynamic>> employees = [];
  List<Map<String, dynamic>> departments = [];
  List<Map<String, dynamic>> designations = [];
  List<Map<String, dynamic>> leaveTypes = [];
  List<Map<String, dynamic>> shifts = [];
  List<Map<String, dynamic>> salaryComponents = [];
  List<Map<String, dynamic>> salaryGrades = [];
  List<Map<String, dynamic>> holidays = [];
  List<Map<String, dynamic>> attendance = [];
  List<Map<String, dynamic>> attendanceLogs = [];
  List<Map<String, dynamic>> leaveRequests = [];
  List<Map<String, dynamic>> loans = [];
  List<Map<String, dynamic>> payrollRuns = [];
  List<Map<String, dynamic>> payrollPreview = [];

  Future<void> loadDashboard() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsDashboard);
    final data = Map<String, dynamic>.from(res['data'] ?? {});
    summary = Map<String, dynamic>.from(data['summary'] ?? {});
    notifyListeners();
  }

  Future<void> loadAll() async {
    loading = true;
    notifyListeners();
    try {
      await Future.wait([
        loadNextCodes(),
        loadEmployees(),
        loadDepartments(),
        loadDesignations(),
        loadLeaveTypes(),
        loadShifts(),
        loadSalaryComponents(),
        loadSalaryGrades(),
        loadHolidays(),
        loadAttendance(),
        loadAttendanceLogs(),
        loadLeaveRequests(),
        loadLoans(),
        loadPayrollRuns(),
      ]);
      await loadDashboard();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadEmployees() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsEmployees);
    employees = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> loadNextCodes() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsNextCodes);
    nextCodes = Map<String, dynamic>.from(res['data'] ?? {});
    notifyListeners();
  }

  Future<void> loadDepartments() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsDepartments);
    departments = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveDepartment(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsDepartments, data);
    await loadDepartments();
    await loadNextCodes();
  }

  Future<void> deleteDepartment(int id) async {
    await ApiClient.delete('${ApiEndpoints.hrmsDepartments}/$id');
    await loadDepartments();
  }

  Future<void> loadDesignations() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsDesignations);
    designations = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveDesignation(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsDesignations, data);
    await loadDesignations();
    await loadNextCodes();
  }

  Future<void> deleteDesignation(int id) async {
    await ApiClient.delete('${ApiEndpoints.hrmsDesignations}/$id');
    await loadDesignations();
  }

  Future<void> saveEmployee(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsEmployees, data);
    await loadEmployees();
    await loadDashboard();
    await loadNextCodes();
  }

  Future<void> terminateEmployee(int id) async {
    await ApiClient.put('${ApiEndpoints.hrmsEmployees}/$id/terminate', {});
    await loadEmployees();
    await loadDashboard();
  }

  Future<void> loadLeaveTypes() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsLeaveTypes);
    leaveTypes = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveLeaveType(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsLeaveTypes, data);
    await loadLeaveTypes();
    await loadNextCodes();
  }

  Future<void> deleteLeaveType(int id) async {
    await ApiClient.delete('${ApiEndpoints.hrmsLeaveTypes}/$id');
    await loadLeaveTypes();
  }

  Future<void> loadShifts() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsShifts);
    shifts = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveShift(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsShifts, data);
    await loadShifts();
    await loadNextCodes();
  }

  Future<void> deleteShift(int id) async {
    await ApiClient.delete('${ApiEndpoints.hrmsShifts}/$id');
    await loadShifts();
  }

  Future<void> loadSalaryComponents() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsSalaryComponents);
    salaryComponents = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveSalaryComponent(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsSalaryComponents, data);
    await loadSalaryComponents();
    await loadNextCodes();
  }

  Future<void> deleteSalaryComponent(int id) async {
    await ApiClient.delete('${ApiEndpoints.hrmsSalaryComponents}/$id');
    await loadSalaryComponents();
  }

  Future<void> loadSalaryGrades() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsSalaryGrades);
    salaryGrades = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveSalaryGrade(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsSalaryGrades, data);
    await loadSalaryGrades();
    await loadNextCodes();
  }

  Future<void> deleteSalaryGrade(int id) async {
    await ApiClient.delete('${ApiEndpoints.hrmsSalaryGrades}/$id');
    await loadSalaryGrades();
  }

  Future<void> loadHolidays() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsHolidays);
    holidays = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveHoliday(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsHolidays, data);
    await loadHolidays();
  }

  Future<void> deleteHoliday(int id) async {
    await ApiClient.delete('${ApiEndpoints.hrmsHolidays}/$id');
    await loadHolidays();
  }

  Future<void> loadAttendance({int? month, int? year}) async {
    final path = (month != null && year != null)
        ? '${ApiEndpoints.hrmsAttendance}?month=$month&year=$year'
        : ApiEndpoints.hrmsAttendance;
    final res = await ApiClient.get(path);
    attendance = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveAttendance(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsAttendance, data);
    await loadAttendance();
    await loadAttendanceLogs();
  }

  Future<void> loadAttendanceLogs() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsAttendanceLogs);
    attendanceLogs = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> loadLeaveRequests() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsLeaveRequests);
    leaveRequests = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveLeaveRequest(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsLeaveRequests, data);
    await loadLeaveRequests();
    await loadAttendance();
  }

  Future<void> approveLeave(int id, {required bool approve}) async {
    await ApiClient.put(
      '${ApiEndpoints.hrmsLeaveRequests}/$id/approve',
      {'status': approve ? 'APPROVED' : 'REJECTED'},
    );
    await loadLeaveRequests();
    await loadAttendance();
  }

  Future<void> loadLoans() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsLoans);
    loans = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> saveLoan(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsLoans, data);
    await loadLoans();
  }

  Future<void> loadPayrollRuns() async {
    final res = await ApiClient.get(ApiEndpoints.hrmsPayrollRuns);
    payrollRuns = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> previewPayroll(int month, int year) async {
    final res = await ApiClient.get(
      '${ApiEndpoints.hrmsPayrollPreview}?month=$month&year=$year',
    );
    payrollPreview = List<Map<String, dynamic>>.from(res['data'] ?? []);
    notifyListeners();
  }

  Future<void> createPayrollRun(Map<String, dynamic> data) async {
    await ApiClient.post(ApiEndpoints.hrmsPayrollRuns, data);
    await loadPayrollRuns();
  }
}
