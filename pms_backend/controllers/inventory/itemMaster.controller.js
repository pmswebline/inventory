const audit = require('../../services/audit.service');
const { Op } = require('sequelize');


exports.createItem = async (req, res) => {
    try {
        const {
            item_code,
            item_name,
            item_group,
            sub_category,
            brand,
            unit,
            rate,
            opening_balance,
            min_level,
            max_level,
            stockable,
            tax
        } = req.body;

        const outlet_id = req.user.outlet_id;

        const item = await req.propertyDb.models.item_master.create({
            outlet_id,
            item_code,
            item_name,
            item_group,
            sub_category,
            brand,
            unit,
            rate,
            opening_rate: rate,
            opening_balance,
            min_level,
            max_level,
            stockable,
            is_active: true,
            tax
        });


        await audit.log({
            req,
            module: 'ITEM_MASTER',
            action: 'CREATE',
            table: 'item_master',
            recordId: item.id,
            old_data: item.id,
            new_data: item.toJSON(),
            outlet_id: req.user.outlet_id,
            user_id: req.user.id
        });

        res.json({ success: true, data: item });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.canImportItems = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;

        const [receiptCount, requestCount, issueCount] = await Promise.all([
            req.propertyDb.models.goods_receipts.count({ where: { outlet_id } }),
            req.propertyDb.models.request_headers.count({ where: { outlet_id } }),
            req.propertyDb.models.issue_headers.count({ where: { outlet_id } })
        ]);

        const totalRecords = receiptCount + requestCount + issueCount;
        res.json({
            success: true,
            canImport: totalRecords === 0
        });
    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.bulkImportItems = async (req, res) => {
    const t = await req.propertyDb.transaction();

    try {
        const outlet_id = req.user.outlet_id;
        if (!outlet_id) {
            await t.rollback();
            return res.status(400).json({
                success: false,
                message: 'Missing outlet context'
            });
        }
        const items = req.body;

        // Check if items already exist
        const [receiptCount, requestCount, issueCount] = await Promise.all([
            req.propertyDb.models.goods_receipts.count({ where: { outlet_id } }),
            req.propertyDb.models.request_headers.count({ where: { outlet_id } }),
            req.propertyDb.models.issue_headers.count({ where: { outlet_id } })
        ]);

        const totalRecords = receiptCount + requestCount + issueCount;

        if (totalRecords > 0) {
            return res.status(400).json({
                success: false,
                message: 'Import allowed only on first setup'
            });
        }

        await req.propertyDb.models.item_master.destroy({
            where: { outlet_id },
            transaction: t
        });
        // Local caches to prevent duplicate database queries and errors within the same import payload
        const groupCache = {};
        const brandCache = {};
        const subCatCache = {};

        for (const row of items) {

            // 1. Handle Brand Verification/Creation
            if (row.brand) {
                const brandName = row.brand.trim();
                if (!brandCache[brandName]) {
                    const [brand] = await req.propertyDb.models.brands.findOrCreate({
                        where: { outlet_id, brand_name: brandName },
                        defaults: { is_active: true },
                        transaction: t
                    });
                    brandCache[brandName] = brand;
                }
            }

            // 2. Handle Item Group Verification/Creation
            let currentGroupId = null;
            if (row.item_group) {
                const groupName = row.item_group.trim();
                if (!groupCache[groupName]) {
                    const [group] = await req.propertyDb.models.item_groups.findOrCreate({
                        where: { outlet_id, group_name: groupName },
                        defaults: { is_active: true },
                        transaction: t
                    });
                    groupCache[groupName] = group;
                }
                // We need this ID to link the subcategory to the correct group!
                currentGroupId = groupCache[groupName].id;
            }

            // 3. Handle Subcategory Verification/Creation
            if (row.sub_category && currentGroupId) {
                const subCatName = row.sub_category.trim();
                const subCatKey = `${currentGroupId}_${subCatName}`;

                if (!subCatCache[subCatKey]) {
                    const [subCat] = await req.propertyDb.models.item_subcategories.findOrCreate({
                        where: { outlet_id, group_id: currentGroupId, subcategory_name: subCatName },
                        defaults: { is_active: true },
                        transaction: t
                    });
                    subCatCache[subCatKey] = subCat;
                }
            }

            // 4. Create the Item Master record
            await req.propertyDb.models.item_master.create({
                outlet_id,
                item_code: row.item_code,
                item_name: row.item_name,
                item_group: row.item_group,
                sub_category: row.sub_category,
                brand: row.brand,
                unit: row.unit,
                rate: parseFloat(row.rate) || 0,
                opening_rate: parseFloat(row.rate) || 0,
                tax: parseInt(row.tax) || 0,
                opening_balance: parseFloat(row.opening_balance) || 0,
                min_level: parseInt(row.min_level) || 0,
                max_level: parseInt(row.max_level) || 0,
                stockable: row.stockable === true || row.stockable === 'YES',
                is_active: true
            }, { transaction: t });
        }

        await t.commit();

        res.json({ success: true, message: 'Items, groups, brands, and subcategories imported successfully!' });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.getItems = async (req, res) => {
    try {
        const { q } = req.query;
        const outlet_id = req.user.outlet_id;

        const where = {
            outlet_id,
            is_active: true
        };

        if (q) {
            if (q && q.trim() !== '') {
                const search = q.trim();

                where[Op.or] = [
                    { item_code: { [Op.iLike]: `%${search}%` } },
                    { item_name: { [Op.iLike]: `%${search}%` } },
                    { item_group: { [Op.iLike]: `%${search}%` } },
                    { sub_category: { [Op.iLike]: `%${search}%` } },
                    { brand: { [Op.iLike]: `%${search}%` } }
                ];
            }

        }

        const items = await req.propertyDb.models.item_master.findAll({
            where,
            order: [['item_name', 'ASC']]
        });

        res.json({ success: true, data: items });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.getItemById = async (req, res) => {
    try {
        const { id } = req.params;
        const outlet_id = req.user.outlet_id;

        const item = await req.propertyDb.models.item_master.findOne({
            where: { id, outlet_id }
        });

        if (!item) {
            return res.status(404).json({
                success: false,
                message: 'Item not found'
            });
        }

        res.json({ success: true, data: item });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.updateItem = async (req, res) => {
    try {
        const id = req.params.id;
        const outlet_id = req.user.outlet_id;

        const item = await req.propertyDb.models.item_master.findOne({
            where: { id, outlet_id }
        });

        if (!item) {
            return res.status(404).json({ success: false, message: 'Item not found' });
        }

        const oldData = item.toJSON();

        await item.update(req.body);

        await audit.log({
            req,
            module: 'ITEM_MASTER',
            action: 'UPDATE',
            table: 'item_master',
            recordId: item.id,
            old_data: oldData,
            new_data: item.toJSON(),
            outlet_id: req.user.outlet_id,
            user_id: req.user.id
        });


        res.json({ success: true, data: item });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};
exports.deleteItem = async (req, res) => {
    try {
        const id = req.params.id;
        const outlet_id = req.user.outlet_id;

        const item = await req.propertyDb.models.item_master.findOne({
            where: { id, outlet_id }
        });

        if (!item) {
            return res.status(404).json({ success: false, code: 404 });
        }

        await item.update({ is_active: false });



        await audit.log({
            req,
            module: 'ITEM_MASTER',
            action: 'DEACTIVATE',
            table: 'item_master',
            recordId: item.id,
            old_data: { is_active: true },
            new_data: { is_active: false },
            outlet_id: req.user.outlet_id,
            user_id: req.user.id
        });


        res.json({ success: true, message: 'Item deactivated' });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }


};

exports.getNextItemCode = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;

        const last = await req.propertyDb.models.item_master.findOne({
            where: { outlet_id },
            order: [['id', 'DESC']],
            attributes: ['item_code'],
        });

        let nextNum = 1;

        if (last?.item_code) {
            const num = parseInt(last.item_code.replace(/[^\d]/g, '')) || 0;
            nextNum = num + 1;
        }

        res.json({
            success: true,
            data: `item${nextNum}`,
        });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};
