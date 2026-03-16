const express = require('express');
const chatController = require('../controllers/chatController');
const messageController = require('../controllers/messageController');
const authMiddleware = require('../middleware/authMiddleware');

const router = express.Router();

// Get all chats for current user
router.get('/', authMiddleware, chatController.getUserChats);

// Ensure one-to-one chat exists with another user
router.post('/ensure', authMiddleware, chatController.ensureChat);

// Messages in a chat (matches Flutter ApiService)
router.get('/:chatId/messages', authMiddleware, messageController.getChatMessages);
router.post('/:chatId/messages', authMiddleware, messageController.sendChatMessage);

module.exports = router;

