module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_attendance_records', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        employee_id: { type: DataTypes.INTEGER, allowNull: false },
        attendance_date: { type: DataTypes.DATEONLY, allowNull: false },
        status: { type: DataTypes.STRING, allowNull: false },
        in_time: { type: DataTypes.STRING },
        out_time: { type: DataTypes.STRING },
        shift_start: { type: DataTypes.STRING },
        shift_end: { type: DataTypes.STRING },
        required_minutes: { type: DataTypes.INTEGER, defaultValue: 0 },
        worked_minutes: { type: DataTypes.INTEGER, defaultValue: 0 },
        overtime_minutes: { type: DataTypes.INTEGER, defaultValue: 0 },
        less_minutes: { type: DataTypes.INTEGER, defaultValue: 0 },
        leave_type_id: { type: DataTypes.INTEGER },
        holiday_name: { type: DataTypes.STRING },
        remarks: { type: DataTypes.TEXT },
        finalized: { type: DataTypes.BOOLEAN, defaultValue: false }
    }, {
        tableName: 'hrms_attendance_records',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
