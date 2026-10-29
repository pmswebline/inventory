const propertyDb = require('../propertyDb');
const { DataTypes } = require('sequelize');

propertyDb.models = {};

/* ===========================
   PROPERTY MODELS
   =========================== */

// ITEM / INVENTORY
propertyDb.models.outlets =
    require('../../models/property/outlet.model')(propertyDb, DataTypes);

propertyDb.models.item_master =
    require('../../models/property/itemMaster.model')(propertyDb, DataTypes);

propertyDb.models.stock_locations =
    require('../../models/property/stockLocation.model')(propertyDb, DataTypes);

propertyDb.models.numbering_settings =
    require('../../models/property/numberingSettings.model')(propertyDb, DataTypes);

// ISSUE / DAMAGE / RETURN
propertyDb.models.issue_headers =
    require('../../models/property/issueHeader.model')(propertyDb, DataTypes);

propertyDb.models.issue_items =
    require('../../models/property/issueItem.model')(propertyDb, DataTypes);

propertyDb.models.damage_headers =
    require('../../models/property/damageHeader.model')(propertyDb, DataTypes);

propertyDb.models.damage_items =
    require('../../models/property/damageItem.model')(propertyDb, DataTypes);

propertyDb.models.return_headers =
    require('../../models/property/returnHeader.model')(propertyDb, DataTypes);

propertyDb.models.return_items =
    require('../../models/property/returnItem.model')(propertyDb, DataTypes);

// REQUESTS
propertyDb.models.request_headers =
    require('../../models/property/requestHeader.model')(propertyDb, DataTypes);

propertyDb.models.request_items =
    require('../../models/property/requestItem.model')(propertyDb, DataTypes);

// PURCHASE / RECEIVING
propertyDb.models.purchase_orders =
    require('../../models/property/purchaseOrder.model')(propertyDb, DataTypes);
propertyDb.models.purchase_order_items = require('../../models/property/purchaseOrderItem.model')(propertyDb, DataTypes);

propertyDb.models.goods_receipts =
    require('../../models/property/goodsReceipt.model')(propertyDb, DataTypes);

propertyDb.models.goods_receipt_items =
    require('../../models/property/goodsReceiptItem.model')(propertyDb, DataTypes);

// SUPPLIER RETURNS
propertyDb.models.supplier_return_headers =
    require('../../models/property/supplierReturnHeader.model')(propertyDb, DataTypes);

propertyDb.models.supplier_return_items =
    require('../../models/property/supplierReturnItem.model')(propertyDb, DataTypes);

// SUPPLIER
propertyDb.models.supplier_master =
    require('../../models/property/supplierMaster.model')(propertyDb, DataTypes);

propertyDb.models.supplier_bills =
    require('../../models/property/supplierBill.model')(propertyDb, DataTypes);

propertyDb.models.supplier_payments =
    require('../../models/property/supplierPayment.model')(propertyDb, DataTypes);

// USERS / AUTH
propertyDb.models.users =
    require('../../models/property/users.model')(propertyDb, DataTypes);

propertyDb.models.user_permissions =
    require('../../models/property/userPermissions.model')(propertyDb, DataTypes);

// SETTINGS
propertyDb.models.property_info =
    require('../../models/property/propertyInfo.model')(propertyDb, DataTypes);

propertyDb.models.system_settings =
    require('../../models/property/systemSettings.model')(propertyDb, DataTypes);

// AUDIT & STOCK
propertyDb.models.audit_logs =
    require('../../models/property/auditLog.model')(propertyDb, DataTypes);

propertyDb.models.stock_ledger =
    require('../../models/property/stockLedger.model')(propertyDb, DataTypes);

propertyDb.models.item_groups =
    require('../../models/property/group.model')(propertyDb, DataTypes);

propertyDb.models.item_subcategories =
    require('../../models/property/subcategory.model')(propertyDb, DataTypes);

propertyDb.models.brands =
    require('../../models/property/brand.model')(propertyDb, DataTypes);

// HRMS
propertyDb.models.hrms_employees =
    require('../../models/property/hrms/employee.model')(propertyDb, DataTypes);
propertyDb.models.hrms_departments =
    require('../../models/property/hrms/department.model')(propertyDb, DataTypes);
propertyDb.models.hrms_designations =
    require('../../models/property/hrms/designation.model')(propertyDb, DataTypes);
propertyDb.models.hrms_leave_types =
    require('../../models/property/hrms/leaveType.model')(propertyDb, DataTypes);
propertyDb.models.hrms_shifts =
    require('../../models/property/hrms/shift.model')(propertyDb, DataTypes);
propertyDb.models.hrms_salary_components =
    require('../../models/property/hrms/salaryComponent.model')(propertyDb, DataTypes);
propertyDb.models.hrms_salary_grades =
    require('../../models/property/hrms/salaryGrade.model')(propertyDb, DataTypes);
propertyDb.models.hrms_holidays =
    require('../../models/property/hrms/holiday.model')(propertyDb, DataTypes);
propertyDb.models.hrms_attendance_records =
    require('../../models/property/hrms/attendance.model')(propertyDb, DataTypes);
propertyDb.models.hrms_attendance_logs =
    require('../../models/property/hrms/attendanceLog.model')(propertyDb, DataTypes);
propertyDb.models.hrms_leave_requests =
    require('../../models/property/hrms/leaveRequest.model')(propertyDb, DataTypes);
propertyDb.models.hrms_payroll_runs =
    require('../../models/property/hrms/payrollRun.model')(propertyDb, DataTypes);
propertyDb.models.hrms_payroll_items =
    require('../../models/property/hrms/payrollItem.model')(propertyDb, DataTypes);
propertyDb.models.hrms_employee_loans =
    require('../../models/property/hrms/loan.model')(propertyDb, DataTypes);
propertyDb.models.hrms_bonus_adjustments =
    require('../../models/property/hrms/bonusAdjustment.model')(propertyDb, DataTypes);

propertyDb.models.system_notification =
    require('../../models/property/system_notification.model')(propertyDb, DataTypes);


Object.values(propertyDb.models).forEach(model => {
    if (typeof model.associate === 'function') {
        model.associate(propertyDb.models);
    }
});

module.exports = propertyDb;
