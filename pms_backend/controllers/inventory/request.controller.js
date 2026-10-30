const audit = require('../../services/audit.service');
const { Op } = require('sequelize');
const { buildDocumentNumber } = require('../../services/numbering.service');

const normalizeItemStatus = (status, fallback = 'OPEN') => {
    const value = String(status || fallback).toUpperCase();
    return ['OPEN', 'PARTIAL', 'CLOSED'].includes(value) ? value : fallback;
};

exports.createRequest = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const {
            department,
            request_date,
            status,
            items
        } = req.body;

        const outlet_id = req.user.outlet_id;
        const user_id = req.user.user_id || req.user.id;
        const requestNumber = await buildDocumentNumber(req.propertyDb, {
            outlet_id,
            outletCode: req.outlet_code || req.user?.outlet_code,
            module: 'REQUEST',
            date: request_date,
            transaction: t
        });

        // 1️⃣ Create header
        const header = await req.propertyDb.models.request_headers.create({
            request_no: requestNumber.number,
            department,
            request_date,
            open_request_no: requestNumber.number,
            status,
            approval_status: 'PENDING',
            outlet_id,
            created_by: user_id
        }, { transaction: t });

        // 2️⃣ Create items
        for (const it of items) {
            await req.propertyDb.models.request_items.create({
                request_id: header.id,
                outlet_id,
                item_id: it.item_id,
                item_code: it.code,
                qty: it.qty,
                rate: it.rate,
                tax: it.tax,
                status: normalizeItemStatus(it.status, 'OPEN')
            }, { transaction: t });
        }

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'REQUEST',
            title: 'New Item Request',
            message: `Request #${header.id} created`,
            type: 'INFO',
            entity_id: header.id
        }, { transaction: t });

        await audit.log({
            req,
            module: 'request_item',
            action: 'CREATE_REQUEST',
            table: 'request_headers',
            recordId: header.id,
            newData: header.toJSON()
        }, { transaction: t });


        await t.commit();
        res.json({
            success: true,
            message: 'Request saved successfully',
            data: {
                request_no: requestNumber.number
            }
        });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.getNextRequestNo = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const preview = await buildDocumentNumber(req.propertyDb, {
            outlet_id,
            outletCode: req.outlet_code || req.user?.outlet_code,
            module: 'REQUEST'
        });

        res.json({
            success: true,
            data: preview.number
        });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};


exports.updateRequest = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const outlet_id = req.user.outlet_id;
        const user_id = req.user.id;

        const header = await req.propertyDb.models.request_headers.findOne({
            where: { id, outlet_id }
        });

        if (!header) {
            return res.status(404).json({ success: false, message: 'Request not found' });
        }

        const oldData = header.toJSON();

        await header.update(req.body, { transaction: t });

        await req.propertyDb.models.audit_logs.create({
            user_id,
            outlet_id: outlet_id,
            module: 'REQUEST',
            action: 'UPDATE',
            table_name: 'request_headers',
            record_id: header.id,
            old_data: oldData,
            new_data: header.toJSON()
        }, { transaction: t });

        await t.commit();
        res.json({ success: true, message: 'Request updated' });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.updateRequestItem = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const { qty, rate } = req.body;
        const user_id = req.user.id;

        const item = await req.propertyDb.models.request_items.findOne({
            where: {
                id,
                outlet_id: req.user.outlet_id
            }
        });

        if (!item) {
            return res.status(404).json({ success: false, message: 'Item not found' });
        }

        const oldData = item.toJSON();

        await item.update({ qty, rate }, { transaction: t });

        await req.propertyDb.models.audit_logs.create({
            user_id,
            outlet_id: req.user.outlet_id,
            module: 'REQUEST',
            action: 'UPDATE_ITEM',
            table_name: 'request_items',
            record_id: item.id,
            old_data: oldData,
            new_data: item.toJSON()
        }, { transaction: t });

        await t.commit();
        res.json({ success: true });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.deleteRequestItem = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const user_id = req.user.id;

        const item = await req.propertyDb.models.request_items.findOne({
            where: {
                id,
                outlet_id: req.user.outlet_id
            }
        });

        if (!item) {
            return res.status(404).json({ success: false });
        }

        const oldData = item.toJSON();

        await item.destroy({ transaction: t });

        await req.propertyDb.models.audit_logs.create({
            user_id,
            outlet_id: req.user.outlet_id,
            module: 'REQUEST',
            action: 'DELETE_ITEM',
            table_name: 'request_items',
            record_id: id,
            old_data: oldData
        }, { transaction: t });

        await t.commit();
        res.json({ success: true });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};
exports.cancelRequest = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const outlet_id = req.user.outlet_id;
        const user_id = req.user.id;

        const header = await req.propertyDb.models.request_headers.findOne({
            where: { id, outlet_id }
        });

        if (!header) {
            return res.status(404).json({ success: false });
        }

        if (String(header.status || '').toUpperCase() === 'CANCELLED') {
            return res.status(400).json({
                success: false,
                message: 'Request already cancelled'
            });
        }

        const issuedCount = await req.propertyDb.models.issue_headers.count({
            where: {
                outlet_id,
                open_request_no: id,
                status: {
                    [Op.ne]: 'CANCELLED'
                }
            },
            transaction: t
        });

        if (issuedCount > 0) {
            return res.status(400).json({
                success: false,
                message: 'Cannot cancel request because items are already issued.'
            });
        }

        const oldData = header.toJSON();

        await header.update({ status: 'CANCELLED' }, { transaction: t });

        await req.propertyDb.models.audit_logs.create({
            user_id,
            outlet_id,
            module: 'REQUEST',
            action: 'CANCEL',
            table_name: 'request_headers',
            record_id: header.id,
            old_data: oldData,
            new_data: { status: 'CANCELLED' }
        }, { transaction: t });

        await t.commit();
        res.json({ success: true, message: 'Request cancelled' });

    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.listRequests = async (req, res) => {
    try {
        const data = await req.propertyDb.models.request_headers.findAll({
            where: {
                outlet_id: req.user.outlet_id,
                approval_status: 'APPROVED',
                status: {
                    [Op.notIn]: ['CLOSED', 'CANCELLED']
                }
            },
            order: [['created_at', 'DESC']]
        });

        res.json({ success: true, data });
    }

    catch (err) {
        res.status(500).json({
            success: false,
            message: err.message
        });
    }
};

exports.listRequestsForApproval = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { status, from_date, to_date } = req.query;

        const where = { outlet_id };
        where.status = { [Op.ne]: 'CANCELLED' };

        if (status) {
            where.approval_status = status.toUpperCase();
        }

        if (from_date && to_date) {
            where.request_date = {
                [Op.between]: [from_date, to_date]
            };
        }

        const data = await req.propertyDb.models.request_headers.findAll({
            where,
            order: [['request_date', 'DESC']],
            include: [
                {
                    model: req.propertyDb.models.request_items,
                    as: 'items',
                    include: [{
                        model: req.propertyDb.models.item_master,
                        as: 'item_master',
                        attributes: ['item_name', 'unit', 'brand']
                    }]
                }
            ]
        });

        res.json({ success: true, data });
    } catch (err) {
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.updateRequestApproval = async (req, res) => {
    const t = await req.propertyDb.transaction();
    try {
        const { id } = req.params;
        const { approval_status } = req.body;
        const outlet_id = req.user.outlet_id;

        const header = await req.propertyDb.models.request_headers.findOne({
            where: { id, outlet_id }
        });

        if (!header) {
            return res.status(404).json({ success: false, message: 'Request not found' });
        }

        const nextStatus = String(approval_status || '').toUpperCase();
        if (!['APPROVED', 'REJECTED', 'PENDING'].includes(nextStatus)) {
            return res.status(400).json({ success: false, message: 'Invalid approval status' });
        }

        await header.update({ approval_status: nextStatus }, { transaction: t });

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'REQUEST',
            title: `Request ${nextStatus}`,
            message: `Request #${header.id} ${nextStatus.toLowerCase()}`,
            type: nextStatus === 'APPROVED' ? 'SUCCESS' : 'WARNING',
            entity_id: header.id
        }, { transaction: t });

        await t.commit();
        res.json({ success: true });
    } catch (err) {
        await t.rollback();
        res.status(500).json({ success: false, message: err.message });
    }
};

exports.getRequestsByDate = async (req, res) => {
    try {

        const { date } = req.query;
        const outlet_id = req.user.outlet_id;

        const data = await req.propertyDb.models.request_headers.findAll({
            where: {
                outlet_id,
                request_date: date,
                status: {
                    [Op.ne]: 'CANCELLED'
                }
            },
            attributes: ['id', 'request_no', 'department', 'request_date', 'status', 'created_by'],
            include: [{
                model: req.propertyDb.models.users,
                as: 'creator',
                attributes: ['full_name', 'username']
            }],
            order: [['created_at', 'DESC']]
        });

        res.json({
            success: true,
            data
        });

    } catch (err) {

        res.status(500).json({
            success: false,
            message: err.message
        });

    }
};

exports.modifyRequest = async (req, res) => {

    const t = await req.propertyDb.transaction();

    try {

        const { id } = req.params;
        const { department, items } = req.body;

        const outlet_id = req.user.outlet_id;
        const user_id = req.user.user_id || req.user.id;

        const header = await req.propertyDb.models.request_headers.findOne({
            where: { id, outlet_id }
        });

        if (!header) {
            return res.status(404).json({ success: false });
        }

        if (header.status === 'CLOSED') {
            return res.status(400).json({
                success: false,
                message: 'Request closed'
            });
        }

        /// UPDATE DEPARTMENT
        await header.update({ department }, { transaction: t });


        /// GET EXISTING ITEMS
        const existingItems = await req.propertyDb.models.request_items.findAll({
            where: { request_id: id, outlet_id },
            transaction: t
        });

        const existingIds = existingItems.map(i => i.id);
        const incomingIds = items.map(i => i.id).filter(i => i);


        /// DELETE REMOVED ITEMS
        const deleteIds = existingIds.filter(id => !incomingIds.includes(id));

        if (deleteIds.length > 0) {

            await req.propertyDb.models.request_items.destroy({
                where: {
                    id: deleteIds
                },
                transaction: t
            });

        }


        /// UPDATE EXISTING ITEMS
        for (const item of items) {

            await req.propertyDb.models.request_items.update(
                {
                    qty: item.qty,
                    rate: item.rate,
                    status: normalizeItemStatus(item.status, 'OPEN')
                },
                {
                    where: { id: item.id },
                    transaction: t
                }
            );

        }

        await req.propertyDb.models.system_notifications.create({
            outlet_id: req.user.outlet_id,
            module: 'REQUEST',
            title: 'Item Request Modified',
            message: `Request #${id} was modified`,
            type: 'WARNING',
            entity_id: id
        }, { transaction: t });

        await req.propertyDb.models.audit_logs.create({
            user_id,
            outlet_id,
            module: 'REQUEST',
            action: 'MODIFY',
            table_name: 'request_headers',
            record_id: header.id,
            new_data: { department, items }
        }, { transaction: t });

        await t.commit();

        res.json({
            success: true,
            message: 'Request modified successfully'
        });

    } catch (err) {

        await t.rollback();

        res.status(500).json({
            success: false,
            message: err.message
        });

    }

};


exports.getRequestDetails = async (req, res) => {
    const { id } = req.params;

    const header = await req.propertyDb.models.request_headers.findOne({
        where: {
            id,
            outlet_id: req.user.outlet_id
        },
        include: [{
            model: req.propertyDb.models.request_items,
            as: 'items',
            include: [{
                model: req.propertyDb.models.item_master,
                as: 'item_master',
                attributes: ['item_name', 'unit', 'brand']
            }]
        }, {
            model: req.propertyDb.models.users,
            as: 'creator',
            attributes: ['full_name', 'username']
        }]
    });

    if (!header) {
        return res.status(404).json({ success: false, message: 'Not found' });
    }

    res.json({ success: true, data: header });
};
