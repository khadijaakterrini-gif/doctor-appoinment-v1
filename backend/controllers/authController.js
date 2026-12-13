const bcrypt = require('bcrypt');
const jwt = require('jsonwebtoken');
const prisma = require('../utils/db');
const { sendOtpEmail } = require('../utils/email');
const logger = require('../utils/logger');

const generateOtp = () => Math.floor(100000 + Math.random() * 900000).toString();

const register = async (req, res) => {
  const {
    role, email, password, name,
    dob, specialty,
    phone, gender, symptoms,
    licenseNumber, experienceYears, location,
    hospital, area, consultationFee, bio
  } = req.body;

  if (!email || !password || !role || !name) {
    return res.status(400).json({ error: 'Missing required fields' });
  }

  try {
    const existingUser = await prisma.user.findUnique({ where: { email } });
    if (existingUser) {
      return res.status(400).json({ error: 'Email already exists' });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const otp = generateOtp();
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000); // 10 mins

    await prisma.$transaction(async (tx) => {
      const user = await tx.user.create({
        data: {
          email,
          password: hashedPassword,
          role
        }
      });

      if (role === 'patient') {
        await tx.patient.create({
          data: {
            userId: user.id,
            name,
            dob: dob || null,
            phone: phone || null,
            gender: gender || null,
            symptoms: symptoms || null
          }
        });
      } else if (role === 'doctor') {
        const fullLocation = location || (hospital && area ? `${hospital}, ${area}` : (hospital || area || null));
        await tx.doctor.create({
          data: {
            userId: user.id,
            name,
            specialty: specialty || 'General Physician',
            phone: phone || null,
            licenseNumber: licenseNumber || null,
            experienceYears: experienceYears ? parseInt(experienceYears) : null,
            location: fullLocation,
            hospital: hospital || null,
            area: area || null,
            consultationFee: consultationFee ? parseFloat(consultationFee) : 1000,
            bio: bio || `${specialty || 'General Practitioner'} with dedicated patient care.`
          }
        });

        // Add default time slots for newly registered doctor
        const defaultTimeSlots = [
          { day: 'Monday', startTime: '09:00', endTime: '13:00' },
          { day: 'Monday', startTime: '16:00', endTime: '20:00' },
          { day: 'Wednesday', startTime: '09:00', endTime: '13:00' },
          { day: 'Wednesday', startTime: '16:00', endTime: '20:00' },
          { day: 'Friday', startTime: '10:00', endTime: '14:00' },
          { day: 'Saturday', startTime: '15:00', endTime: '19:00' },
        ];
        await tx.timeSlot.createMany({
          data: defaultTimeSlots.map((slot) => ({
            doctorId: user.id,
            day: slot.day,
            startTime: slot.startTime,
            endTime: slot.endTime,
          })),
        });
      } else if (role !== 'admin') {
        throw new Error(`Unknown role: ${role}`);
      }

      await tx.otp.upsert({
        where: { email },
        update: { otp, expiresAt },
        create: { email, otp, expiresAt }
      });
    });

    try {
      await sendOtpEmail(email, otp);
      res.status(200).json({ message: 'Registration initiated. OTP sent to email.' });
    } catch (emailErr) {
      res.status(500).json({ error: 'User created, but failed to send OTP email.' });
    }
  } catch (err) {
    logger.error(`Register exception: ${err.message}`);
    res.status(500).json({ error: 'Server error' });
  }
};

const verifyOtp = async (req, res) => {
  const { email, otp } = req.body;

  if (!email || !otp) {
    return res.status(400).json({ error: 'Email and OTP are required' });
  }

  try {
    const otpRecord = await prisma.otp.findFirst({
      where: { email, otp }
    });

    if (!otpRecord) {
      return res.status(400).json({ error: 'Invalid OTP' });
    }

    if (new Date() > otpRecord.expiresAt) {
      return res.status(400).json({ error: 'OTP has expired' });
    }

    const user = await prisma.user.update({
      where: { email },
      data: { isVerified: true },
      select: { id: true, email: true, role: true, doctor: { select: { name: true } }, patient: { select: { name: true } } }
    });

    await prisma.otp.delete({ where: { email } });

    const name = user.doctor?.name || user.patient?.name || user.email.split('@')[0];

    const token = jwt.sign(
      { userId: user.id, email: user.email, role: user.role },
      process.env.JWT_SECRET || 'secret',
      { expiresIn: '24h' }
    );

    res.status(200).json({ message: 'Verification successful', token, user: { id: user.id, email: user.email, role: user.role, name } });
  } catch (err) {
    logger.error(`Error verifying OTP: ${err.message}`);
    return res.status(500).json({ error: 'Internal server error' });
  }
};

const login = async (req, res) => {
  const { email, password } = req.body;

  if (!email || !password) {
    return res.status(400).json({ error: 'Email and password are required' });
  }

  try {
    const user = await prisma.user.findUnique({
      where: { email },
      include: { doctor: { select: { name: true } }, patient: { select: { name: true } } }
    });

    if (!user) {
       return res.status(400).json({ error: 'Invalid credentials' });
    }

    if (!user.isVerified) {
       return res.status(401).json({ error: 'Account not verified. Please verify OTP first.' });
    }

    const isMatch = await bcrypt.compare(password, user.password);

    if (!isMatch) {
       return res.status(400).json({ error: 'Incorrect password' });
    }

    const name = user.doctor?.name || user.patient?.name || user.email.split('@')[0];

    const token = jwt.sign(
      { userId: user.id, email: user.email, role: user.role },
      process.env.JWT_SECRET || 'secret',
      { expiresIn: '24h' }
    );

    res.status(200).json({ message: 'Login successful', token, user: { id: user.id, email: user.email, role: user.role, name } });
  } catch (err) {
    logger.error(`Login error: ${err.message}`);
    return res.status(500).json({ error: 'Internal server error' });
  }
};

const forgotPassword = async (req, res) => {
  const { email } = req.body;
  if (!email) {
    return res.status(400).json({ error: 'Email is required' });
  }

  try {
    const user = await prisma.user.findUnique({ where: { email }, select: { id: true } });

    if (!user) {
      return res.status(200).json({ message: 'If the email exists, an OTP has been sent.' });
    }

    const otp = generateOtp();
    const expiresAt = new Date(Date.now() + 10 * 60 * 1000);

    await prisma.otp.upsert({
      where: { email },
      update: { otp, expiresAt },
      create: { email, otp, expiresAt }
    });

    try {
      await sendOtpEmail(email, otp);
      res.status(200).json({ message: 'If the email exists, an OTP has been sent.' });
    } catch (emailErr) {
      res.status(500).json({ error: 'Failed to send OTP email.' });
    }
  } catch (err) {
    logger.error(`Error finding user for forgot password: ${err.message}`);
    return res.status(500).json({ error: 'Internal server error' });
  }
};

const resetPassword = async (req, res) => {
  const { email, otp, newPassword } = req.body;

  if (!email || !otp || !newPassword) {
    return res.status(400).json({ error: 'Email, OTP, and new password are required' });
  }

  try {
    const otpRecord = await prisma.otp.findFirst({
      where: { email, otp }
    });

    if (!otpRecord) {
      return res.status(400).json({ error: 'Invalid OTP' });
    }

    if (new Date() > otpRecord.expiresAt) {
      return res.status(400).json({ error: 'OTP has expired' });
    }

    const hashedPassword = await bcrypt.hash(newPassword, 10);

    await prisma.$transaction(async (tx) => {
      await tx.user.update({
        where: { email },
        data: { password: hashedPassword }
      });
      await tx.otp.delete({ where: { email } });
    });

    res.status(200).json({ message: 'Password reset successful' });
  } catch (err) {
    logger.error(`Error resetting password: ${err.message}`);
    return res.status(500).json({ error: 'Internal server error' });
  }
};

module.exports = { register, verifyOtp, login, forgotPassword, resetPassword };
