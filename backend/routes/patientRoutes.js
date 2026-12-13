const express = require('express');
const { authenticate, authorize } = require('../middleware/auth');
const {
  getProfile,
  updateProfile,
  bookAppointment,
  getAppointments,
  cancelAppointment,
  rateDoctor,
} = require('../controllers/patientController');

const router = express.Router();

router.use(authenticate, authorize('patient'));

router.get('/profile', getProfile);
router.put('/profile', updateProfile);
router.get('/appointments', getAppointments);
router.post('/appointments', bookAppointment);
router.put('/appointments/:id/cancel', cancelAppointment);
router.post('/rate-doctor', rateDoctor);

module.exports = router;
