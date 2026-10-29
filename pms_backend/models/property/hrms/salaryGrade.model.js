module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_salary_grades', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        grade_code: { type: DataTypes.STRING, allowNull: false },
        grade_name: { type: DataTypes.STRING, allowNull: false },
        basic_salary: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        component_ids: { type: DataTypes.JSONB, defaultValue: [] },
        active: { type: DataTypes.BOOLEAN, defaultValue: true }
    }, {
        tableName: 'hrms_salary_grades',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
