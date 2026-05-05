const UploadService = require('../services/upload.service');

class UploadController {
    static async uploadFile(req, res) {
        try {
            if (!req.file) {
                return res.status(400).json({
                    success: false,
                    message: 'No file uploaded',
                });
            }

            const url = await UploadService.uploadFile(req.file);

            res.status(200).json({
                success: true,
                data: {
                    url,
                },
            });
        } catch (err) {
            console.log(err);
            res.status(500).json({
                success: false,
                message: err.message,
            });
        }
    }
}

module.exports = UploadController;
