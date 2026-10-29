module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_attendance_logs', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        employee_id: { type: DataTypes.INTEGER, allowNull: false },
        attendance_date: { type: DataTypes.DATEONLY, allowNull: false },
        action_type: { type: DataTypes.STRING, allowNull: false },
        payload: { type: DataTypes.JSONB, defaultValue: {} },
        created_by: { type: DataTypes.INTEGER }
    }, {
        tableName: 'hrms_attendance_logs',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
