module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_departments', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        department_code: { type: DataTypes.STRING, allowNull: false },
        department_name: { type: DataTypes.STRING, allowNull: false },
        active: { type: DataTypes.BOOLEAN, defaultValue: true }
    }, {
        tableName: 'hrms_departments',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
