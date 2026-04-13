module.exports = (sequelize, DataTypes) => {
    const supplier_return_headers = sequelize.define('supplier_return_headers', {
        return_no: DataTypes.STRING,
        grn_id: DataTypes.INTEGER,
        supplier_id: DataTypes.INTEGER,
        return_date: DataTypes.DATEONLY,
        outlet_id: DataTypes.INTEGER,
        status: DataTypes.STRING,
        created_by: DataTypes.INTEGER
    }, {
        tableName: 'supplier_return_headers',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: false
    });

    supplier_return_headers.associate = (models) => {
        supplier_return_headers.hasMany(models.supplier_return_items, {
            foreignKey: 'return_id',
            as: 'items'
        });

        supplier_return_headers.belongsTo(models.goods_receipts, {
            foreignKey: 'grn_id',
            as: 'grn'
        });

        supplier_return_headers.belongsTo(models.supplier_master, {
            foreignKey: 'supplier_id',
            as: 'supplier'
        });
    };

    return supplier_return_headers;
};
