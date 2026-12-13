const { spawn } = require('child_process');
const path = require('path');
const fs = require('fs');
const logger = require('../utils/logger');

// Taxonomy mapping for JS prediction engine
const SYMPTOM_TAXONOMY = [
  {
    specialty: 'Neurologist',
    keywords: ['headache', 'dizziness', 'memory', 'migraine', 'numbness', 'fainting', 'confusion', 'seizure', 'paralysis', 'tremor', 'brain fog', 'head pressure'],
  },
  {
    specialty: 'Cardiologist',
    keywords: ['chest pain', 'shortness of breath', 'palpitations', 'blood pressure', 'heartbeat', 'heart', 'tight chest', 'chest pressure', 'ankle swelling'],
  },
  {
    specialty: 'Dermatologist',
    keywords: ['skin', 'rash', 'itching', 'redness', 'acne', 'eczema', 'hair loss', 'hives', 'psoriasis', 'blister', 'lesion', 'scalp'],
  },
  {
    specialty: 'Ophthalmologist',
    keywords: ['vision', 'eye', 'blurred vision', 'double vision', 'red eyes', 'eye strain', 'floaters', 'cloudy vision', 'blindness'],
  },
  {
    specialty: 'ENT Specialist',
    keywords: ['ear', 'throat', 'nasal', 'sinus', 'hearing', 'tinnitus', 'voice', 'hoarse', 'runny nose', 'snoring', 'swallowing'],
  },
  {
    specialty: 'Orthopedic Specialist',
    keywords: ['joint', 'knee', 'back', 'shoulder', 'bone', 'ligament', 'fracture', 'arthritis', 'spine', 'stiffness', 'wrist'],
  },
  {
    specialty: 'Gynecologist',
    keywords: ['menstrual', 'period', 'pelvic', 'pregnancy', 'vaginal', 'bleeding', 'ovarian', 'cramps', 'discharge'],
  },
  {
    specialty: 'Pediatrician',
    keywords: ['infant', 'child', 'toddler', 'growth', 'immunization', 'vaccination', 'pediatric'],
  },
  {
    specialty: 'Dentist',
    keywords: ['tooth', 'gum', 'bleeding gums', 'cavity', 'jaw', 'teeth', 'bad breath', 'toothache', 'dental'],
  },
  {
    specialty: 'Psychiatrist',
    keywords: ['anxiety', 'depression', 'insomnia', 'mood', 'panic', 'stress', 'bipolar', 'hallucination', 'sadness', 'mental'],
  },
  {
    specialty: 'Gastroenterologist',
    keywords: ['stomach', 'acid', 'reflux', 'heartburn', 'bloating', 'constipation', 'diarrhea', 'nausea', 'vomiting', 'indigestion', 'gas', 'abdominal'],
  },
  {
    specialty: 'Urologist',
    keywords: ['kidney', 'urination', 'urine', 'prostate', 'bladder', 'burning urination', 'flank pain'],
  },
  {
    specialty: 'Medicine Specialist',
    keywords: ['persistent fever', 'weight loss', 'chronic fatigue', 'viral', 'systemic infection'],
  },
  {
    specialty: 'General Physician',
    keywords: ['fever', 'cold', 'body ache', 'weakness', 'fatigue', 'allergy', 'cough', 'chills'],
  },
];

function round(num, decimals) {
  return Number(Math.round(num + 'e' + decimals) + 'e-' + decimals);
}

function fallbackPredict(symptomsInput) {
  const inputLower = symptomsInput.toLowerCase();
  const matchedFeatures = [];
  const scores = {};

  SYMPTOM_TAXONOMY.forEach(({ specialty, keywords }) => {
    scores[specialty] = 0;
    keywords.forEach((kw) => {
      if (inputLower.includes(kw)) {
        scores[specialty] += kw.includes(' ') ? 2 : 1;
        if (!matchedFeatures.includes(kw)) {
          matchedFeatures.push(kw);
        }
      }
    });
  });

  let bestSpecialty = 'General Physician';
  let maxScore = 0;

  Object.entries(scores).forEach(([spec, score]) => {
    if (score > maxScore) {
      maxScore = score;
      bestSpecialty = spec;
    }
  });

  const confidence = maxScore > 0 ? Math.min(0.95, 0.60 + maxScore * 0.10) : 0.50;

  return {
    predictedSpecialty: bestSpecialty,
    confidence: round(confidence, 2),
    matchedSymptoms: matchedFeatures,
    disclaimer: 'This ML recommendation is based on statistical symptom mapping and does not constitute a medical diagnosis. Please consult a qualified doctor.',
  };
}

const predictSpecialty = async (req, res) => {
  const { symptoms } = req.body;

  if (!symptoms || (Array.isArray(symptoms) && symptoms.length === 0)) {
    return res.json({
      predictedSpecialty: 'General Physician',
      confidence: 1.0,
      matchedSymptoms: [],
      disclaimer: 'No specific symptoms entered. Recommended to consult a General Physician for initial health assessment.',
    });
  }

  const symptomsInput = Array.isArray(symptoms) ? symptoms.join(' ') : String(symptoms);
  const scriptPath = path.join(__dirname, '..', 'ml', 'predict.py');
  const localVenv = path.join(__dirname, '..', 'ml', '.venv', 'bin', 'python');
  const pythonPath = process.env.PYTHON_PATH || (fs.existsSync(localVenv) ? localVenv : 'python3');

  let responded = false;

  const handleFallback = (reason) => {
    if (responded) return;
    responded = true;
    logger.info(`Using prediction engine fallback (reason: ${reason})`);
    const fallbackResult = fallbackPredict(symptomsInput);
    res.json(fallbackResult);
  };

  try {
    const pyProcess = spawn(pythonPath, [scriptPath]);
    let outputData = '';
    let errorData = '';

    pyProcess.on('error', (err) => {
      logger.error(`Python spawn error: ${err.message}`);
      handleFallback(err.message);
    });

    pyProcess.stdout.on('data', (data) => {
      outputData += data.toString();
    });

    pyProcess.stderr.on('data', (data) => {
      errorData += data.toString();
    });

    pyProcess.on('close', (code) => {
      if (responded) return;
      if (code !== 0 || !outputData) {
        logger.error(`Python predict process error (code ${code}): ${errorData}`);
        return handleFallback(`Python exit code ${code}`);
      }

      try {
        const result = JSON.parse(outputData.trim());
        responded = true;
        res.json(result);
      } catch (parseErr) {
        logger.error(`JSON parse error from python output: ${parseErr.message}`);
        handleFallback('JSON parse error');
      }
    });

    pyProcess.stdin.on('error', (err) => {
      logger.error(`Python stdin error: ${err.message}`);
      handleFallback('stdin write error');
    });

    pyProcess.stdin.write(JSON.stringify({ symptoms: symptomsInput }));
    pyProcess.stdin.end();
  } catch (err) {
    logger.error(`ML controller exception: ${err.message}`);
    handleFallback(err.message);
  }
};

const getModelInfo = async (req, res) => {
  try {
    const metadataPath = path.join(__dirname, '..', 'ml', 'saved_models', 'metadata.json');
    if (fs.existsSync(metadataPath)) {
      const metadata = JSON.parse(fs.readFileSync(metadataPath, 'utf-8'));
      return res.json({ metadata });
    }
    res.json({ message: 'Model metadata available via JS engine' });
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
};

module.exports = { predictSpecialty, getModelInfo };
