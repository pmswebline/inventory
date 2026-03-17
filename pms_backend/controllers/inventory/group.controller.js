exports.create = async (req, res) => {
    try {
        const outlet_id = req.user.outlet_id;
        const { group_name } = req.body;

        const group = await req.propertyDb.models.item_groups.create({
            outlet_id,
            group_name,
            is_active: true
        });

        res.json({ success: true, data: group });

    } catch (err) {
        res.status(500).json({ success: false, error: err.message });
    }
};

exports.getAll = async (req, res) => {
    const outlet_id = req.user.outlet_id;

    const data = await req.propertyDb.models.item_groups.findAll({
        where: { outlet_id, is_active: true },
        order: [['group_name', 'ASC']]
    });

    res.json({ success: true, data });
};

exports.update = async (req, res) => {
    await req.propertyDb.models.item_groups.update(
        { group_name: req.body.group_name },
        { where: { id: req.params.id } }
    );

    res.json({ success: true });
};

exports.delete = async (req, res) => {
    await req.propertyDb.models.item_groups.update(
        { is_active: false },
        { where: { id: req.params.id } }
    );

    res.json({ success: true });
};
