// src/middleware/webhook-auth.middleware.js

/**
 * Middleware to verify requests using a shared secret header.
 */
const verifyWebhookSecret = (req, res, next) => {
    const secret = req.headers['x-webhook-secret'];
    const expectedSecret = process.env.WEBHOOK_SECRET;

    if (!expectedSecret) {
        console.error("WEBHOOK_SECRET is not set in environment variables");
        return res.status(500).json({ success: false, message: "Internal server config error" });
    }

    if (!secret || secret !== expectedSecret) {
        return res.status(401).json({
            success: false,
            message: "Unauthorized: Invalid webhook secret",
        });
    }

    next();
};

module.exports = {
    verifyWebhookSecret,
};
