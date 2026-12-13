const prisma = require('./db');
const logger = require('./logger');

const createNotification = async (userId, title, message) => {
  try {
    await prisma.notification.create({
      data: { userId, title, message },
    });
  } catch (err) {
    logger.error(`Failed to create notification for user ${userId}: ${err.message}`);
  }
};

module.exports = { createNotification };
