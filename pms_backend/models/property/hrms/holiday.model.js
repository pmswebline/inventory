module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_holidays', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        holiday_name: { type: DataTypes.STRING, allowNull: false },
        holiday_date: { type: DataTypes.DATEONLY, allowNull: false },
        is_paid: { type: DataTypes.BOOLEAN, defaultValue: true },
        applies_to: { type: DataTypes.STRING, defaultValue: 'ALL' },
        notes: { type: DataTypes.TEXT },
        active: { type: DataTypes.BOOLEAN, defaultValue: true }
    }, {
        tableName: 'hrms_holidays',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
