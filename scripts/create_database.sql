-- Create database schema for fake news detection system
-- This script creates tables to store articles, predictions, and user feedback

-- Create database (uncomment if needed)
-- CREATE DATABASE fake_news_detection;
-- USE fake_news_detection;

-- Articles table to store news articles
CREATE TABLE IF NOT EXISTS articles (
    id SERIAL PRIMARY KEY,
    title VARCHAR(500) NOT NULL,
    content TEXT NOT NULL,
    source VARCHAR(200),
    author VARCHAR(200),
    published_date TIMESTAMP,
    url VARCHAR(1000),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Predictions table to store model predictions
CREATE TABLE IF NOT EXISTS predictions (
    id SERIAL PRIMARY KEY,
    article_id INTEGER REFERENCES articles(id),
    model_name VARCHAR(100) NOT NULL,
    prediction VARCHAR(10) NOT NULL CHECK (prediction IN ('REAL', 'FAKE')),
    confidence DECIMAL(5,4) NOT NULL CHECK (confidence >= 0 AND confidence <= 1),
    features JSONB, -- Store extracted features as JSON
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- User feedback table for model improvement
CREATE TABLE IF NOT EXISTS user_feedback (
    id SERIAL PRIMARY KEY,
    article_id INTEGER REFERENCES articles(id),
    prediction_id INTEGER REFERENCES predictions(id),
    user_label VARCHAR(10) CHECK (user_label IN ('REAL', 'FAKE')),
    confidence INTEGER CHECK (confidence >= 1 AND confidence <= 5),
    comments TEXT,
    user_ip VARCHAR(45), -- Store IP for basic tracking
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Model performance tracking
CREATE TABLE IF NOT EXISTS model_performance (
    id SERIAL PRIMARY KEY,
    model_name VARCHAR(100) NOT NULL,
    accuracy DECIMAL(5,4),
    precision_real DECIMAL(5,4),
    precision_fake DECIMAL(5,4),
    recall_real DECIMAL(5,4),
    recall_fake DECIMAL(5,4),
    f1_real DECIMAL(5,4),
    f1_fake DECIMAL(5,4),
    evaluation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    notes TEXT
);

-- Feature importance tracking
CREATE TABLE IF NOT EXISTS feature_importance (
    id SERIAL PRIMARY KEY,
    model_name VARCHAR(100) NOT NULL,
    feature_name VARCHAR(200) NOT NULL,
    importance_score DECIMAL(8,6),
    feature_type VARCHAR(50), -- 'linguistic', 'content', 'sentiment', etc.
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS idx_articles_created_at ON articles(created_at);
CREATE INDEX IF NOT EXISTS idx_articles_source ON articles(source);
CREATE INDEX IF NOT EXISTS idx_predictions_article_id ON predictions(article_id);
CREATE INDEX IF NOT EXISTS idx_predictions_model_name ON predictions(model_name);
CREATE INDEX IF NOT EXISTS idx_predictions_created_at ON predictions(created_at);
CREATE INDEX IF NOT EXISTS idx_user_feedback_article_id ON user_feedback(article_id);
CREATE INDEX IF NOT EXISTS idx_model_performance_model_name ON model_performance(model_name);
CREATE INDEX IF NOT EXISTS idx_feature_importance_model_name ON feature_importance(model_name);

-- Create views for common queries
CREATE OR REPLACE VIEW article_predictions AS
SELECT 
    a.id as article_id,
    a.title,
    a.source,
    a.published_date,
    p.model_name,
    p.prediction,
    p.confidence,
    p.created_at as prediction_date
FROM articles a
LEFT JOIN predictions p ON a.id = p.article_id;

CREATE OR REPLACE VIEW model_accuracy_summary AS
SELECT 
    model_name,
    COUNT(*) as total_predictions,
    AVG(confidence) as avg_confidence,
    COUNT(CASE WHEN prediction = 'REAL' THEN 1 END) as real_predictions,
    COUNT(CASE WHEN prediction = 'FAKE' THEN 1 END) as fake_predictions,
    MAX(created_at) as last_prediction
FROM predictions
GROUP BY model_name;

-- Insert sample data for testing
INSERT INTO articles (title, content, source, author, published_date, url) VALUES
('Federal Reserve Maintains Interest Rates', 
 'The Federal Reserve announced today that it will maintain interest rates at their current level following a two-day meeting of the Federal Open Market Committee. The decision was unanimous among voting members.',
 'Reuters', 'John Smith', '2024-01-15 10:30:00', 'https://example.com/fed-rates'),

('New Solar Technology Breakthrough', 
 'Scientists at MIT have developed a new method for producing clean energy using advanced solar panel technology that increases efficiency by 15 percent compared to traditional panels.',
 'Science Daily', 'Dr. Jane Doe', '2024-01-14 14:20:00', 'https://example.com/solar-tech'),

('SHOCKING Discovery That Will Change Everything!', 
 'UNBELIEVABLE discovery proves that the government has been lying to us for DECADES about this simple trick! You WON''T BELIEVE what happens when you try this ONE weird method!',
 'TruthSeeker News', 'Anonymous', '2024-01-13 09:15:00', 'https://example.com/shocking-discovery');

-- Insert sample predictions
INSERT INTO predictions (article_id, model_name, prediction, confidence, features) VALUES
(1, 'Random Forest', 'REAL', 0.8945, '{"word_count": 45, "exclamation_count": 0, "capital_ratio": 0.12}'),
(2, 'Random Forest', 'REAL', 0.9123, '{"word_count": 38, "exclamation_count": 0, "capital_ratio": 0.08}'),
(3, 'Random Forest', 'FAKE', 0.9567, '{"word_count": 42, "exclamation_count": 5, "capital_ratio": 0.35}');

-- Insert sample user feedback
INSERT INTO user_feedback (article_id, prediction_id, user_label, confidence, comments) VALUES
(1, 1, 'REAL', 5, 'Clearly legitimate news from a reputable source'),
(3, 3, 'FAKE', 5, 'Obviously fake news with clickbait language');

-- Insert sample model performance data
INSERT INTO model_performance (model_name, accuracy, precision_real, precision_fake, recall_real, recall_fake, f1_real, f1_fake, notes) VALUES
('Random Forest', 0.9420, 0.9350, 0.9490, 0.9480, 0.9360, 0.9414, 0.9425, 'Initial model with engineered features'),
('Logistic Regression', 0.8890, 0.8820, 0.8960, 0.8950, 0.8830, 0.8884, 0.8894, 'Baseline linear model'),
('Gradient Boosting', 0.9380, 0.9310, 0.9450, 0.9440, 0.9320, 0.9375, 0.9385, 'Ensemble model with good performance');

-- Insert sample feature importance data
INSERT INTO feature_importance (model_name, feature_name, importance_score, feature_type) VALUES
('Random Forest', 'exclamation_count', 0.1245, 'linguistic'),
('Random Forest', 'capital_ratio', 0.1123, 'linguistic'),
('Random Forest', 'clickbait_words', 0.0987, 'content'),
('Random Forest', 'sentiment_extremity', 0.0856, 'sentiment'),
('Random Forest', 'word_count', 0.0734, 'linguistic'),
('Random Forest', 'emotional_words', 0.0698, 'content'),
('Random Forest', 'first_person_count', 0.0567, 'content'),
('Random Forest', 'superlative_count', 0.0523, 'content');

-- Create a function to get article statistics
CREATE OR REPLACE FUNCTION get_article_stats()
RETURNS TABLE (
    total_articles BIGINT,
    articles_with_predictions BIGINT,
    avg_confidence DECIMAL,
    real_predictions BIGINT,
    fake_predictions BIGINT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        COUNT(DISTINCT a.id) as total_articles,
        COUNT(DISTINCT p.article_id) as articles_with_predictions,
        ROUND(AVG(p.confidence), 4) as avg_confidence,
        COUNT(CASE WHEN p.prediction = 'REAL' THEN 1 END) as real_predictions,
        COUNT(CASE WHEN p.prediction = 'FAKE' THEN 1 END) as fake_predictions
    FROM articles a
    LEFT JOIN predictions p ON a.id = p.article_id;
END;
$$ LANGUAGE plpgsql;

-- Create a function to calculate model accuracy over time
CREATE OR REPLACE FUNCTION calculate_model_accuracy(
    model_name_param VARCHAR(100),
    start_date TIMESTAMP DEFAULT NULL,
    end_date TIMESTAMP DEFAULT NULL
)
RETURNS TABLE (
    model_name VARCHAR(100),
    total_predictions BIGINT,
    accuracy_estimate DECIMAL,
    confidence_avg DECIMAL,
    date_range TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT 
        p.model_name,
        COUNT(*) as total_predictions,
        -- Estimate accuracy based on user feedback when available
        CASE 
            WHEN COUNT(uf.id) > 0 THEN
                ROUND(
                    COUNT(CASE WHEN p.prediction = uf.user_label THEN 1 END)::DECIMAL / 
                    COUNT(uf.id)::DECIMAL, 4
                )
            ELSE NULL
        END as accuracy_estimate,
        ROUND(AVG(p.confidence), 4) as confidence_avg,
        CONCAT(
            COALESCE(start_date::TEXT, 'beginning'), 
            ' to ', 
            COALESCE(end_date::TEXT, 'now')
        ) as date_range
    FROM predictions p
    LEFT JOIN user_feedback uf ON p.id = uf.prediction_id
    WHERE p.model_name = model_name_param
    AND (start_date IS NULL OR p.created_at >= start_date)
    AND (end_date IS NULL OR p.created_at <= end_date)
    GROUP BY p.model_name;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to update article updated_at timestamp
CREATE OR REPLACE FUNCTION update_article_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER article_update_trigger
    BEFORE UPDATE ON articles
    FOR EACH ROW
    EXECUTE FUNCTION update_article_timestamp();

-- Comments for documentation
COMMENT ON TABLE articles IS 'Stores news articles for analysis';
COMMENT ON TABLE predictions IS 'Stores ML model predictions for articles';
COMMENT ON TABLE user_feedback IS 'Stores user feedback for model improvement';
COMMENT ON TABLE model_performance IS 'Tracks model performance metrics over time';
COMMENT ON TABLE feature_importance IS 'Stores feature importance scores for different models';

COMMENT ON COLUMN articles.content IS 'Full text content of the news article';
COMMENT ON COLUMN predictions.confidence IS 'Model confidence score between 0 and 1';
COMMENT ON COLUMN predictions.features IS 'JSON object containing extracted features';
COMMENT ON COLUMN user_feedback.confidence IS 'User confidence in their label (1-5 scale)';

-- Grant permissions (adjust as needed for your environment)
-- GRANT SELECT, INSERT, UPDATE ON ALL TABLES IN SCHEMA public TO fake_news_app;
-- GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO fake_news_app;

PRINT 'Database schema created successfully!';
PRINT 'Tables created: articles, predictions, user_feedback, model_performance, feature_importance';
PRINT 'Views created: article_predictions, model_accuracy_summary';
PRINT 'Functions created: get_article_stats(), calculate_model_accuracy()';
