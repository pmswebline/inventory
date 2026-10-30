const audit = require('../../services/audit.service');
const { QueryTypes } = require('sequelize');
exports.getSettings = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;

        const settings = await req.propertyDb.models.system_settings.findOne({
            where: { outlet_id }
        });

        // first time → defaults
        if (!settings) {
            console.log(outlet_id);
            return res.json({
                success: true,
                data: {
                    auto_reorder: true,
                    allow_negative_stock: false,
                    damage_approval_required: true,
                    enable_audit_log: true,
                    enable_notifications: true,
                    auto_print_on_save: false,
                    is_cloud_enabled: false
                }
            });

        }
        // console.log(settings);
        res.json({ success: true, data: settings });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.saveSettings = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const outlet_id = req.user.outlet_id;
        const user_id = req.user.id;

        const Model = req.propertyDb.models.system_settings;

        const existing = await Model.findOne({
            where: { outlet_id },
            transaction: t
        });

        const oldData = existing ? existing.toJSON() : null;

        const payload = {
            outlet_id,
            auto_reorder: req.body.auto_reorder,
            allow_negative_stock: req.body.allow_negative_stock,
            damage_approval_required: req.body.damage_approval_required,
            enable_audit_log: req.body.enable_audit_log,
            enable_notifications: req.body.enable_notifications ?? true,
            auto_print_on_save: req.body.auto_print_on_save,
            is_cloud_enabled: req.body.is_cloud_enabled
        };

        const [record] = await Model.upsert(payload, {
            transaction: t,
            returning: true
        });

        await audit.log({
            req,
            module: 'SYSTEM_SETTINGS',
            action: existing ? 'UPDATE' : 'CREATE',
            table: 'system_settings',
            recordId: record.id,
            old_data: oldData,
            new_data: record.toJSON(),
            outlet_id: req.user.outlet_id,
            user_id: req.user.id
        });


        await t.commit();
        res.json({ success: true, message: 'Settings saved successfully' });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.deleteTransactionalDataForOutlet = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const role = (req.user?.role || '').toUpperCase();
        if (role !== 'ADMIN') {
            await t.rollback();
            return res.status(403).json({
                success: false,
                message: 'Only ADMIN can delete transactional data.'
            });
        }

        const reason = String(req.body?.reason || '').trim();
        const confirmText = String(req.body?.confirm_text || '').trim().toLowerCase();
        if (!reason) {
            await t.rollback();
            return res.status(400).json({ success: false, message: 'Reason is required.' });
        }
        if (confirmText !== 'delete all data confirm') {
            await t.rollback();
            return res.status(400).json({
                success: false,
                message: 'Confirmation text mismatch. Type: delete all data confirm'
            });
        }

        const outlet_id = Number(req.user?.outlet_id);
        if (!Number.isSafeInteger(outlet_id) || outlet_id <= 0) {
            await t.rollback();
            return res.status(400).json({
                success: false,
                message: 'Missing outlet context'
            });
        }
        const deleted_by_admin = req.user.username || req.user.id || 'ADMIN';

        const countByQuery = async (sql, replacements) => {
            const row = await req.propertyDb.query(sql, {
                replacements,
                type: QueryTypes.SELECT,
                transaction: t
            });
            return Number(row?.[0]?.count || 0);
        };

        const deleteByQuery = async (sql, replacements) => {
            return req.propertyDb.query(sql, {
                replacements,
                type: QueryTypes.DELETE,
                transaction: t
            });
        };

        const counts = {};
        counts.request_items = await countByQuery(
            `SELECT COUNT(*)::int AS count
             FROM request_items ri
             JOIN request_headers rh ON rh.id = ri.request_id
             WHERE rh.outlet_id = :outlet_id`,
            { outlet_id }
        );
        await deleteByQuery(
            `DELETE FROM request_items ri
             USING request_headers rh
             WHERE ri.request_id = rh.id
               AND rh.outlet_id = :outlet_id`,
            { outlet_id }
        );

        counts.return_items = await countByQuery(
            `SELECT COUNT(*)::int AS count
             FROM return_items ri
             JOIN return_headers rh ON rh.id = ri.return_id
             WHERE rh.outlet_id = :outlet_id`,
            { outlet_id }
        );
        await deleteByQuery(
            `DELETE FROM return_items ri
             USING return_headers rh
             WHERE ri.return_id = rh.id
               AND rh.outlet_id = :outlet_id`,
            { outlet_id }
        );

        counts.issue_items = await countByQuery(
            `SELECT COUNT(*)::int AS count
             FROM issue_items ii
             JOIN issue_headers ih ON ih.id = ii.issue_id
             WHERE ih.outlet_id = :outlet_id`,
            { outlet_id }
        );
        await deleteByQuery(
            `DELETE FROM issue_items ii
             USING issue_headers ih
             WHERE ii.issue_id = ih.id
               AND ih.outlet_id = :outlet_id`,
            { outlet_id }
        );

        counts.damage_items = await countByQuery(
            `SELECT COUNT(*)::int AS count
             FROM damage_items di
             JOIN damage_headers dh ON dh.id = di.damage_id
             WHERE dh.outlet_id = :outlet_id`,
            { outlet_id }
        );
        await deleteByQuery(
            `DELETE FROM damage_items di
             USING damage_headers dh
             WHERE di.damage_id = dh.id
               AND dh.outlet_id = :outlet_id`,
            { outlet_id }
        );

        counts.purchase_order_items = await countByQuery(
            `SELECT COUNT(*)::int AS count
             FROM purchase_order_items poi
             JOIN purchase_orders po ON po.id = poi.po_id
             WHERE po.outlet_id = :outlet_id`,
            { outlet_id }
        );
        await deleteByQuery(
            `DELETE FROM purchase_order_items poi
             USING purchase_orders po
             WHERE poi.po_id = po.id
               AND po.outlet_id = :outlet_id`,
            { outlet_id }
        );

        counts.supplier_return_items = await countByQuery(
            `SELECT COUNT(*)::int AS count
             FROM supplier_return_items sri
             JOIN supplier_return_headers srh ON srh.id = sri.return_id
             WHERE srh.outlet_id = :outlet_id`,
            { outlet_id }
        );
        await deleteByQuery(
            `DELETE FROM supplier_return_items sri
             USING supplier_return_headers srh
             WHERE sri.return_id = srh.id
               AND srh.outlet_id = :outlet_id`,
            { outlet_id }
        );

        counts.goods_receipt_items = await countByQuery(
            `SELECT COUNT(*)::int AS count
             FROM goods_receipt_items gri
             JOIN goods_receipts gr ON gr.id = gri.grn_id
             WHERE gr.outlet_id = :outlet_id`,
            { outlet_id }
        );
        await deleteByQuery(
            `DELETE FROM goods_receipt_items gri
             USING goods_receipts gr
             WHERE gri.grn_id = gr.id
               AND gr.outlet_id = :outlet_id`,
            { outlet_id }
        );

        const directTables = [
            'supplier_payments',
            'supplier_bills',
            'stock_ledger',
            'system_notifications',
            'request_headers',
            'return_headers',
            'issue_headers',
            'damage_headers',
            'purchase_orders',
            'supplier_return_headers',
            'goods_receipts'
        ];

        for (const table of directTables) {
            counts[table] = await countByQuery(
                `SELECT COUNT(*)::int AS count FROM ${table} WHERE outlet_id = :outlet_id`,
                { outlet_id }
            );
            await deleteByQuery(
                `DELETE FROM ${table} WHERE outlet_id = :outlet_id`,
                { outlet_id }
            );
        }

        await audit.log({
            req,
            module: 'DATA_RESET',
            action: 'DELETE_TRANSACTIONAL_DATA',
            table: 'MULTIPLE_TRANSACTION_TABLES',
            oldData: null,
            newData: {
                outlet_id,
                deleted_by_admin,
                reason,
                confirm_text: 'delete all data confirm',
                deleted_counts: counts
            },
            outlet_id,
            user_id: req.user.id
        });

        await t.commit();
        return res.json({
            success: true,
            message: 'Transactional data deleted for current outlet. Master data is preserved.',
            data: {
                outlet_id,
                deleted_by_admin,
                reason,
                deleted_counts: counts
            }
        });
    } catch (err) {
        await t.rollback();
        return res.status(500).json({ success: false, error: err.message });
    }
};
