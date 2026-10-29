module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_employee_loans', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        employee_id: { type: DataTypes.INTEGER, allowNull: false },
        loan_title: { type: DataTypes.STRING, allowNull: false },
        amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        emi_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        start_date: { type: DataTypes.DATEONLY },
        balance_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        status: { type: DataTypes.STRING, defaultValue: 'ACTIVE' }
    }, {
        tableName: 'hrms_employee_loans',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
