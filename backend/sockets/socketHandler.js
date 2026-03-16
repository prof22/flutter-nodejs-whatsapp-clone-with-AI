const jwt = require('jsonwebtoken');
const Chat = require('../models/Chat');
const Message = require('../models/Message');
const User = require('../models/User');

// In-memory map of userId -> socketId(s)
const onlineUsers = new Map();

const addUserSocket = (userId, socketId) => {
  const existing = onlineUsers.get(userId) || new Set();
  existing.add(socketId);
  onlineUsers.set(userId, existing);
};

const removeUserSocket = (userId, socketId) => {
  const existing = onlineUsers.get(userId);
  if (!existing) return;
  existing.delete(socketId);
  if (existing.size === 0) {
    onlineUsers.delete(userId);
  } else {
    onlineUsers.set(userId, existing);
  }
};

const handleSocketConnection = (io) => {
  io.on('connection', async (socket) => {
    try {
      const { token } = socket.handshake.auth || {};
      if (!token) {
        console.warn('Socket connection without token, disconnecting');
        socket.disconnect(true);
        return;
      }

      const decoded = jwt.verify(token, process.env.JWT_SECRET);
      const user = await User.findById(decoded.id);
      if (!user) {
        socket.disconnect(true);
        return;
      }

      socket.userId = user._id.toString();
      socket.join(`user:${socket.userId}`);

      // Mark user online
      addUserSocket(socket.userId, socket.id);
      user.online = true;
      await user.save();

      io.emit('user:online', { userId: socket.userId });

      // Join a chat room
      socket.on('chat:join', ({ chatId }) => {
        if (!chatId) return;
        socket.join(chatId);
      });

      // Leave a chat room
      socket.on('chat:leave', ({ chatId }) => {
        if (!chatId) return;
        socket.leave(chatId);
      });

      // Typing indicators
      socket.on('typing:start', ({ chatId }) => {
        if (!chatId) return;
        socket.to(chatId).emit('typing:start', {
          chatId,
          userId: socket.userId,
        });
      });

      socket.on('typing:stop', ({ chatId }) => {
        if (!chatId) return;
        socket.to(chatId).emit('typing:stop', {
          chatId,
          userId: socket.userId,
        });
      });

      // Send message through socket
      socket.on('message:send', async ({ chatId, content, imageUrl }) => {
        try {
          if (!chatId || (!content && !imageUrl)) return;

          const chat = await Chat.findById(chatId).populate('participants');
          if (!chat) return;

          const message = await Message.create({
            chat: chatId,
            sender: socket.userId,
            content,
            imageUrl,
            readBy: [socket.userId],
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

          io.to(chatId).emit('message:new', shaped);

          // Notify all participants to update their chat list
          chat.participants.forEach((p) => {
            io.to(`user:${p._id || p}`).emit('chat:update', {
              chatId,
              lastMessage: shaped,
            });
          });
        } catch (err) {
          console.error('Socket message send error:', err.message);
        }
      });

      socket.on('disconnect', async () => {
        try {
          if (!socket.userId) return;

          removeUserSocket(socket.userId, socket.id);

          // If no sockets left for this user, mark offline
          if (!onlineUsers.has(socket.userId)) {
            const userToUpdate = await User.findById(socket.userId);
            if (userToUpdate) {
              userToUpdate.online = false;
              userToUpdate.lastSeen = new Date();
              await userToUpdate.save();
            }
            io.emit('user:offline', { userId: socket.userId });
          }
        } catch (err) {
          console.error('Socket disconnect error:', err.message);
        }
      });
    } catch (err) {
      console.error('Socket connection error:', err.message);
      socket.disconnect(true);
    }
  });
};

module.exports = handleSocketConnection;

