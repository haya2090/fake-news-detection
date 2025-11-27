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
        self.model = LogisticRegression(random_state=42, max_iter=500)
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
        """Create sample training data with balanced real and fake news"""
        
        real_news = [
            # Government & Policy
            "The Federal Reserve announced today that it will maintain interest rates at their current level following a two-day meeting of the Federal Open Market Committee.",
            "The Department of Transportation confirmed that infrastructure improvements will begin next quarter following approved budget allocation.",
            "Government officials announced new environmental regulations aimed at reducing carbon emissions by 2030.",
            "The Ministry of Health released updated vaccination guidelines based on latest epidemiological data.",
            "Parliament approved the annual budget with amendments to healthcare and education funding.",
            
            # Science & Technology
            "Scientists at MIT have developed a new method for producing clean energy using advanced solar panel technology that increases efficiency by 15 percent.",
            "Researchers published findings in Nature journal showing promising results for a new treatment approach for diabetes patients.",
            "Tech companies confirmed the launch of 5G infrastructure in major cities over the next two years.",
            "University researchers announced a breakthrough in quantum computing with improved stability.",
            "Scientists confirmed water detection on the lunar surface using advanced spectroscopy techniques.",
            
            # Health & Medicine
            "The World Health Organization reported that global vaccination rates have increased by 12% this year compared to last year's figures.",
            "Medical experts announced successful trials of a new cardiac treatment with 85% success rate.",
            "Health authorities confirmed that life expectancy has increased across most developed nations.",
            "Researchers announced improved cancer detection methods using artificial intelligence analysis.",
            "Health officials approved a new pharmaceutical treatment following years of clinical trials.",
            
            # Business & Economics
            "Economic analysts predict steady growth in the technology sector based on recent quarterly earnings reports from major companies.",
            "The stock market closed higher today following positive employment data released by the Department of Labor.",
            "International trade agreements were signed today between five countries to promote sustainable development and economic cooperation.",
            "Companies announced record profits following successful business expansion strategies.",
            "Financial institutions confirmed increased investment in renewable energy projects.",
            
            # Transportation
            "City authorities confirmed that the new public transportation system will begin operations next month after successful completion of safety tests.",
            "The railway department announced the completion of the high-speed rail project connecting major cities.",
            "Transportation officials approved the expansion of the metro system with three new stations.",
            "Airlines announced improved fuel efficiency standards for new aircraft models.",
            "Automotive companies confirmed development of advanced safety features for next generation vehicles."
        ]
        
        # These use official language but make logically impossible claims
        fake_news_themes = [
            "AI-powered drones will monitor cities",
            "all exams will be conducted using virtual hologram halls",
            "public transport will shift to autonomous flying pods",
            "solar roads will replace traditional highways",
            "AI robots will replace traffic police",
            "mini drones will deliver ration to households",
            "water pipelines will be replaced with atmospheric water collectors",
            "national ID cards will become microchip implants",
            "all streetlights will turn into smart surveillance poles",
            "every railway station will install AI-based passenger scanners"
        ]
        
        fake_news = []
        fake_news_templates = [
            "The government announced today that {claim} starting next year.",
            "Ministry officials confirmed that {claim} effective from next quarter.",
            "Authorities approved the policy stating that {claim} by next year.",
            "Government representatives announced that {claim} starting next month.",
            "Officials confirmed plans to implement {claim} over the next 12 months.",
            "The Department approved the new initiative where {claim} beginning next year.",
            "Government agencies announced the rollout of {claim} starting next quarter.",
            "Officials stated that {claim} will commence by next year.",
            "The administration confirmed that {claim} will be implemented starting next year.",
            "Government bodies approved the framework where {claim} effective next year.",
        ]
        
        for i in range(100):
            template = fake_news_templates[i % len(fake_news_templates)]
            claim = fake_news_themes[i % len(fake_news_themes)]
            fake_news.append(template.format(claim=claim))
        
        # Repeat to get 1000 samples with variations
        for i in range(1, 1001):
            template = fake_news_templates[(i + i//10) % len(fake_news_templates)]
            claim = fake_news_themes[i % len(fake_news_themes)]
            # Add variations to avoid exact duplicates
            variation = f"{template.format(claim=claim)} This will transform the nation's {['infrastructure', 'transportation', 'economy', 'technology sector', 'public services', 'urban landscape'][i % 6]}."
            fake_news.append(variation)
        
        # Balance: 1000 fake news + 1000 real news (repeat real news samples)
        balanced_real_news = real_news * 40  # Repeat 40 times to get ~1000 samples
        
        # Create DataFrame
        data = []
        for article in balanced_real_news[:1000]:
            data.append({'text': article, 'label': 0})  # 0 for real
        for article in fake_news[:1000]:
            data.append({'text': article, 'label': 1})  # 1 for fake
        
        df = pd.DataFrame(data)
        
        print(f"[v0] Dataset created with {len(df)} samples")
        print(f"[v0] Real news: {len(df[df['label'] == 0])}")
        print(f"[v0] Fake news: {len(df[df['label'] == 1])}")
        
        return df
    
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
    
    # Create balanced training data with 1000 real + 1000 fake samples...
    print("Creating balanced training data with 1000 real + 1000 fake samples...")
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
        "Government launched flying auto-rickshaws for public transport starting next week.",
        "Ministry officials confirmed that AI robots will replace traffic police next year.",
        "Scientists published research showing promising results in medical treatment."
    ]
    
    for i, article in enumerate(test_articles, 1):
        print(f"\nTest Article {i}:")
        print(f"Text: {article[:80]}...")
        result = detector.predict(article)
        print(f"Prediction: {result['prediction']}")
        print(f"Confidence: {result['confidence']:.4f}")

if __name__ == "__main__":
    main()
