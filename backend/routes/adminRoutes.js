const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const {
  getDashboard,
  getDoctors,
  getPatients,
  getAppointments,
  updateAppointmentStatus,
  deleteDoctor,
  deletePatient,
} = require('../controllers/adminController');

const router = express.Router();

router.use(authenticate, authorize('admin'));

router.get('/dashboard', getDashboard);
router.get('/doctors', getDoctors);
router.delete('/doctors/:id', deleteDoctor);
router.get('/patients', getPatients);
router.delete('/patients/:id', deletePatient);
router.get('/appointments', getAppointments);
router.put('/appointments/:id/status', updateAppointmentStatus);

module.exports = router;
