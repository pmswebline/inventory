module.exports = (sequelize, DataTypes) => {
    return sequelize.define('hrms_employees', {
        outlet_id: { type: DataTypes.INTEGER, allowNull: false },
        user_id: { type: DataTypes.INTEGER, allowNull: true },
        employee_code: { type: DataTypes.STRING, allowNull: false },
        employee_name: { type: DataTypes.STRING, allowNull: false },
        father_name: { type: DataTypes.STRING },
        dob: { type: DataTypes.DATEONLY },
        phone: { type: DataTypes.STRING },
        email: { type: DataTypes.STRING },
        join_date: { type: DataTypes.DATEONLY },
        designation_id: { type: DataTypes.INTEGER },
        department_id: { type: DataTypes.INTEGER },
        designation: { type: DataTypes.STRING },
        department: { type: DataTypes.STRING },
        city: { type: DataTypes.STRING },
        state: { type: DataTypes.STRING },
        pincode: { type: DataTypes.STRING },
        bank_name: { type: DataTypes.STRING },
        ifsc: { type: DataTypes.STRING },
        bank_account: { type: DataTypes.STRING },
        epf_no: { type: DataTypes.STRING },
        pan_no: { type: DataTypes.STRING },
        aadhar_no: { type: DataTypes.STRING },
        salary_grade_id: { type: DataTypes.INTEGER },
        shift_id: { type: DataTypes.INTEGER },
        leave_policy_id: { type: DataTypes.INTEGER },
        loan_limit: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        salary_amount: { type: DataTypes.DECIMAL(14, 2), defaultValue: 0 },
        address: { type: DataTypes.TEXT },
        status: { type: DataTypes.STRING, defaultValue: 'ACTIVE' }
    }, {
        tableName: 'hrms_employees',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at'
    });
};
