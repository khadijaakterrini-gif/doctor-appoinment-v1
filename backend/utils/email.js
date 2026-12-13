const nodemailer = require('nodemailer');
const logger = require('./logger');

const sendOtpEmail = async (toEmail, otp) => {
  try {
    const transporter = nodemailer.createTransport({
      service: 'gmail',
      auth: {
        user: process.env.GMAIL_USER,
        pass: process.env.GMAIL_APP_PASSWORD,
      },
    });

    const mailOptions = {
      from: process.env.GMAIL_USER,
      to: toEmail,
      subject: 'Your Verification OTP',
      text: `Your OTP for registration is: ${otp}. It is valid for 10 minutes.`,
    };

    await transporter.sendMail(mailOptions);
    logger.info(`OTP sent successfully to ${toEmail}`);
  } catch (error) {
    logger.error(`Error sending email to ${toEmail}: ${error.message}`);
    throw error;
  }
};

module.exports = { sendOtpEmail };
