import os
import json
import pandas as pd
import joblib
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.model_selection import train_test_split
from sklearn.ensemble import RandomForestClassifier
from sklearn.linear_model import LogisticRegression
from sklearn.tree import DecisionTreeClassifier
from sklearn.metrics import accuracy_score, precision_score, recall_score, f1_score, classification_report

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DATASET_PATH = os.path.join(BASE_DIR, 'dataset', 'symptoms_dataset.csv')
MODEL_DIR = os.path.join(BASE_DIR, 'saved_models')

def train():
    os.makedirs(MODEL_DIR, exist_ok=True)

    print(f"--- 1. Loading Dataset from {DATASET_PATH} ---")
    df = pd.read_csv(DATASET_PATH)
    print(f"Dataset Loaded. Total samples: {len(df)}")
    print(df.head())

    X = df['symptoms']
    y = df['specialty']

    print("\n--- 2. Feature Extraction & Vectorization ---")
    vectorizer = CountVectorizer(ngram_range=(1, 2), token_pattern=r'(?u)\b\w+\b')
    X_vec = vectorizer.fit_transform(X)

    print(f"Vocabulary size: {len(vectorizer.get_feature_names_out())}")

    print("\n--- 3. Train-Test Split (75% Train, 25% Test) ---")
    X_train, X_test, y_train, y_test = train_test_split(
        X_vec, y, test_size=0.25, random_state=42, stratify=y
    )

    print(f"Training samples: {X_train.shape[0]}, Testing samples: {X_test.shape[0]}")

    print("\n--- 4. Model Training & Comparison ---")
    models = {
        'RandomForest': RandomForestClassifier(n_estimators=100, random_state=42),
        'LogisticRegression': LogisticRegression(max_iter=500, random_state=42),
        'DecisionTree': DecisionTreeClassifier(random_state=42),
    }

    best_model_name = None
    best_f1 = -1.0
    best_clf = None
    results = {}

    for name, clf in models.items():
        clf.fit(X_train, y_train)
        y_pred = clf.predict(X_test)

        acc = accuracy_score(y_test, y_pred)
        prec = precision_score(y_test, y_pred, average='weighted', zero_division=0)
        rec = recall_score(y_test, y_pred, average='weighted', zero_division=0)
        f1 = f1_score(y_test, y_pred, average='weighted', zero_division=0)

        results[name] = {
            'accuracy': round(acc, 4),
            'precision': round(prec, 4),
            'recall': round(rec, 4),
            'f1_score': round(f1, 4),
        }

        print(f"\nModel: {name}")
        print(f"  Accuracy:  {acc * 100:.2f}%")
        print(f"  Precision: {prec:.4f}")
        print(f"  Recall:    {rec:.4f}")
        print(f"  F1-Score:  {f1:.4f}")

        if f1 > best_f1:
            best_f1 = f1
            best_model_name = name
            best_clf = clf

    print(f"\n>>> Best Model Selected: {best_model_name} (F1 Score: {best_f1:.4f}) <<<")

    y_test_pred = best_clf.predict(X_test)
    print("\nDetailed Classification Report:")
    print(classification_report(y_test, y_test_pred, zero_division=0))

    print("\n--- 5. Saving Trained Model & Vectorizer ---")
    model_file = os.path.join(MODEL_DIR, 'model.joblib')
    vectorizer_file = os.path.join(MODEL_DIR, 'vectorizer.joblib')
    metadata_file = os.path.join(MODEL_DIR, 'metadata.json')

    joblib.dump(best_clf, model_file)
    joblib.dump(vectorizer, vectorizer_file)

    classes = list(best_clf.classes_)
    features = list(vectorizer.get_feature_names_out())

    metadata = {
        'best_model': best_model_name,
        'metrics': results[best_model_name],
        'all_metrics': results,
        'classes': classes,
        'feature_count': len(features),
    }

    with open(metadata_file, 'w') as f:
        json.dump(metadata, f, indent=2)

    print(f"Model saved to: {model_file}")
    print(f"Vectorizer saved to: {vectorizer_file}")
    print(f"Metadata saved to: {metadata_file}")
    print("\nML Training Pipeline Completed Successfully!")

if __name__ == '__main__':
    train()
