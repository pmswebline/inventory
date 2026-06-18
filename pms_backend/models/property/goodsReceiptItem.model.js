module.exports = (sequelize, DataTypes) => {
    const goods_receipt_items = sequelize.define('goods_receipt_items', {
        grn_id: DataTypes.INTEGER,
        outlet_id: DataTypes.INTEGER,
        item_id: DataTypes.INTEGER,
        item_code: DataTypes.STRING,
        item_name: DataTypes.STRING,
        brand: DataTypes.STRING,
        unit: DataTypes.STRING,
        qty: DataTypes.DECIMAL(12, 2),
        rate: DataTypes.DECIMAL(12, 2),
        tax: DataTypes.DECIMAL(5, 2),
        amount: DataTypes.DECIMAL(12, 2),
        gst_amount: DataTypes.DECIMAL(12, 2),
        expiry_date: DataTypes.DATEONLY,
        status: {
            type: DataTypes.STRING,
            defaultValue: 'CLOSED'
        }
    }, {
        tableName: 'goods_receipt_items',
        timestamps: false
    });
    goods_receipt_items.associate = (models) => {

        goods_receipt_items.belongsTo(models.goods_receipts, {
            foreignKey: 'grn_id',
            as: 'grn'
        });

        goods_receipt_items.belongsTo(models.item_master, {
            foreignKey: 'item_id',
            as: 'item_master'
        });

    };
    return goods_receipt_items;
};
