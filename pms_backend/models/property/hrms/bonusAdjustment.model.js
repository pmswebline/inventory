module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_bonus_adjustments', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        employee_id: { type: DataTypes.INTEGER },
        salary_grade_id: { type: DataTypes.INTEGER },
        adjustment_type: { type: DataTypes.STRING, allowNull: false },
        amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        percentage: { type: DataTypes.DECIMAL(10, 2), defaultValue: 0 },
        effective_month: { type: DataTypes.INTEGER },
        effective_year: { type: DataTypes.INTEGER },
        status: { type: DataTypes.STRING, defaultValue: 'PENDING' },
        reason: { type: DataTypes.TEXT },
        approved_by: { type: DataTypes.INTEGER }
    }, {
        tableName: 'hrms_bonus_adjustments',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
