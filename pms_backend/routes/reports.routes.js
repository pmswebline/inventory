const router = require('express').Router();
const auth = require('../middlewares/auth.middleware');
const license = require('../middlewares/license.middleware');

const dashboard = require('../controllers/report/dashboard.controller');
const stockIn = require('../controllers/report/stockInReport.controller');
const stockOut = require('../controllers/report/stockReport.controller');
const balance = require('../controllers/report/stockBalance.controller');
const damage = require('../controllers/report/damageReport.controller');
const closing = require('../controllers/report/closingReport.controller');
const expiry = require('../controllers/report/expiryReport.controller');
const purCtrl = require('../controllers/inventory/purchaseOrder.controller');
const returnCtrl = require('../controllers/report/returnReport.controller');
const requestCtrl = require('../controllers/report/requestReport.controller');
const dmgCtrl = require('../controllers/report/damageReportsummery.controller');
const supplierReturn = require('../controllers/report/supplierReturnReport.controller');
const stockLedger = require('../controllers/report/stockLedgerReport.controller');



router.use(auth, license('REPORTS'));


router.get('/inventory-dashboard', dashboard.inventoryDashboard);
router.get('/purchase-orders', purCtrl.getPurchaseOrderReport);
router.get('/return', returnCtrl.getReturnReport);
router.get('/request', requestCtrl.getRequestReport);
router.get('/stock-in', stockIn.getStockInReport);
router.get('/stock-out', stockOut.getStockOutReport);
router.get('/stock-balance', balance.getStockBalance);
router.get('/damage', damage.getDamageReport);
router.get('/closing', closing.getClosingReport);
router.get('/dmgsummery', dmgCtrl.getDamageReport);
router.get('/expiry', expiry.getExpiryReport);
router.get('/supplier-return', supplierReturn.getSupplierReturnReport);
router.get('/stock-ledger', stockLedger.getStockLedgerReport);

module.exports = router;
