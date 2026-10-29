module.exports = (sequelize, DataTypes) => {

    console.log({
        response: "itemamster___"
    })

    const ItemMaster = sequelize.define(
        'item_master',
        {
            id: {
                type: DataTypes.INTEGER,
                primaryKey: true,
                autoIncrement: true
            },

            outlet_id: {
                type: DataTypes.INTEGER,
                allowNull: false
            },

            item_code: {
                type: DataTypes.STRING(30),
                allowNull: false
            },

            item_name: {
                type: DataTypes.STRING(150),
                allowNull: false
            },

            item_group: {
                type: DataTypes.STRING(100),
                allowNull: false
            },

            sub_category: {
                type: DataTypes.STRING(100),
                allowNull: false
            },

            brand: {
                type: DataTypes.STRING(100)
            },

            unit: {
                type: DataTypes.STRING(20),
                allowNull: false
            },

            rate: {
                type: DataTypes.DECIMAL(12, 2),
                defaultValue: 0
            },
            opening_rate: {
                type: DataTypes.DECIMAL(12, 2),
                defaultValue: 0
            },
            tax: {
                type: DataTypes.INTEGER,
                defaultValue: 0
            },

            opening_balance: {
                type: DataTypes.DECIMAL(12, 2),
                defaultValue: 0
            },

            min_level: {
                type: DataTypes.INTEGER,
                defaultValue: 0
            },

            max_level: {
                type: DataTypes.INTEGER,
                defaultValue: 0
            },

            stockable: {
                type: DataTypes.BOOLEAN,
                defaultValue: true
            },

            is_active: {
                type: DataTypes.BOOLEAN,
                defaultValue: true
            },

            created_at: {
                type: DataTypes.DATE,
                defaultValue: DataTypes.NOW
            },

            updated_at: {
                type: DataTypes.DATE,
                defaultValue: DataTypes.NOW
            }
        },
        {
            tableName: 'item_master',
            timestamps: true,
            createdAt: 'created_at',
            updatedAt: 'updated_at',

            indexes: [
                {
                    unique: true,
                    fields: ['outlet_id', 'item_code']
                },
                {
                    fields: ['item_name']
                },
                {
                    fields: ['item_group']
                },
                {
                    fields: ['sub_category']
                },
                {
                    fields: ['is_active']
                }
            ]
        }
    );
    ItemMaster.associate = (models) => {
        ItemMaster.hasMany(models.issue_items, {
            foreignKey: 'item_id',
            as: 'issue_items'
        });

        ItemMaster.hasMany(models.damage_items, {
            foreignKey: 'item_id',
            as: 'damage_items'
        });

    };





    return ItemMaster;
};
