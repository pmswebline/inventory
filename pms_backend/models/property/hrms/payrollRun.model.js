module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_payroll_runs', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        payroll_month: { type: DataTypes.INTEGER, allowNull: false },
        payroll_year: { type: DataTypes.INTEGER, allowNull: false },
        status: { type: DataTypes.STRING, defaultValue: 'DRAFT' },
        note: { type: DataTypes.TEXT },
        total_employees: { type: DataTypes.INTEGER, defaultValue: 0 },
        created_by: { type: DataTypes.INTEGER },
        approved_by: { type: DataTypes.INTEGER }
    }, {
        tableName: 'hrms_payroll_runs',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
