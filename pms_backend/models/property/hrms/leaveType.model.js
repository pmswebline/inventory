module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_leave_types', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        leave_code: { type: DataTypes.STRING, allowNull: false },
        leave_name: { type: DataTypes.STRING, allowNull: false },
        is_paid: { type: DataTypes.BOOLEAN, defaultValue: true },
        quota_days: { type: DataTypes.DECIMAL(10, 2), defaultValue: 0 },
        carry_forward: { type: DataTypes.BOOLEAN, defaultValue: false },
        active: { type: DataTypes.BOOLEAN, defaultValue: true }
    }, {
        tableName: 'hrms_leave_types',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
