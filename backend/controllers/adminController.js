const prisma = require('../utils/db');
const logger = require('../utils/logger');

const getDashboard = async (req, res) => {
  try {
    const [totalPatients, totalDoctors, totalAppointments, pendingAppointments, completedAppointments, cancelledAppointments] =
      await Promise.all([
        prisma.user.count({ where: { role: 'patient' } }),
        prisma.user.count({ where: { role: 'doctor' } }),
        prisma.appointment.count(),
        prisma.appointment.count({ where: { status: 'pending' } }),
        prisma.appointment.count({ where: { status: 'completed' } }),
        prisma.appointment.count({ where: { status: 'cancelled' } }),
      ]);

    res.json({
      stats: {
        totalPatients,
        totalDoctors,
        totalAppointments,
        pendingAppointments,
        completedAppointments,
        cancelledAppointments,
      },
    });
  } catch (err) {
    logger.error(`Admin dashboard error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const getDoctors = async (req, res) => {
  try {
    const doctors = await prisma.doctor.findMany({
      include: {
        user: { select: { email: true } },
        _count: { select: { appointments: true } },
      },
      orderBy: { name: 'asc' },
    });
    res.json({ doctors });
  } catch (err) {
    logger.error(`Admin get doctors error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const getPatients = async (req, res) => {
  try {
    const patients = await prisma.patient.findMany({
      include: {
        user: { select: { email: true } },
        _count: { select: { appointments: true } },
      },
      orderBy: { name: 'asc' },
    });
    res.json({ patients });
  } catch (err) {
    logger.error(`Admin get patients error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const getAppointments = async (req, res) => {
  const { status } = req.query;
  try {
    const where = {};
    if (status) where.status = status;

    const appointments = await prisma.appointment.findMany({
      where,
      include: {
        doctor: { include: { user: { select: { email: true } } } },
        patient: { include: { user: { select: { email: true } } } },
      },
      orderBy: [{ date: 'desc' }, { time: 'asc' }],
    });
    res.json({ appointments });
  } catch (err) {
    logger.error(`Admin get appointments error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const updateAppointmentStatus = async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;

  const valid = ['pending', 'accepted', 'rejected', 'completed', 'cancelled'];
  if (!valid.includes(status)) {
    return res.status(400).json({ error: `status must be one of: ${valid.join(', ')}` });
  }

  try {
    const appointment = await prisma.appointment.findUnique({ where: { id: Number(id) } });
    if (!appointment) {
      return res.status(404).json({ error: 'Appointment not found' });
    }
    const updated = await prisma.appointment.update({
      where: { id: Number(id) },
      data: { status },
    });
    res.json({ message: 'Appointment updated', appointment: updated });
  } catch (err) {
    logger.error(`Admin update appointment error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const deleteDoctor = async (req, res) => {
  const { id } = req.params;
  try {
    const user = await prisma.user.findUnique({ where: { id: Number(id) } });
    if (!user) return res.status(404).json({ error: 'User not found' });
    if (user.role !== 'doctor') return res.status(400).json({ error: 'User is not a doctor' });
    await prisma.user.delete({ where: { id: Number(id) } });
    res.json({ message: 'Doctor removed' });
  } catch (err) {
    logger.error(`Admin delete doctor error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

const deletePatient = async (req, res) => {
  const { id } = req.params;
  try {
    const user = await prisma.user.findUnique({ where: { id: Number(id) } });
    if (!user) return res.status(404).json({ error: 'User not found' });
    if (user.role !== 'patient') return res.status(400).json({ error: 'User is not a patient' });
    await prisma.user.delete({ where: { id: Number(id) } });
    res.json({ message: 'Patient removed' });
  } catch (err) {
    logger.error(`Admin delete patient error: ${err.message}`);
    res.status(500).json({ error: 'Internal server error' });
  }
};

module.exports = {
  getDashboard,
  getDoctors,
  getPatients,
  getAppointments,
  updateAppointmentStatus,
  deleteDoctor,
  deletePatient,
};
