const express = require('express');
const router = express.Router();
const MasterController = require('../../controllers/master.controller');
const { protect, restrictTo } = require('../../middleware/auth.middleware');

// Species & Breeds
router.get('/species', MasterController.getAllSpecies);
router.post('/species', protect, restrictTo('admin'), MasterController.createSpecies);
router.put('/species/:id', protect, restrictTo('admin'), MasterController.updateSpecies);
router.delete('/species/:id', protect, restrictTo('admin'), MasterController.deleteSpecies);

router.post('/species/:id/breed', protect, restrictTo('admin'), MasterController.addBreed);
router.put('/breed/:id', protect, restrictTo('admin'), MasterController.updateBreed);
router.delete('/breed/:id', protect, restrictTo('admin'), MasterController.deleteBreed);

// Calving Periods
router.get('/calving-periods', MasterController.getAllCalvingPeriods);
router.post('/calving-periods', protect, restrictTo('admin'), MasterController.createCalvingPeriod);
router.put('/calving-periods/:id', protect, restrictTo('admin'), MasterController.updateCalvingPeriod);
router.delete('/calving-periods/:id', protect, restrictTo('admin'), MasterController.deleteCalvingPeriod);

// Straw Types
router.get('/straw-types', MasterController.getAllStrawTypes);
router.post('/straw-types', protect, restrictTo('admin'), MasterController.createStrawType);
router.put('/straw-types/:id', protect, restrictTo('admin'), MasterController.updateStrawType);
router.delete('/straw-types/:id', protect, restrictTo('admin'), MasterController.deleteStrawType);

module.exports = router;
