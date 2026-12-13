const express = require('express');
const router = express.Router();
const { predictSpecialty, getModelInfo } = require('../controllers/mlController');

router.post('/predict', predictSpecialty);
router.get('/info', getModelInfo);

module.exports = router;
