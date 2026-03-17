const bcrypt = require("bcryptjs");
const jwt = require('../../utils/jwt.util');
const audit = require('../../services/audit.service');
exports.login = async (req, res) => {
    const { username, password, role } = req.body;
    const db = req.propertyDb;

    const user = await db.models.users.findOne({
        where: { username }
    });

    if (!user || !user.is_active) {
        return res.status(401).json({
            success: false,
            message: 'Invalid user'
        });
    }


    if (user.role !== role) {
        return res.status(401).json({
            success: false,
            message: 'Invalid role selected'
        });
    }

    const ok = await bcrypt.compare(password, user.password_hash);

    if (!ok) {
        return res.status(401).json({
            success: false,
            message: 'Wrong password'
        });
    }

    let permissions = [];

    if (user.role === 'ADMIN') {
        permissions = ['*'];
    } else {
        const perms = await db.models.user_permissions.findAll({
            where: { user_id: user.id }
        });

        permissions = perms.map(p => p.perm_key);
    }

    const token = jwt.sign({
        user_id: user.id,
        outlet_id: user.outlet_id,
        role: user.role,
        permissions
    });

    await audit.log({
        req,
        module: 'AUTH',
        action: 'LOGIN',
        table: 'users',
        recordId: user.id,
        newData: { username: user.username },
        outlet_id: user.outlet_id,
        user_id: user.id
    });

    await user.update({ last_login: new Date() });

    const property = await db.models.property_info.findOne({
        where: { outlet_id: user.outlet_id },
        attributes: ['property_name']
    });

    res.json({
        success: true,
        token,
        user: {
            username: user.username,
            name: user.full_name,
            role: user.role,
            mobile: user.mobile,
            property_name: property?.property_name || '',
            permissions
        }
    });
};
