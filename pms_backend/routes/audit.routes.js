const router = require('express').Router();
const auth = require('../middlewares/auth.middleware');
const license = require('../middlewares/license.middleware');
const ctrl = require('../controllers/report/audit.controller');

router.use(auth, license('REPORTS'));
router.use((req, res, next) => {
    if ((req.user?.role || '').toUpperCase() !== 'ADMIN') {
        return res.status(403).json({
            success: false,
            message: 'Only ADMIN can view audit logs.'
        });
    }
    next();
});

router.get('/', ctrl.auditReport);

module.exports = router;
