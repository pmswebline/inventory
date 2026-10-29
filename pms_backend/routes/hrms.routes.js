const router = require('express').Router();
const auth = require('../middlewares/auth.middleware');
const license = require('../middlewares/license.middleware');
const ctrl = require('../controllers/hrms/hrms.controller');

router.use(auth, license('INVENTORY'));

router.get('/dashboard', ctrl.dashboard);

router.get('/next-codes', ctrl.getNextMasterCodes);
router.get('/employees/next-code', ctrl.getNextEmployeeCode);

router.get('/masters/departments', ctrl.listDepartments);
router.post('/masters/departments', ctrl.saveDepartment);
router.delete('/masters/departments/:id', ctrl.deleteDepartment);

router.get('/masters/designations', ctrl.listDesignations);
router.post('/masters/designations', ctrl.saveDesignation);
router.delete('/masters/designations/:id', ctrl.deleteDesignation);

router.get('/employees', ctrl.listEmployees);
router.post('/employees', ctrl.saveEmployee);
router.put('/employees/:id', ctrl.updateEmployee);
router.put('/employees/:id/terminate', ctrl.terminateEmployee);
router.get('/employees/:employeeId/balance', ctrl.getLeaveBalance);

router.get('/masters/leaves', ctrl.listLeaveTypes);
router.post('/masters/leaves', ctrl.saveLeaveType);
router.delete('/masters/leaves/:id', ctrl.deleteLeaveType);

router.get('/masters/shifts', ctrl.listShifts);
router.post('/masters/shifts', ctrl.saveShift);
router.delete('/masters/shifts/:id', ctrl.deleteShift);
router.get('/masters/shifts/:id/preview', ctrl.getShiftTimePreview);

router.get('/masters/components', ctrl.listSalaryComponents);
router.post('/masters/components', ctrl.saveSalaryComponent);
router.delete('/masters/components/:id', ctrl.deleteSalaryComponent);

router.get('/masters/grades', ctrl.listSalaryGrades);
router.post('/masters/grades', ctrl.saveSalaryGrade);
router.delete('/masters/grades/:id', ctrl.deleteSalaryGrade);

router.get('/masters/holidays', ctrl.listHolidays);
router.post('/masters/holidays', ctrl.saveHoliday);
router.delete('/masters/holidays/:id', ctrl.deleteHoliday);

router.get('/attendance', ctrl.listAttendance);
router.post('/attendance', ctrl.saveAttendance);
router.get('/attendance/logs', ctrl.listAttendanceLogs);

router.get('/leaves', ctrl.listLeaveRequests);
router.post('/leaves', ctrl.saveLeaveRequest);
router.put('/leaves/:id/approve', ctrl.approveLeave);

router.get('/loans', ctrl.listLoans);
router.post('/loans', ctrl.saveLoan);

router.get('/payroll/runs', ctrl.listPayrollRuns);
router.get('/payroll/preview', ctrl.previewPayroll);
router.post('/payroll/runs', ctrl.createPayrollRun);
router.put('/payroll/runs/:id/finalize', ctrl.finalizePayrollRun);

router.get('/bonus-adjustments', ctrl.listBonusAdjustments);
router.post('/bonus-adjustments', ctrl.saveBonusAdjustment);
router.put('/bonus-adjustments/:id/approve', ctrl.approveBonusAdjustment);

module.exports = router;
