module.exports = (sequelize, DataTypes) => {

    const purchase_item = sequelize.define('purchase_order_items', {
        po_id: DataTypes.INTEGER,
        outlet_id: DataTypes.INTEGER,
        item_id: DataTypes.INTEGER,
        item_code: DataTypes.STRING,
        item_name: DataTypes.STRING,
        brand: DataTypes.STRING,
        unit: DataTypes.STRING,
        qty: DataTypes.DECIMAL(12, 2),
        rate: DataTypes.DECIMAL(12, 2),
        amount: DataTypes.DECIMAL(12, 2),
        department: DataTypes.STRING,
        tax: {
            type: DataTypes.INTEGER,
            defaultValue: 0
        },
        status: {
            type: DataTypes.STRING,
            defaultValue: 'OPEN'
        },

    }, {
        tableName: 'purchase_order_items',
        timestamps: false
    });

    purchase_item.associate = (models) => {
        purchase_item.belongsTo(models.purchase_orders, {
            foreignKey: 'po_id',
            as: 'purchase_order'
        });
        purchase_item.belongsTo(models.item_master, {
            foreignKey: 'item_id',
            as: 'item_master'
        });
    };

    return purchase_item;
};
