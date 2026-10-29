module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_shifts', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        shift_code: { type: DataTypes.STRING, allowNull: false },
        shift_name: { type: DataTypes.STRING, allowNull: false },
        weekdays: { type: DataTypes.JSONB, defaultValue: [] },
        start_time: { type: DataTypes.STRING },
        end_time: { type: DataTypes.STRING },
        break_minutes: { type: DataTypes.INTEGER, defaultValue: 0 },
        required_hours: { type: DataTypes.DECIMAL(10, 2), defaultValue: 8 },
        overtime_after_hours: { type: DataTypes.DECIMAL(10, 2), defaultValue: 8 },
        half_day_hours: { type: DataTypes.DECIMAL(10, 2), defaultValue: 4 },
        active: { type: DataTypes.BOOLEAN, defaultValue: true }
    }, {
        tableName: 'hrms_shifts',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
