module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_leave_requests', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        employee_id: { type: DataTypes.INTEGER, allowNull: false },
        leave_type_id: { type: DataTypes.INTEGER },
        from_date: { type: DataTypes.DATEONLY, allowNull: false },
        to_date: { type: DataTypes.DATEONLY, allowNull: false },
        total_days: { type: DataTypes.DECIMAL(10, 2), defaultValue: 0 },
        status: { type: DataTypes.STRING, defaultValue: 'PENDING' },
        is_paid: { type: DataTypes.BOOLEAN, defaultValue: true },
        reason: { type: DataTypes.TEXT },
        approved_by: { type: DataTypes.INTEGER }
    }, {
        tableName: 'hrms_leave_requests',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
