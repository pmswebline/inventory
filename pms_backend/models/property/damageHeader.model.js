module.exports = (sequelize, DataTypes) => {
    const DamageHeader = sequelize.define('damage_headers', {
        damage_no: DataTypes.STRING,
        damage_date: DataTypes.DATEONLY,
        total_value: DataTypes.DECIMAL(12, 2),
        status: DataTypes.STRING,
        approval_status: {
            type: DataTypes.STRING,
            defaultValue: 'PENDING'
        },
        outlet_id: DataTypes.INTEGER,
        created_by: DataTypes.INTEGER
    }, {
        tableName: 'damage_headers',
        timestamps: false
    });

    DamageHeader.associate = (models) => {
        DamageHeader.belongsTo(models.users, {
            foreignKey: 'created_by',
            as: 'creator'
        });
        DamageHeader.hasMany(models.damage_items, {
            foreignKey: 'damage_id',
            as: 'items'
        });
    };

    return DamageHeader;
};
