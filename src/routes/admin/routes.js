const express = require('express');
const router = express.Router();
const AdminController = require('../../controllers/admin.controller');

router.get('/dashboard-stats', AdminController.getDashboardStats);
router.get('/pending-approvals', AdminController.getPendingApprovals);
router.get('/pending-approvals/:id', AdminController.getUserDetails);
router.post('/approve-user', AdminController.approveUser);
router.get('/active-users', AdminController.getActiveUsers);
router.get('/revoked-users', AdminController.getRevokedUsers);

// Overall Data Dashboard
router.get('/overall/doctors', AdminController.getOverallDoctors);
router.get('/overall/animals', AdminController.getOverallAnimals);
router.get('/overall/farmers', AdminController.getOverallFarmers);

module.exports = router;
