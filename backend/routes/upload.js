const express = require('express');
const multer = require('multer');
const cloudinary = require('../config/cloudinary');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// Use memory storage; we stream directly to Cloudinary
const upload = multer({ storage: multer.memoryStorage() });

router.post(
  '/',
  authMiddleware,
  upload.single('image'),
  async (req, res) => {
    try {
      if (!req.file) {
        return res.status(400).json({ message: 'No file uploaded' });
      }

      const stream = cloudinary.uploader.upload_stream(
        { folder: 'whatsapp_clone' },
        (error, result) => {
          if (error) {
            console.error('Cloudinary upload error:', error);
            return res.status(500).json({ message: 'Upload failed' });
          }

          return res.json({
            secure_url: result.secure_url,
            public_id: result.public_id,
          });
        }
      );

      stream.end(req.file.buffer);
    } catch (err) {
      console.error('Upload error:', err.message);
      return res.status(500).json({ message: 'Server error' });
    }
  }
);

module.exports = router;

