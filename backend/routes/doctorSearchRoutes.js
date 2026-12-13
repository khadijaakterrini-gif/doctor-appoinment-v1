const express = require('express');
const { authenticate } = require('../middleware/auth');
const { searchDoctors, getDoctorDetails } = require('../controllers/patientController');

const router = express.Router();

router.use(authenticate);

router.get('/search', searchDoctors);
router.get('/:id', getDoctorDetails);

module.exports = router;
