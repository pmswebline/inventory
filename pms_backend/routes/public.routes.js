const router = require('express').Router();
const ctrl = require('../controllers/public/propertyInfo.controller');

const outletCtrl = require('../controllers/public/outlet.controller');

router.get('/outlet/check', outletCtrl.checkOutlet);
router.post('/outlet', outletCtrl.createOutlet);
router.post('/create-admin', outletCtrl.createAdmin);
router.get('/property-info', ctrl.getPropertyInfo);

module.exports = router;
