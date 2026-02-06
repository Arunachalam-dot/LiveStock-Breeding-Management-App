const MasterService = require('../services/master.service');

class MasterController {
    // Species
    static async getAllSpecies(req, res) {
        try {
            const data = await MasterService.getAllSpecies();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async createSpecies(req, res) {
        try {
            const data = await MasterService.createSpecies(req.body);
            res.status(201).json({ success: true, message: 'Species created', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async updateSpecies(req, res) {
        try {
            const data = await MasterService.updateSpecies(req.params.id, req.body);
            res.status(200).json({ success: true, message: 'Species updated', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async deleteSpecies(req, res) {
        try {
            await MasterService.deleteSpecies(req.params.id);
            res.status(200).json({ success: true, message: 'Species deleted' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    // Breeds
    static async addBreed(req, res) {
        try {
            const data = await MasterService.addBreed(req.params.id, req.body); // id is species_id
            res.status(201).json({ success: true, message: 'Breed added', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async updateBreed(req, res) {
        try {
            const data = await MasterService.updateBreed(req.params.id, req.body);
            res.status(200).json({ success: true, message: 'Breed updated', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async deleteBreed(req, res) {
        try {
            await MasterService.deleteBreed(req.params.id);
            res.status(200).json({ success: true, message: 'Breed deleted' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    // Calving Periods
    static async getAllCalvingPeriods(req, res) {
        try {
            const data = await MasterService.getAllCalvingPeriods();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async createCalvingPeriod(req, res) {
        try {
            const data = await MasterService.createCalvingPeriod(req.body);
            res.status(201).json({ success: true, message: 'Configuration created', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async updateCalvingPeriod(req, res) {
        try {
            const data = await MasterService.updateCalvingPeriod(req.params.id, req.body);
            res.status(200).json({ success: true, message: 'Configuration updated', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async deleteCalvingPeriod(req, res) {
        try {
            await MasterService.deleteCalvingPeriod(req.params.id);
            res.status(200).json({ success: true, message: 'Configuration deleted' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    // Straw Types
    static async getAllStrawTypes(req, res) {
        try {
            const data = await MasterService.getAllStrawTypes();
            res.status(200).json({ success: true, data });
        } catch (err) {
            res.status(500).json({ success: false, message: err.message });
        }
    }

    static async createStrawType(req, res) {
        try {
            const data = await MasterService.createStrawType(req.body);
            res.status(201).json({ success: true, message: 'Straw type created', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async updateStrawType(req, res) {
        try {
            const data = await MasterService.updateStrawType(req.params.id, req.body);
            res.status(200).json({ success: true, message: 'Straw type updated', data });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }

    static async deleteStrawType(req, res) {
        try {
            await MasterService.deleteStrawType(req.params.id);
            res.status(200).json({ success: true, message: 'Straw type deleted' });
        } catch (err) {
            res.status(400).json({ success: false, message: err.message });
        }
    }
}

module.exports = MasterController;
