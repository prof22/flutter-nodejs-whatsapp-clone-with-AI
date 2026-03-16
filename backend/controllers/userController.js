const User = require('../models/User');

// GET /api/users - list all users except current (for starting chats)
exports.listUsers = async (req, res) => {
  try {
    const me = req.user._id;

    const users = await User.find({ _id: { $ne: me } })
      .select('name email profilePic online lastSeen')
      .sort({ name: 1 })
      .lean();

    return res.json(
      users.map((u) => ({
        id: u._id,
        _id: u._id,
        name: u.name,
        email: u.email,
        profilePic: u.profilePic,
        online: u.online,
        lastSeen: u.lastSeen,
      }))
    );
  } catch (err) {
    console.error('List users error:', err.message);
    return res.status(500).json({ message: 'Server error' });
  }
};

