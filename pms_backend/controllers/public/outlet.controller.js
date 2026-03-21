
const bcrypt = require("bcryptjs");
const loadConfig = require("../../utils/decryptConfig");
const { touchClient } = require("../../modules/sheetService");
const { initClient } = require("../../modules/clientSetup");

exports.checkOutlet = async (req, res) => {
    const config = loadConfig();
    const outlet = await req.propertyDb.models.outlets.findOne({
        where: { is_active: true }
    });

    if (!outlet) {
        return res.json({
            success: true,
            exists: false,
            data: { outlet_id: 0, }
        });
    }
    await initClient(config, outlet);
    await touchClient();
    res.json({
        success: true,
        exists: true,
        data: outlet
    });
};

exports.createOutlet = async (req, res) => {

    try {

        const config = loadConfig();
        const { outlet_code, outlet_name, outlet_type } = req.body;

        // 1️⃣ Check outlet already exists
        const exists = await req.propertyDb.models.outlets.findOne({
            where: { outlet_code }
        });

        if (exists) {
            return res.status(400).json({
                success: false,
                message: 'Outlet already exists'
            });
        }

        // 2️⃣ Create outlet
        const outlet = await req.propertyDb.models.outlets.create({
            outlet_code,
            outlet_name,
            outlet_type,
            is_active: true
        });

        // 3️⃣ Check admin already exists
        const userCount = await req.propertyDb.models.users.count();
        if (userCount > 0) {
            return res.status(400).json({
                success: false,
                message: 'Admin already exists'
            });
        }

        // 4️⃣ Create ADMIN user (IMPORTANT FIX HERE)
        const hash = await bcrypt.hash('admin@123', 10);

        await req.propertyDb.models.users.create({
            outlet_id: outlet.id,   // ✅ FIXED
            username: 'admin',
            full_name: 'ADMIN',
            role: 'ADMIN',
            password_hash: hash,
            is_active: true
        });


        res.json({
            success: true,
            message: 'Outlet and Admin created successfully',
            data: {
                outlet_id: outlet.id,
                username: 'admin',
                default_password: 'admin@123'
            }
        });
        await initClient(config, outlet);

    } catch (err) {
        console.error(err);
        res.status(500).json({
            success: false,
            message: err.message
        });
    }
};


exports.createAdmin = async (req, res) => {
    const userCount = await req.propertyDb.models.users.count();
    if (userCount > 0) {
        return res.status(400).json({
            success: false,
            message: 'Admin already exists'
        });
    }

    const outlet = await req.propertyDb.models.outlets.findOne({
        where: { is_active: true }
    });

    if (!outlet) {
        return res.status(400).json({
            success: false,
            message: 'Create outlet first'
        });
    }

    const hash = await bcrypt.hash(req.body.password, 10);

    const user = await req.propertyDb.models.users.create({
        outlet_id: outlet.id,   // 🔥 AUTO ATTACHED
        username: req.body.username,
        full_name: req.body.full_name,
        role: 'ADMIN',
        password_hash: hash,
        is_active: true
    });

    res.json({
        success: true,
        message: 'Admin user created'
    });
};



