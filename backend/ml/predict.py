import sys
import os
import json
import joblib

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
MODEL_DIR = os.path.join(BASE_DIR, 'saved_models')
MODEL_FILE = os.path.join(MODEL_DIR, 'model.joblib')
VECTORIZER_FILE = os.path.join(MODEL_DIR, 'vectorizer.joblib')

def predict(symptoms_text_or_list):
    if not os.path.exists(MODEL_FILE) or not os.path.exists(VECTORIZER_FILE):
        return {
            'error': 'ML Model or Vectorizer file not found. Please train the model first.',
            'predictedSpecialty': 'General Physician',
            'confidence': 0.0,
            'disclaimer': 'Model not loaded. Defaulting to General Physician.'
        }

    try:
        clf = joblib.load(MODEL_FILE)
        vectorizer = joblib.load(VECTORIZER_FILE)
    except Exception as e:
        return {
            'error': f'Failed to load ML artifacts: {str(e)}',
            'predictedSpecialty': 'General Physician',
            'confidence': 0.0,
            'disclaimer': 'Model error. Defaulting to General Physician.'
        }

    if isinstance(symptoms_text_or_list, list):
        symptoms_str = ' '.join(symptoms_text_or_list)
    else:
        symptoms_str = str(symptoms_text_or_list)

    cleaned_str = symptoms_str.lower().strip()

    if not cleaned_str:
        return {
            'predictedSpecialty': 'General Physician',
            'confidence': 1.0,
            'matchedSymptoms': [],
            'disclaimer': 'No specific symptoms entered. Recommended to consult a General Physician for initial evaluation.'
        }

    X_input = vectorizer.transform([cleaned_str])

    # Check if vectorizer captured any recognized vocabulary features
    if X_input.nnz == 0:
        return {
            'predictedSpecialty': 'General Physician',
            'confidence': 0.50,
            'matchedSymptoms': [],
            'disclaimer': 'Unrecognized symptoms entered. System safely defaulted to General Physician / Medicine Specialist.'
        }

    probabilities = clf.predict_proba(X_input)[0]
    classes = clf.classes_

    best_index = probabilities.argmax()
    best_class = classes[best_index]
    confidence = float(probabilities[best_index])

    # Check matching features
    feature_names = vectorizer.get_feature_names_out()
    non_zero_indices = X_input.nonzero()[1]
    matched_features = [feature_names[idx] for idx in non_zero_indices]

    # Fallback to General Physician if confidence is below threshold
    if confidence < 0.20:
        return {
            'predictedSpecialty': 'General Physician',
            'confidence': round(confidence, 2),
            'matchedSymptoms': matched_features,
            'disclaimer': 'Symptom pattern confidence is low. Safely recommending a General Physician / Medicine Specialist.'
        }

    return {
        'predictedSpecialty': best_class,
        'confidence': round(confidence, 2),
        'matchedSymptoms': matched_features,
        'disclaimer': 'This ML recommendation is based on statistical symptom mapping and does not constitute a medical diagnosis. Please consult a qualified doctor.'
    }

if __name__ == '__main__':
    try:
        input_data = sys.stdin.read().strip()
        if input_data:
            data = json.loads(input_data)
            symptoms = data.get('symptoms', '')
        else:
            symptoms = sys.argv[1] if len(sys.argv) > 1 else ''

        res = predict(symptoms)
        print(json.dumps(res))
    except Exception as err:
        print(json.dumps({
            'error': str(err),
            'predictedSpecialty': 'General Physician',
            'confidence': 0.0,
            'disclaimer': 'Failed to execute prediction pipeline.'
        }))
