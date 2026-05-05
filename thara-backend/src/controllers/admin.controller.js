const AdminService = require('../services/admin.service');

class AdminController {
    static async getDashboardStats(req, res) {
        try {
            const data = await AdminService.getDashboardStats();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async getUserDetails(req, res) {
        try {
            const data = await AdminService.getUserDetails(req.params.id);
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(404).json({ success: false, message: err.message });
        }
    }

    static async getPendingApprovals(req, res) {
        try {
            const data = await AdminService.getPendingApprovals();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async approveUser(req, res) {
        try {
            const { user_id, action, rejection_reason } = req.body;
            if (!user_id || !action) throw new Error('user_id and action are required');

            const result = await AdminService.approveUser(user_id, action, rejection_reason);
            res.status(200).json({ success: true, message: result.message });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async getActiveUsers(req, res) {
        try {
            const data = await AdminService.getActiveUsers();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async getRevokedUsers(req, res) {
        try {
            const data = await AdminService.getRevokedUsers();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async getOverallDoctors(req, res) {
        try {
            const data = await AdminService.getOverallDoctors();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async getOverallAnimals(req, res) {
        try {
            const data = await AdminService.getOverallAnimals();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async getOverallFarmers(req, res) {
        try {
            const data = await AdminService.getOverallFarmers();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }
}

module.exports = AdminController;
