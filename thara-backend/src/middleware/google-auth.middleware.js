// src/middleware/google-auth.middleware.js
const { OAuth2Client } = require('google-auth-library');
const client = new OAuth2Client();

/**
 * Middleware to verify OIDC token from Google Cloud Tasks.
 */
const verifyGoogleToken = async (req, res, next) => {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
        return res.status(401).json({
            success: false,
            message: 'No OIDC token provided',
        });
    }

    const idToken = authHeader.split(' ')[1];
    const audience = process.env.WORKER_CALLBACK_URL; // The audience is the URL of the worker endpoint

    try {
        const ticket = await client.verifyIdToken({
            idToken,
            audience,
        });
        const payload = ticket.getPayload();

        // You can additionally check if the email belongs to your service account
        // if (payload.email !== process.env.GOOGLE_CLOUD_SERVICE_ACCOUNT_EMAIL) { ... }

        req.googleUser = payload;
        next();
    } catch (error) {
        console.error('OIDC token verification failed:', error);
        return res.status(401).json({
            success: false,
            message: 'Invalid OIDC token',
        });
    }
};

module.exports = {
    verifyGoogleToken,
};
