module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_salary_components', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        component_code: { type: DataTypes.STRING, allowNull: false },
        component_name: { type: DataTypes.STRING, allowNull: false },
        component_type: { type: DataTypes.STRING, allowNull: false },
        calculation_type: { type: DataTypes.STRING, defaultValue: 'AMOUNT' },
        amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        percentage: { type: DataTypes.DECIMAL(10, 2), defaultValue: 0 },
        active: { type: DataTypes.BOOLEAN, defaultValue: true }
    }, {
        tableName: 'hrms_salary_components',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
