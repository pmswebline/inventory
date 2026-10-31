class ApiEndpoints {
  static const login = '/api/auth/login';

  static const items = '/api/inventory/items';

  static const propertyInfo = '/api/inventory/property-info';

  static const checkOutlet = '/api/public/outlet/check';

  static const String verifyPin = '/api/public/recovery/verify-pin';
  static const String requestOtp = '/api/public/recovery/request-otp';
  static const String verifyOtp = '/api/public/recovery/verify-otp';
  static const String executeRecovery = '/api/public/recovery/execute';
  static const String sendSetpOtp = '/api/public/setup/request-otp';
  static const String verifySetpOtp = '/api/public/setup/verify-otp';
  static const String verifyAndRecoverConfig =
      '/api/public/verify-and-download';
  static const String triggerAutoReinstall = '/api/public/trigger-reinstall';

  static const createOutlet = '/api/public/outlet';
  static const backupStatus = '/api/inventory/status';
  static const toggleBackup = '/api/inventory/toggle';
  static const uploadCloudBackupNow = '/api/inventory/backup/upload-now';
  static const manualBackup = '/api/public/backup/manual';
  static const restoreBackup = '/api/public/backup/restore';
  static const syncLatest = '/api/inventory/sync-latest';

  static const stockLocations = '/api/inventory/locations';

  static const suppliers = '/api/inventory/suppliers';

  static const numberingSettings = '/api/inventory/numbering';

  static const users = '/api/users';

  static const String settings = '/api/inventory/settings';
  static const String deleteTransactionalData =
      '/api/inventory/settings/delete-transactional-data';

  static const purchaseOrders = '/api/purchase-orders';

  static const receiving = '/api/receiving';

  static const issue = '/api/inventory/issue';

  static const damage = '/api/inventory/damage';

  static const returns = '/api/inventory/returns';
  static const supplierReturns = '/api/inventory/supplier-returns';

  static const closingReport = '/api/reports/closing';

  static const stockBalance = '/api/reports/stock-balance';

  static const purReport = '/api/reports/purchase-orders';

  static const returnReport = '/api/reports/return';

  static const requestReport = '/api/reports/request';

  static const damageReport = '/api/reports/damage';

  static const damagesumReport = '/api/reports/dmgsummery';

  static const stockInReport = '/api/reports/stock-in';

  static const stockOutReport = '/api/reports/stock-out';
  static const stockLedgerReport = '/api/reports/stock-ledger';
  static const expiryReport = '/api/reports/expiry';
  static const supplierReturnReport = '/api/reports/supplier-return';
  static const auditReport = '/api/audit';

  static const supplierBills = '/api/suppliers/bills/list';

  static const requests = '/api/inventory/requests';

  static const paySupplierBill = '/api/suppliers/bills/pay';
  static const String requestPasswordResetOtp =
      '/api/public/emergency-reset/request-otp';
  static const String verifyAndResetPassword =
      '/api/public/emergency-reset/verify-and-reset';
  static const String recoverUsername =
      '/api/public/emergency-reset/recover-username';

  static const String hrmsDashboard = '/api/hrms/dashboard';
  static const String hrmsNextCodes = '/api/hrms/next-codes';
  static const String hrmsEmployees = '/api/hrms/employees';
  static const String hrmsDepartments = '/api/hrms/masters/departments';
  static const String hrmsDesignations = '/api/hrms/masters/designations';
  static const String hrmsLeaveTypes = '/api/hrms/masters/leaves';
  static const String hrmsShifts = '/api/hrms/masters/shifts';
  static const String hrmsSalaryComponents = '/api/hrms/masters/components';
  static const String hrmsSalaryGrades = '/api/hrms/masters/grades';
  static const String hrmsHolidays = '/api/hrms/masters/holidays';
  static const String hrmsAttendance = '/api/hrms/attendance';
  static const String hrmsAttendanceLogs = '/api/hrms/attendance/logs';
  static const String hrmsLeaveRequests = '/api/hrms/leaves';
  static const String hrmsLoans = '/api/hrms/loans';
  static const String hrmsPayrollRuns = '/api/hrms/payroll/runs';
  static const String hrmsPayrollPreview = '/api/hrms/payroll/preview';
  static const String hrmsBonusAdjustments = '/api/hrms/bonus-adjustments';
}
