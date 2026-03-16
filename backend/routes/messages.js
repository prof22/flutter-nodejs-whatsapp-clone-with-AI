const express = require('express');
const messageController = require('../controllers/messageController');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// Fallback HTTP message send
router.post('/', authMiddleware, messageController.sendMessage);

module.exports = router;

