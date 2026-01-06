const { S3Client, PutObjectCommand, GetObjectCommand } = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');
const path = require('path');

class UploadService {
    constructor() {
        this.s3Client = new S3Client({
            region: process.env.AWS_REGION || 'ap-south-1',
            credentials: {
                accessKeyId: process.env.AWS_ACCESS_KEY_ID,
                secretAccessKey: process.env.AWS_SECRET_ACCESS_KEY,
            },
        });
        this.bucketName = process.env.AWS_BUCKET_NAME || 'thara-nutrition-bucket';
    }

    // Upload file (Private)
    async uploadFile(file) {
        try {
            const fileExtension = path.extname(file.originalname);
            const uniqueSuffix = `${Date.now()}-${Math.round(Math.random() * 1e9)}`;
            const fileName = `uploads/${uniqueSuffix}${fileExtension}`;

            const command = new PutObjectCommand({
                Bucket: this.bucketName,
                Key: fileName,
                Body: file.buffer,
                ContentType: file.mimetype,
                // No ACL provided defaults to private (or bucket settings). 
                // Explicitly ensuring no public-read here.
            });

            await this.s3Client.send(command);

            // Return ONLY the S3 Key
            return fileName;
        } catch (err) {
            console.error('S3 Upload Error:', err);
            // Throw the specific error message to help debugging
            throw new Error(`Failed to upload file: ${err}`);
        }
    }

    // Generate Presigned URL
    async getSignedUrl(key) {
        try {
            if (!key) return null;

            // Check if it's already a full URL (legacy support)
            if (key.startsWith('http')) return key;

            const command = new GetObjectCommand({
                Bucket: this.bucketName,
                Key: key,
            });

            // Expires in 60 minutes (3600 seconds)
            const url = await getSignedUrl(this.s3Client, command, { expiresIn: 3600 });
            return url;
        } catch (err) {
            console.error('Presign Error:', err);
            return null;
        }
    }
}

module.exports = new UploadService();
