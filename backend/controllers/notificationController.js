const prisma = require('../utils/db');
const logger = require('../utils/logger');

const getNotifications = async (req, res) => {
  try {
    const notifications = await prisma.notification.findMany({
      where: { userId: req.user.userId },
      orderBy: { createdAt: 'desc' },
      take: 100,
    });
    const unreadCount = notifications.filter((n) => !n.isRead).length;
    res.json({ notifications, unreadCount });
  } catch (err) {
    logger.error(`Get notifications error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const markRead = async (req, res) => {
  const { id } = req.params;

  try {
    const notification = await prisma.notification.findUnique({ where: { id: Number(id) } });
    if (!notification || notification.userId !== req.user.userId) {
      return res.status(404).json({ error: 'Notification not found' });
    }

    await prisma.notification.update({
      where: { id: Number(id) },
      data: { isRead: true },
    });
    res.json({ message: 'Notification marked as read' });
  } catch (err) {
    logger.error(`Mark notification read error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const markAllRead = async (req, res) => {
  try {
    await prisma.notification.updateMany({
      where: { userId: req.user.userId, isRead: false },
      data: { isRead: true },
    });
    res.json({ message: 'All notifications marked as read' });
  } catch (err) {
    logger.error(`Mark all notifications read error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

module.exports = { getNotifications, markRead, markAllRead };
