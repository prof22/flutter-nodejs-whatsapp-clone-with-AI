const Chat = require('../models/Chat');
const Message = require('../models/Message');

// Get chats for the logged-in user with last message populated
exports.getUserChats = async (req, res) => {
  try {
    const userId = req.user._id;

    const chats = await Chat.find({
      participants: userId,
    })
      .sort({ updatedAt: -1 })
      .populate({
        path: 'participants',
        select: 'name email profilePic online lastSeen',
      })
      .populate({
        path: 'lastMessage',
        populate: { path: 'sender', select: 'name profilePic' },
      });

    return res.json(chats);
  } catch (err) {
    console.error('Get chats error:', err.message);
    return res.status(500).json({ message: 'Server error' });
  }
};

// Ensure a one-to-one chat exists between two users
exports.ensureChat = async (req, res) => {
  try {
    const userId = req.user._id;
    const { otherUserId } = req.body;

    if (!otherUserId) {
      return res.status(400).json({ message: 'otherUserId is required' });
    }

    let chat = await Chat.findOne({
      participants: { $all: [userId, otherUserId] },
    });

    if (!chat) {
      chat = await Chat.create({
        participants: [userId, otherUserId],
      });

      // Notify participants via socket
      const populatedChat = await Chat.findById(chat._id).populate({
        path: 'participants',
        select: 'name email profilePic online lastSeen',
      });

      if (req.io) {
        [userId, otherUserId].forEach((pId) => {
          req.io.to(`user:${pId}`).emit('chat:new', populatedChat);
        });
      }
    }

    return res.status(201).json(chat);
  } catch (err) {
    console.error('Ensure chat error:', err.message);
    return res.status(500).json({ message: 'Server error' });
  }
};

