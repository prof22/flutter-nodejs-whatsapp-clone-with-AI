const Chat = require('../models/Chat');
const Message = require('../models/Message');

// Fallback HTTP endpoint for sending a message (non-socket)
exports.sendMessage = async (req, res) => {
  try {
    const userId = req.user._id;
    const { chatId, content, imageUrl } = req.body;

    if (!chatId) {
      return res.status(400).json({ message: 'chatId is required' });
    }

    if (!content && !imageUrl) {
      return res
        .status(400)
        .json({ message: 'Either content or imageUrl is required' });
    }

    const chat = await Chat.findById(chatId).populate('participants');
    if (!chat) {
      return res.status(404).json({ message: 'Chat not found' });
    }

    const message = await Message.create({
      chat: chatId,
      sender: userId,
      content,
      imageUrl,
      readBy: [userId],
    });

    chat.lastMessage = message._id;
    await chat.save();

    const populatedMessage = await Message.findById(message._id)
      .populate('sender', 'name profilePic')
      .lean();

    const shaped = {
      id: populatedMessage._id,
      _id: populatedMessage._id,
      chatId: populatedMessage.chat,
      senderId: populatedMessage.sender?._id ?? populatedMessage.sender,
      sender: populatedMessage.sender,
      content: populatedMessage.imageUrl
        ? populatedMessage.imageUrl
        : populatedMessage.content || '',
      type: populatedMessage.imageUrl ? 'image' : 'text',
      createdAt: populatedMessage.createdAt,
      isRead: false,
    };

    // Emit socket events
    if (req.io) {
      req.io.to(chatId).emit('message:new', shaped);
      chat.participants.forEach((p) => {
        req.io.to(`user:${p._id || p}`).emit('chat:update', {
          chatId,
          lastMessage: shaped,
        });
      });
    }

    return res.status(201).json(shaped);
  } catch (err) {
    console.error('Send message error:', err.message);
    return res.status(500).json({ message: 'Server error' });
  }
};

// GET /api/chats/:chatId/messages
exports.getChatMessages = async (req, res) => {
  try {
    const { chatId } = req.params;
    if (!chatId) {
      return res.status(400).json({ message: 'chatId is required' });
    }

    const chat = await Chat.findById(chatId);
    if (!chat) {
      return res.status(404).json({ message: 'Chat not found' });
    }

    const messages = await Message.find({ chat: chatId })
      .sort({ createdAt: 1 })
      .populate('sender', 'name profilePic')
      .lean();

    // Shape the payload to be frontend-friendly
    const shaped = messages.map((m) => ({
      id: m._id,
      _id: m._id,
      chatId: m.chat,
      senderId: m.sender?._id ?? m.sender,
      sender: m.sender,
      content: m.imageUrl ? m.imageUrl : m.content || '',
      type: m.imageUrl ? 'image' : 'text',
      createdAt: m.createdAt,
      isRead: Array.isArray(m.readBy) && m.readBy.length > 1,
    }));

    return res.json(shaped);
  } catch (err) {
    console.error('Get messages error:', err.message);
    return res.status(500).json({ message: 'Server error' });
  }
};

// POST /api/chats/:chatId/messages (matches Flutter's current ApiService paths)
exports.sendChatMessage = async (req, res) => {
  try {
    const userId = req.user._id;
    const { chatId } = req.params;
    const { content, type, imageUrl } = req.body;

    if (!chatId) {
      return res.status(400).json({ message: 'chatId is required' });
    }

    const isImage = type === 'image' || !!imageUrl;
    const finalImageUrl = isImage ? (imageUrl || content) : undefined;
    const finalContent = isImage ? undefined : content;

    if (!finalContent && !finalImageUrl) {
      return res.status(400).json({ message: 'content is required' });
    }

    const chat = await Chat.findById(chatId).populate('participants');
    if (!chat) {
      return res.status(404).json({ message: 'Chat not found' });
    }

    const message = await Message.create({
      chat: chatId,
      sender: userId,
      content: finalContent,
      imageUrl: finalImageUrl,
      readBy: [userId],
    });

    chat.lastMessage = message._id;
    await chat.save();

    const populatedMessage = await Message.findById(message._id)
      .populate('sender', 'name profilePic')
      .lean();

    const shaped = {
      id: populatedMessage._id,
      _id: populatedMessage._id,
      chatId: populatedMessage.chat,
      senderId: populatedMessage.sender?._id ?? populatedMessage.sender,
      sender: populatedMessage.sender,
      content: populatedMessage.imageUrl
        ? populatedMessage.imageUrl
        : populatedMessage.content || '',
      type: populatedMessage.imageUrl ? 'image' : 'text',
      createdAt: populatedMessage.createdAt,
      isRead: false,
    };

    // Emit socket events
    if (req.io) {
      req.io.to(chatId).emit('message:new', shaped);
      chat.participants.forEach((p) => {
        req.io.to(`user:${p._id || p}`).emit('chat:update', {
          chatId,
          lastMessage: shaped,
        });
      });
    }

    return res.status(201).json(shaped);
  } catch (err) {
    console.error('Send chat message error:', err.message);
    return res.status(500).json({ message: 'Server error' });
  }
};


