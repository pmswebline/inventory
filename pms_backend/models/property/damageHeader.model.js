module.exports = (sequelize, DataTypes) => {
    const DamageHeader = sequelize.define('damage_headers', {
        damage_no: DataTypes.STRING,
        damage_date: DataTypes.DATEONLY,
        total_value: DataTypes.DECIMAL(12, 2),
        status: DataTypes.STRING,
        outlet_id: DataTypes.INTEGER,
        created_by: DataTypes.INTEGER
    }, {
        tableName: 'damage_headers',
        timestamps: false
    });

    DamageHeader.associate = (models) => {
        DamageHeader.hasMany(models.damage_items, {
            foreignKey: 'damage_id',
            as: 'items'
        });
    };

    return DamageHeader;
};
