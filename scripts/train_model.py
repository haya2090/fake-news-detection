import pandas as pd
import numpy as np
from sklearn.model_selection import train_test_split
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import accuracy_score, classification_report, confusion_matrix
import nltk
from nltk.corpus import stopwords
from nltk.tokenize import word_tokenize
from nltk.stem import PorterStemmer
import re
import pickle
import os

# Download required NLTK data
try:
    nltk.data.find('tokenizers/punkt')
except LookupError:
    nltk.download('punkt')

try:
    nltk.data.find('corpora/stopwords')
except LookupError:
    nltk.download('stopwords')

class FakeNewsDetector:
    def __init__(self):
        self.vectorizer = TfidfVectorizer(max_features=5000, stop_words='english')
        self.model = LogisticRegression(random_state=42)
        self.stemmer = PorterStemmer()
        self.stop_words = set(stopwords.words('english'))
        
    def preprocess_text(self, text):
        """Clean and preprocess text data"""
        # Convert to lowercase
        text = text.lower()
        
        # Remove special characters and digits
        text = re.sub(r'[^a-zA-Z\s]', '', text)
        
        # Tokenize
        tokens = word_tokenize(text)
        
        # Remove stopwords and stem
        tokens = [self.stemmer.stem(token) for token in tokens 
                 if token not in self.stop_words and len(token) > 2]
        
        return ' '.join(tokens)
    
    def extract_features(self, text):
        """Extract additional features from text"""
        features = {}
        
        # Basic text statistics
        features['word_count'] = len(text.split())
        features['char_count'] = len(text)
        features['avg_word_length'] = np.mean([len(word) for word in text.split()])
        
        # Punctuation features
        features['exclamation_count'] = text.count('!')
        features['question_count'] = text.count('?')
        features['capital_ratio'] = sum(1 for c in text if c.isupper()) / len(text) if text else 0
        
        # Sentiment indicators (simple approach)
        positive_words = ['good', 'great', 'excellent', 'amazing', 'wonderful', 'fantastic']
        negative_words = ['bad', 'terrible', 'awful', 'horrible', 'disaster', 'crisis']
        
        features['positive_words'] = sum(1 for word in positive_words if word in text.lower())
        features['negative_words'] = sum(1 for word in negative_words if word in text.lower())
        
        return features
    
    def create_sample_data(self):
        """Create sample training data"""
        # Sample real news articles
        real_news = [
            "The Federal Reserve announced today that it will maintain interest rates at their current level following a two-day meeting of the Federal Open Market Committee.",
            "Scientists at MIT have developed a new method for producing clean energy using advanced solar panel technology that increases efficiency by 15 percent.",
            "The World Health Organization reported that global vaccination rates have increased by 12% this year compared to last year's figures.",
            "Local authorities confirmed that the new public transportation system will begin operations next month after successful completion of safety tests.",
            "Economic analysts predict steady growth in the technology sector based on recent quarterly earnings reports from major companies.",
            "Researchers published findings in Nature journal showing promising results for a new treatment approach for diabetes patients.",
            "The city council approved the budget for next year's infrastructure improvements including road repairs and bridge maintenance.",
            "International trade agreements were signed today between five countries to promote sustainable development and economic cooperation.",
            "University students participated in a climate change research project that will contribute to global environmental monitoring efforts.",
            "The stock market closed higher today following positive employment data released by the Department of Labor."
        ]
        
        # Sample fake news articles (with typical fake news characteristics)
        fake_news = [
            "SHOCKING!!! Scientists HIDE the truth about this MIRACLE cure that Big Pharma doesn't want you to know!!!",
            "UNBELIEVABLE discovery proves that the government has been lying to us for DECADES about this simple trick!",
            "You WON'T BELIEVE what happens when you try this ONE weird trick that doctors HATE!!!",
            "BREAKING: Secret documents reveal MASSIVE conspiracy that will change EVERYTHING you thought you knew!",
            "AMAZING breakthrough that the mainstream media refuses to report because it threatens their agenda!!!",
            "This SHOCKING truth about everyday foods will make you NEVER eat them again! Share before it's DELETED!",
            "URGENT: They don't want you to see this video that exposes the REAL truth behind recent events!!!",
            "INCREDIBLE discovery proves ancient civilizations had technology that modern science can't explain!!!",
            "WARNING: This common household item is actually DEADLY and the government knows but won't tell you!",
            "EXPOSED: The secret meeting where world leaders planned to control the population using this method!"
        ]
        
        # Create DataFrame
        data = []
        for article in real_news:
            data.append({'text': article, 'label': 0})  # 0 for real
        for article in fake_news:
            data.append({'text': article, 'label': 1})  # 1 for fake
            
        return pd.DataFrame(data)
    
    def train(self, df):
        """Train the fake news detection model"""
        print("Preprocessing text data...")
        df['processed_text'] = df['text'].apply(self.preprocess_text)
        
        print("Extracting features...")
        # TF-IDF features
        X_text = self.vectorizer.fit_transform(df['processed_text'])
        
        # Additional features
        additional_features = []
        for text in df['text']:
            features = self.extract_features(text)
            additional_features.append(list(features.values()))
        
        additional_features = np.array(additional_features)
        
        # Combine features
        X = np.hstack([X_text.toarray(), additional_features])
        y = df['label']
        
        # Split data
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=0.2, random_state=42, stratify=y
        )
        
        print("Training model...")
        self.model.fit(X_train, y_train)
        
        # Evaluate
        y_pred = self.model.predict(X_test)
        accuracy = accuracy_score(y_test, y_pred)
        
        print(f"Model Accuracy: {accuracy:.4f}")
        print("\nClassification Report:")
        print(classification_report(y_test, y_pred, target_names=['Real', 'Fake']))
        
        return accuracy
    
    def predict(self, text):
        """Predict if a news article is fake or real"""
        processed_text = self.preprocess_text(text)
        text_features = self.vectorizer.transform([processed_text])
        
        additional_features = self.extract_features(text)
        additional_features_array = np.array([list(additional_features.values())])
        
        X = np.hstack([text_features.toarray(), additional_features_array])
        
        prediction = self.model.predict(X)[0]
        probability = self.model.predict_proba(X)[0]
        
        return {
            'prediction': 'FAKE' if prediction == 1 else 'REAL',
            'confidence': max(probability),
            'probabilities': {
                'real': probability[0],
                'fake': probability[1]
            },
            'features': additional_features
        }
    
    def save_model(self, filepath='fake_news_model.pkl'):
        """Save the trained model"""
        model_data = {
            'vectorizer': self.vectorizer,
            'model': self.model,
            'stemmer': self.stemmer,
            'stop_words': self.stop_words
        }
        
        with open(filepath, 'wb') as f:
            pickle.dump(model_data, f)
        
        print(f"Model saved to {filepath}")
    
    def load_model(self, filepath='fake_news_model.pkl'):
        """Load a trained model"""
        with open(filepath, 'rb') as f:
            model_data = pickle.load(f)
        
        self.vectorizer = model_data['vectorizer']
        self.model = model_data['model']
        self.stemmer = model_data['stemmer']
        self.stop_words = model_data['stop_words']
        
        print(f"Model loaded from {filepath}")

def main():
    print("Fake News Detection Model Training")
    print("=" * 40)
    
    # Initialize detector
    detector = FakeNewsDetector()
    
    # Create sample data (in real scenario, you'd load actual dataset)
    print("Creating sample training data...")
    df = detector.create_sample_data()
    print(f"Dataset size: {len(df)} articles")
    print(f"Real news: {len(df[df['label'] == 0])}")
    print(f"Fake news: {len(df[df['label'] == 1])}")
    
    # Train model
    accuracy = detector.train(df)
    
    # Save model
    detector.save_model()
    
    # Test with sample articles
    print("\n" + "=" * 40)
    print("Testing with sample articles:")
    
    test_articles = [
        "The president announced new economic policies during today's press conference.",
        "SHOCKING!!! This ONE trick will make you RICH overnight! Doctors HATE it!!!"
    ]
    
    for i, article in enumerate(test_articles, 1):
        print(f"\nTest Article {i}:")
        print(f"Text: {article[:100]}...")
        result = detector.predict(article)
        print(f"Prediction: {result['prediction']}")
        print(f"Confidence: {result['confidence']:.4f}")

if __name__ == "__main__":
    main()
