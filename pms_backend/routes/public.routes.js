const router = require('express').Router();
const ctrl = require('../controllers/public/propertyInfo.controller');
const { verifyOutletForRecovery, executeFullSystemRecovery } = require('../controllers/public/recoveryController');
const outletCtrl = require('../controllers/public/outlet.controller');
const { checkSystemUpdate } = require('../controllers/public/updateController');

router.post('/outlet/check', outletCtrl.checkOutlet);
router.post('/outlet', outletCtrl.createOutlet);
// router.post('/create-admin', outletCtrl.createAdmin);
router.get('/property-info', ctrl.getPropertyInfo);
router.post('/recovery/verify', verifyOutletForRecovery);
router.post('/recovery/execute', executeFullSystemRecovery);
router.post('/system/check-update', checkSystemUpdate);



module.exports = router;
