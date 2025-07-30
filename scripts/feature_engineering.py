import pandas as pd
import numpy as np
import nltk
from nltk.corpus import stopwords
from nltk.tokenize import word_tokenize, sent_tokenize
from nltk.stem import PorterStemmer
from nltk.sentiment import SentimentIntensityAnalyzer
import re
from collections import Counter
import string

# Download required NLTK data
nltk_downloads = ['punkt', 'stopwords', 'vader_lexicon']
for item in nltk_downloads:
    try:
        nltk.data.find(f'tokenizers/{item}' if item == 'punkt' else f'corpora/{item}' if item in ['stopwords'] else f'vader_lexicon/{item}')
    except LookupError:
        nltk.download(item)

class AdvancedFeatureExtractor:
    def __init__(self):
        self.stemmer = PorterStemmer()
        self.stop_words = set(stopwords.words('english'))
        self.sia = SentimentIntensityAnalyzer()
        
        # Common fake news indicators
        self.clickbait_words = [
            'shocking', 'unbelievable', 'amazing', 'incredible', 'secret', 
            'hidden', 'exposed', 'revealed', 'truth', 'conspiracy', 'urgent',
            'breaking', 'exclusive', 'leaked', 'banned', 'forbidden'
        ]
        
        self.emotional_words = [
            'outrageous', 'disgusting', 'terrifying', 'horrifying', 'devastating',
            'miraculous', 'fantastic', 'extraordinary', 'phenomenal'
        ]
        
    def extract_linguistic_features(self, text):
        """Extract linguistic and stylistic features"""
        features = {}
        
        # Basic text statistics
        words = word_tokenize(text.lower())
        sentences = sent_tokenize(text)
        
        features['word_count'] = len(words)
        features['sentence_count'] = len(sentences)
        features['avg_words_per_sentence'] = len(words) / len(sentences) if sentences else 0
        features['char_count'] = len(text)
        features['avg_word_length'] = np.mean([len(word) for word in words]) if words else 0
        
        # Punctuation features
        features['exclamation_count'] = text.count('!')
        features['question_count'] = text.count('?')
        features['comma_count'] = text.count(',')
        features['period_count'] = text.count('.')
        features['semicolon_count'] = text.count(';')
        features['colon_count'] = text.count(':')
        
        # Capitalization features
        features['capital_letters'] = sum(1 for c in text if c.isupper())
        features['capital_ratio'] = features['capital_letters'] / len(text) if text else 0
        features['all_caps_words'] = sum(1 for word in words if word.isupper() and len(word) > 1)
        
        # Special characters
        features['digit_count'] = sum(1 for c in text if c.isdigit())
        features['special_char_count'] = sum(1 for c in text if c in string.punctuation)
        
        return features
    
    def extract_content_features(self, text):
        """Extract content-based features"""
        features = {}
        text_lower = text.lower()
        words = word_tokenize(text_lower)
        
        # Clickbait indicators
        features['clickbait_words'] = sum(1 for word in self.clickbait_words if word in text_lower)
        features['emotional_words'] = sum(1 for word in self.emotional_words if word in text_lower)
        
        # First person pronouns (often used in fake news)
        first_person = ['i', 'me', 'my', 'mine', 'we', 'us', 'our', 'ours']
        features['first_person_count'] = sum(1 for word in words if word in first_person)
        
        # Second person pronouns (direct address)
        second_person = ['you', 'your', 'yours']
        features['second_person_count'] = sum(1 for word in words if word in second_person)
        
        # Superlatives (often overused in fake news)
        superlatives = ['best', 'worst', 'most', 'least', 'greatest', 'smallest', 'biggest']
        features['superlative_count'] = sum(1 for word in words if word in superlatives)
        
        # Numbers and statistics (fake news often uses fake statistics)
        features['number_count'] = len(re.findall(r'\d+', text))
        features['percentage_count'] = len(re.findall(r'\d+%', text))
        
        # URLs and mentions
        features['url_count'] = len(re.findall(r'http[s]?://(?:[a-zA-Z]|[0-9]|[$-_@.&+]|[!*\$$\$$,]|(?:%[0-9a-fA-F][0-9a-fA-F]))+', text))
        features['mention_count'] = len(re.findall(r'@\w+', text))
        features['hashtag_count'] = len(re.findall(r'#\w+', text))
        
        return features
    
    def extract_sentiment_features(self, text):
        """Extract sentiment-based features"""
        features = {}
        
        # VADER sentiment analysis
        sentiment_scores = self.sia.polarity_scores(text)
        features['sentiment_compound'] = sentiment_scores['compound']
        features['sentiment_positive'] = sentiment_scores['pos']
        features['sentiment_negative'] = sentiment_scores['neg']
        features['sentiment_neutral'] = sentiment_scores['neu']
        
        # Sentiment extremity (fake news often has extreme sentiment)
        features['sentiment_extremity'] = abs(sentiment_scores['compound'])
        
        return features
    
    def extract_readability_features(self, text):
        """Extract readability and complexity features"""
        features = {}
        
        words = word_tokenize(text.lower())
        sentences = sent_tokenize(text)
        
        if not words or not sentences:
            return {f'readability_{key}': 0 for key in ['avg_syllables', 'complex_words', 'flesch_score']}
        
        # Syllable counting (simplified)
        def count_syllables(word):
            word = word.lower()
            vowels = 'aeiouy'
            syllable_count = 0
            prev_char_was_vowel = False
            
            for char in word:
                if char in vowels:
                    if not prev_char_was_vowel:
                        syllable_count += 1
                    prev_char_was_vowel = True
                else:
                    prev_char_was_vowel = False
            
            # Handle silent 'e'
            if word.endswith('e') and syllable_count > 1:
                syllable_count -= 1
            
            return max(1, syllable_count)
        
        syllables = [count_syllables(word) for word in words if word.isalpha()]
        features['readability_avg_syllables'] = np.mean(syllables) if syllables else 0
        
        # Complex words (3+ syllables)
        complex_words = sum(1 for s in syllables if s >= 3)
        features['readability_complex_words'] = complex_words / len(words) if words else 0
        
        # Simplified Flesch Reading Ease Score
        if len(sentences) > 0 and len(words) > 0:
            avg_sentence_length = len(words) / len(sentences)
            avg_syllables_per_word = sum(syllables) / len(words) if syllables else 0
            flesch_score = 206.835 - (1.015 * avg_sentence_length) - (84.6 * avg_syllables_per_word)
            features['readability_flesch_score'] = max(0, min(100, flesch_score))
        else:
            features['readability_flesch_score'] = 0
        
        return features
    
    def extract_all_features(self, text):
        """Extract all features from text"""
        all_features = {}
        
        # Extract different types of features
        all_features.update(self.extract_linguistic_features(text))
        all_features.update(self.extract_content_features(text))
        all_features.update(self.extract_sentiment_features(text))
        all_features.update(self.extract_readability_features(text))
        
        return all_features
    
    def create_feature_dataframe(self, texts, labels=None):
        """Create a DataFrame with all features for a list of texts"""
        feature_list = []
        
        for text in texts:
            features = self.extract_all_features(text)
            feature_list.append(features)
        
        df = pd.DataFrame(feature_list)
        
        if labels is not None:
            df['label'] = labels
        
        return df
    
    def analyze_feature_importance(self, df, label_column='label'):
        """Analyze which features are most important for classification"""
        if label_column not in df.columns:
            print("Label column not found in DataFrame")
            return
        
        feature_columns = [col for col in df.columns if col != label_column]
        
        print("Feature Analysis for Fake News Detection")
        print("=" * 50)
        
        # Calculate correlation with labels
        correlations = {}
        for feature in feature_columns:
            if df[feature].dtype in ['int64', 'float64']:
                corr = df[feature].corr(df[label_column])
                if not np.isnan(corr):
                    correlations[feature] = abs(corr)
        
        # Sort by correlation strength
        sorted_features = sorted(correlations.items(), key=lambda x: x[1], reverse=True)
        
        print("Top 15 Most Correlated Features:")
        for i, (feature, corr) in enumerate(sorted_features[:15], 1):
            print(f"{i:2d}. {feature:<25} | Correlation: {corr:.4f}")
        
        # Feature statistics by class
        print("\nFeature Statistics by Class:")
        print("-" * 50)
        
        for feature in sorted_features[:10]:
            feature_name = feature[0]
            print(f"\n{feature_name}:")
            real_mean = df[df[label_column] == 0][feature_name].mean()
            fake_mean = df[df[label_column] == 1][feature_name].mean()
            print(f"  Real News Average: {real_mean:.4f}")
            print(f"  Fake News Average: {fake_mean:.4f}")
            print(f"  Difference: {abs(fake_mean - real_mean):.4f}")

def main():
    print("Advanced Feature Engineering for Fake News Detection")
    print("=" * 55)
    
    # Initialize feature extractor
    extractor = AdvancedFeatureExtractor()
    
    # Sample data for demonstration
    sample_texts = [
        "The Federal Reserve announced today that it will maintain interest rates at their current level.",
        "SHOCKING!!! This ONE trick will make you RICH overnight! Doctors HATE it!!!",
        "Scientists at MIT have developed a new method for producing clean energy.",
        "UNBELIEVABLE discovery proves that the government has been lying to us for DECADES!",
        "The World Health Organization reported that global vaccination rates have increased.",
        "You WON'T BELIEVE what happens when you try this weird trick!"
    ]
    
    sample_labels = [0, 1, 0, 1, 0, 1]  # 0 = real, 1 = fake
    
    # Extract features
    print("Extracting features from sample texts...")
    feature_df = extractor.create_feature_dataframe(sample_texts, sample_labels)
    
    print(f"Extracted {len(feature_df.columns)-1} features")
    print(f"Feature columns: {list(feature_df.columns[:-1])}")
    
    # Analyze feature importance
    extractor.analyze_feature_importance(feature_df)
    
    # Show sample feature extraction
    print("\n" + "=" * 55)
    print("Sample Feature Extraction:")
    sample_text = "BREAKING!!! Scientists don't want you to know this SHOCKING truth!!!"
    features = extractor.extract_all_features(sample_text)
    
    print(f"Text: {sample_text}")
    print("Features:")
    for feature, value in sorted(features.items()):
        print(f"  {feature:<25}: {value}")

if __name__ == "__main__":
    main()
