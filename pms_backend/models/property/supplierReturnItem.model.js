module.exports = (sequelize, DataTypes) => {
    const supplier_return_items = sequelize.define('supplier_return_items', {
        return_id: DataTypes.INTEGER,
        grn_item_id: DataTypes.INTEGER,
        outlet_id: DataTypes.INTEGER,
        item_id: DataTypes.INTEGER,
        item_code: DataTypes.STRING,
        qty: DataTypes.DECIMAL(12, 2),
        rate: DataTypes.DECIMAL(12, 2),
        remarks: DataTypes.TEXT
    }, {
        tableName: 'supplier_return_items',
        timestamps: false
    });

    supplier_return_items.associate = (models) => {
        supplier_return_items.belongsTo(models.supplier_return_headers, {
            foreignKey: 'return_id',
            as: 'header'
        });

        supplier_return_items.belongsTo(models.goods_receipt_items, {
            foreignKey: 'grn_item_id',
            as: 'grn_item'
        });

        supplier_return_items.belongsTo(models.item_master, {
            foreignKey: 'item_id',
            as: 'item_master'
        });
    };

    return supplier_return_items;
};
