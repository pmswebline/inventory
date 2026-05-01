module.exports = (sequelize, DataTypes) => {
    return sequelize.define('system_settings', {
        outlet_id: {
            type: DataTypes.INTEGER,
            allowNull: false
        },

        auto_reorder: {
            type: DataTypes.BOOLEAN,
            defaultValue: true
        },

        allow_negative_stock: {
            type: DataTypes.BOOLEAN,
            defaultValue: false
        },

        is_cloud_enabled: {
            type: DataTypes.BOOLEAN,
            defaultValue: false
        },

        damage_approval_required: {
            type: DataTypes.BOOLEAN,
            defaultValue: true
        },

        enable_audit_log: {
            type: DataTypes.BOOLEAN,
            defaultValue: true
        },

        enable_notifications: {
            type: DataTypes.BOOLEAN,
            defaultValue: true
        },

        auto_print_on_save: {
            type: DataTypes.BOOLEAN,
            defaultValue: false
        }
    }, {
        tableName: 'system_settings',
        timestamps: true,
        createdAt: 'created_at',
        updatedAt: 'updated_at',
        indexes: [{ unique: true, fields: ['outlet_id'] }]
    });
};
