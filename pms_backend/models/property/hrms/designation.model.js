module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_designations', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        designation_code: { type: DataTypes.STRING, allowNull: false },
        designation_name: { type: DataTypes.STRING, allowNull: false },
        active: { type: DataTypes.BOOLEAN, defaultValue: true }
    }, {
        tableName: 'hrms_designations',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
