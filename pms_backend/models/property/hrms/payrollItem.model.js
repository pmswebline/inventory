module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_payroll_items', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        payroll_run_id: { type: DataTypes.INTEGER, allowNull: false },
        employee_id: { type: DataTypes.INTEGER, allowNull: false },
        basic_salary: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        earning_total: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        deduction_total: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        paid_leave_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        unpaid_leave_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        absent_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        overtime_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        less_time_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        gross_salary: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        net_salary: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        summary: { type: DataTypes.JSONB, defaultValue: {} }
    }, {
        tableName: 'hrms_payroll_items',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
