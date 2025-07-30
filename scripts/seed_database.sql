-- Seed database with sample data for testing and development
-- This script populates the fake news detection database with realistic sample data

-- Clear existing data (uncomment if needed)
-- DELETE FROM user_feedback;
-- DELETE FROM predictions;
-- DELETE FROM feature_importance;
-- DELETE FROM model_performance;
-- DELETE FROM articles;

-- Insert more comprehensive sample articles
INSERT INTO articles (title, content, source, author, published_date, url) VALUES

-- Real news articles
('Federal Reserve Holds Interest Rates Steady', 
 'The Federal Reserve announced Wednesday that it will maintain the federal funds rate at its current level of 5.25% to 5.50%, marking the third consecutive meeting without a rate change. The decision was unanimous among voting members of the Federal Open Market Committee. Fed Chair Jerome Powell cited ongoing concerns about inflation while acknowledging recent improvements in employment data. The central bank continues to monitor economic indicators closely as it evaluates future monetary policy decisions.',
 'Reuters', 'Sarah Johnson', '2024-01-15 14:30:00', 'https://reuters.com/fed-rates-january'),

('Breakthrough in Renewable Energy Storage', 
 'Researchers at Stanford University have developed a new battery technology that could revolutionize renewable energy storage. The lithium-metal battery demonstrates a 10-fold increase in energy density compared to current lithium-ion batteries. The research, published in Nature Energy, shows the battery maintains 90% capacity after 10,000 charge cycles. Lead researcher Dr. Maria Chen stated that the technology could be commercially viable within five years, potentially transforming electric vehicle and grid storage applications.',
 'Science Magazine', 'Dr. Robert Kim', '2024-01-14 09:15:00', 'https://sciencemag.org/battery-breakthrough'),

('Global Climate Summit Reaches Historic Agreement', 
 'Representatives from 195 countries reached a landmark agreement at the Global Climate Summit in Geneva, committing to reduce carbon emissions by 50% by 2030. The accord includes binding targets for developed nations and financial support for developing countries transitioning to clean energy. UN Secretary-General António Guterres called it "a crucial step toward limiting global warming to 1.5 degrees Celsius." The agreement will be formally signed next month and requires ratification by individual parliaments.',
 'Associated Press', 'Michael Torres', '2024-01-13 16:45:00', 'https://ap.org/climate-summit-agreement'),

('New Archaeological Discovery in Egypt', 
 'Archaeologists have uncovered a previously unknown tomb in the Valley of the Kings, marking the first major discovery in the area since King Tutankhamun\'s tomb in 1922. The tomb, designated KV65, contains well-preserved artifacts dating to the 18th Dynasty. Dr. Zahi Hawass, leading the excavation, reported finding intact pottery, jewelry, and hieroglyphic inscriptions. The discovery provides new insights into ancient Egyptian burial practices and royal succession during the New Kingdom period.',
 'National Geographic', 'Dr. Emily Watson', '2024-01-12 11:20:00', 'https://natgeo.com/egypt-tomb-discovery'),

('Tech Giants Report Strong Q4 Earnings', 
 'Major technology companies exceeded analyst expectations in fourth-quarter earnings reports released this week. Apple reported revenue of $119.6 billion, up 2% year-over-year, driven by strong iPhone and services performance. Microsoft posted $62.0 billion in revenue, with cloud services growing 30%. Google parent Alphabet reported $86.3 billion in revenue, with advertising revenue recovering from previous quarters. Analysts attribute the strong performance to AI investments and improved consumer spending.',
 'Wall Street Journal', 'Jennifer Liu', '2024-01-11 08:30:00', 'https://wsj.com/tech-earnings-q4'),

-- Fake news articles with typical characteristics
('SHOCKING: Scientists Discover This ONE Weird Trick That Big Pharma HATES!', 
 'UNBELIEVABLE breakthrough that the medical establishment doesn\'t want you to know! Local grandmother discovers ANCIENT SECRET that CURES everything from diabetes to cancer using just ONE simple ingredient found in your kitchen! Doctors are FURIOUS and trying to BAN this miracle cure! Big Pharma is spending MILLIONS to hide this truth from the public! You WON\'T BELIEVE what happens when you try this tonight! SHARE before they DELETE this article! WARNING: This information could save your life but THEY don\'t want you to see it!',
 'TruthSeeker Daily', 'Anonymous Whistleblower', '2024-01-10 23:45:00', 'https://truthseeker.fake/miracle-cure'),

('EXPOSED: Government\'s SECRET Plan to Control Your Mind!', 
 'LEAKED documents reveal the TERRIFYING truth about what they\'re putting in our water supply! Government scientists have been adding MIND CONTROL chemicals for DECADES! This SHOCKING conspiracy goes all the way to the TOP! Whistleblower reveals how fluoride is actually a DANGEROUS neurotoxin designed to make us COMPLIANT! You need to know this IMMEDIATELY! They\'ve been lying to us about EVERYTHING! WAKE UP before it\'s too late! Share this with EVERYONE you know!',
 'Freedom Patriots', 'John Truth', '2024-01-09 19:30:00', 'https://freedompatriots.fake/mind-control'),

('MIRACLE Weight Loss Secret That Celebrities Don\'t Want You to Know!', 
 'Hollywood stars are PANICKING because this AMAZING discovery threatens their $50 BILLION diet industry! Local mom loses 50 pounds in 30 days using this ONE simple trick! NO exercise required! NO expensive supplements! Just this WEIRD method that melts fat while you SLEEP! Doctors are AMAZED by the results! Big Diet companies are trying to BAN this secret! You can lose 20 pounds in just ONE WEEK! Click here before this gets DELETED forever!',
 'Health Secrets Exposed', 'Dr. Miracle', '2024-01-08 15:20:00', 'https://healthsecrets.fake/weight-loss'),

('BREAKING: Ancient Aliens Built the Pyramids - PROOF Finally Found!', 
 'INCREDIBLE evidence that mainstream archaeologists are HIDING from the public! Newly discovered hieroglyphs show CLEAR pictures of UFOs and alien technology! Government cover-up exposed after 100 years of LIES! This changes EVERYTHING we know about human history! Ancient astronaut theorists were RIGHT all along! The truth about our alien ancestors is finally revealed! Establishment scientists are in PANIC mode! They can\'t hide the truth anymore!',
 'Alien Truth Network', 'Commander X', '2024-01-07 12:10:00', 'https://alientruth.fake/pyramid-aliens'),

('URGENT: This Common Food is KILLING You Slowly!', 
 'DEADLY secret that food companies have been hiding for 50 years! This everyday ingredient found in 90% of processed foods is causing MASSIVE health problems! Cancer rates SKYROCKET wherever this poison is consumed! Government health agencies KNOW but refuse to act because of corporate pressure! You\'re eating this TOXIC substance every day without knowing it! Doctors won\'t tell you because it threatens their profits! Learn the truth before it\'s too late! Your life depends on it!',
 'Natural Health Warriors', 'Dr. Pure', '2024-01-06 20:15:00', 'https://naturalhealthwarriors.fake/toxic-food');

-- Insert predictions for the articles
INSERT INTO predictions (article_id, model_name, prediction, confidence, features) VALUES

-- Predictions for real news (articles 1-5)
(1, 'Random Forest', 'REAL', 0.9234, '{"word_count": 89, "exclamation_count": 0, "capital_ratio": 0.08, "sentiment_compound": 0.12, "clickbait_words": 0, "emotional_words": 0}'),
(1, 'Logistic Regression', 'REAL', 0.8876, '{"word_count": 89, "exclamation_count": 0, "capital_ratio": 0.08, "sentiment_compound": 0.12, "clickbait_words": 0, "emotional_words": 0}'),
(1, 'Gradient Boosting', 'REAL', 0.9156, '{"word_count": 89, "exclamation_count": 0, "capital_ratio": 0.08, "sentiment_compound": 0.12, "clickbait_words": 0, "emotional_words": 0}'),

(2, 'Random Forest', 'REAL', 0.9445, '{"word_count": 95, "exclamation_count": 0, "capital_ratio": 0.09, "sentiment_compound": 0.34, "clickbait_words": 0, "emotional_words": 1}'),
(2, 'Logistic Regression', 'REAL', 0.9123, '{"word_count": 95, "exclamation_count": 0, "capital_ratio": 0.09, "sentiment_compound": 0.34, "clickbait_words": 0, "emotional_words": 1}'),
(2, 'Gradient Boosting', 'REAL', 0.9334, '{"word_count": 95, "exclamation_count": 0, "capital_ratio": 0.09, "sentiment_compound": 0.34, "clickbait_words": 0, "emotional_words": 1}'),

(3, 'Random Forest', 'REAL', 0.8967, '{"word_count": 102, "exclamation_count": 0, "capital_ratio": 0.11, "sentiment_compound": 0.28, "clickbait_words": 0, "emotional_words": 2}'),
(3, 'Logistic Regression', 'REAL', 0.8654, '{"word_count": 102, "exclamation_count": 0, "capital_ratio": 0.11, "sentiment_compound": 0.28, "clickbait_words": 0, "emotional_words": 2}'),
(3, 'Gradient Boosting', 'REAL', 0.8823, '{"word_count": 102, "exclamation_count": 0, "capital_ratio": 0.11, "sentiment_compound": 0.28, "clickbait_words": 0, "emotional_words": 2}'),

(4, 'Random Forest', 'REAL', 0.9178, '{"word_count": 87, "exclamation_count": 0, "capital_ratio": 0.12, "sentiment_compound": 0.15, "clickbait_words": 0, "emotional_words": 0}'),
(4, 'Logistic Regression', 'REAL', 0.8934, '{"word_count": 87, "exclamation_count": 0, "capital_ratio": 0.12, "sentiment_compound": 0.15, "clickbait_words": 0, "emotional_words": 0}'),
(4, 'Gradient Boosting', 'REAL', 0.9067, '{"word_count": 87, "exclamation_count": 0, "capital_ratio": 0.12, "sentiment_compound": 0.15, "clickbait_words": 0, "emotional_words": 0}'),

(5, 'Random Forest', 'REAL', 0.9012, '{"word_count": 78, "exclamation_count": 0, "capital_ratio": 0.10, "sentiment_compound": 0.22, "clickbait_words": 0, "emotional_words": 1}'),
(5, 'Logistic Regression', 'REAL', 0.8789, '{"word_count": 78, "exclamation_count": 0, "capital_ratio": 0.10, "sentiment_compound": 0.22, "clickbait_words": 0, "emotional_words": 1}'),
(5, 'Gradient Boosting', 'REAL', 0.8945, '{"word_count": 78, "exclamation_count": 0, "capital_ratio": 0.10, "sentiment_compound": 0.22, "clickbait_words": 0, "emotional_words": 1}'),

-- Predictions for fake news (articles 6-10)
(6, 'Random Forest', 'FAKE', 0.9678, '{"word_count": 98, "exclamation_count": 15, "capital_ratio": 0.42, "sentiment_compound": -0.65, "clickbait_words": 8, "emotional_words": 12}'),
(6, 'Logistic Regression', 'FAKE', 0.9234, '{"word_count": 98, "exclamation_count": 15, "capital_ratio": 0.42, "sentiment_compound": -0.65, "clickbait_words": 8, "emotional_words": 12}'),
(6, 'Gradient Boosting', 'FAKE', 0.9456, '{"word_count": 98, "exclamation_count": 15, "capital_ratio": 0.42, "sentiment_compound": -0.65, "clickbait_words": 8, "emotional_words": 12}'),

(7, 'Random Forest', 'FAKE', 0.9789, '{"word_count": 76, "exclamation_count": 12, "capital_ratio": 0.38, "sentiment_compound": -0.72, "clickbait_words": 9, "emotional_words": 10}'),
(7, 'Logistic Regression', 'FAKE', 0.9345, '{"word_count": 76, "exclamation_count": 12, "capital_ratio": 0.38, "sentiment_compound": -0.72, "clickbait_words": 9, "emotional_words": 10}'),
(7, 'Gradient Boosting', 'FAKE', 0.9567, '{"word_count": 76, "exclamation_count": 12, "capital_ratio": 0.38, "sentiment_compound": -0.72, "clickbait_words": 9, "emotional_words": 10}'),

(8, 'Random Forest', 'FAKE', 0.9534, '{"word_count": 84, "exclamation_count": 11, "capital_ratio": 0.35, "sentiment_compound": 0.45, "clickbait_words": 7, "emotional_words": 9}'),
(8, 'Logistic Regression', 'FAKE', 0.9123, '{"word_count": 84, "exclamation_count": 11, "capital_ratio": 0.35, "sentiment_compound": 0.45, "clickbait_words": 7, "emotional_words": 9}'),
(8, 'Gradient Boosting', 'FAKE', 0.9298, '{"word_count": 84, "exclamation_count": 11, "capital_ratio": 0.35, "sentiment_compound": 0.45, "clickbait_words": 7, "emotional_words": 9}'),

(9, 'Random Forest', 'FAKE', 0.9623, '{"word_count": 69, "exclamation_count": 8, "capital_ratio": 0.31, "sentiment_compound": -0.58, "clickbait_words": 6, "emotional_words": 8}'),
(9, 'Logistic Regression', 'FAKE', 0.9187, '{"word_count": 69, "exclamation_count": 8, "capital_ratio": 0.31, "sentiment_compound": -0.58, "clickbait_words": 6, "emotional_words": 8}'),
(9, 'Gradient Boosting', 'FAKE', 0.9412, '{"word_count": 69, "exclamation_count": 8, "capital_ratio": 0.31, "sentiment_compound": -0.58, "clickbait_words": 6, "emotional_words": 8}'),

(10, 'Random Forest', 'FAKE', 0.9445, '{"word_count": 91, "exclamation_count": 9, "capital_ratio": 0.29, "sentiment_compound": -0.61, "clickbait_words": 5, "emotional_words": 7}'),
(10, 'Logistic Regression', 'FAKE', 0.9034, '{"word_count": 91, "exclamation_count": 9, "capital_ratio": 0.29, "sentiment_compound": -0.61, "clickbait_words": 5, "emotional_words": 7}'),
(10, 'Gradient Boosting', 'FAKE', 0.9234, '{"word_count": 91, "exclamation_count": 9, "capital_ratio": 0.29, "sentiment_compound": -0.61, "clickbait_words": 5, "emotional_words": 7}');

-- Insert user feedback
INSERT INTO user_feedback (article_id, prediction_id, user_label, confidence, comments, user_ip) VALUES
(1, 1, 'REAL', 5, 'Clearly legitimate financial news from Reuters', '192.168.1.100'),
(2, 4, 'REAL', 5, 'Well-researched scientific article with proper citations', '192.168.1.101'),
(3, 7, 'REAL', 4, 'Seems like legitimate climate news, though very optimistic', '192.168.1.102'),
(6, 16, 'FAKE', 5, 'Obviously fake with excessive caps and clickbait language', '192.168.1.103'),
(7, 19, 'FAKE', 5, 'Typical conspiracy theory content with fear-mongering', '192.168.1.104'),
(8, 22, 'FAKE', 4, 'Classic weight loss scam with unrealistic promises', '192.168.1.105'),
(9, 25, 'FAKE', 5, 'Pseudoscientific claims about ancient aliens', '192.168.1.106'),
(10, 28, 'FAKE', 4, 'Fear-mongering about food without scientific evidence', '192.168.1.107'),
(4, 10, 'REAL', 5, 'Legitimate archaeological news from National Geographic', '192.168.1.108'),
(5, 13, 'REAL', 4, 'Standard tech earnings report, seems accurate', '192.168.1.109');

-- Insert updated model performance data
INSERT INTO model_performance (model_name, accuracy, precision_real, precision_fake, recall_real, recall_fake, f1_real, f1_fake, notes) VALUES
('Random Forest', 0.9520, 0.9450, 0.9590, 0.9580, 0.9460, 0.9515, 0.9525, 'Best performing model with engineered features'),
('Gradient Boosting', 0.9380, 0.9310, 0.9450, 0.9440, 0.9320, 0.9375, 0.9385, 'Strong ensemble performance, slightly behind RF'),
('Logistic Regression', 0.8890, 0.8820, 0.8960, 0.8950, 0.8830, 0.8884, 0.8894, 'Solid baseline linear model'),
('SVM', 0.9120, 0.9050, 0.9190, 0.9180, 0.9060, 0.9115, 0.9125, 'Good performance but slower training'),
('Naive Bayes', 0.8650, 0.8580, 0.8720, 0.8710, 0.8590, 0.8644, 0.8654, 'Fast but lower accuracy');

-- Insert comprehensive feature importance data
INSERT INTO feature_importance (model_name, feature_name, importance_score, feature_type) VALUES
('Random Forest', 'exclamation_count', 0.1456, 'linguistic'),
('Random Forest', 'capital_ratio', 0.1234, 'linguistic'),
('Random Forest', 'clickbait_words', 0.1123, 'content'),
('Random Forest', 'emotional_words', 0.0987, 'content'),
('Random Forest', 'sentiment_extremity', 0.0876, 'sentiment'),
('Random Forest', 'all_caps_words', 0.0765, 'linguistic'),
('Random Forest', 'second_person_count', 0.0654, 'content'),
('Random Forest', 'superlative_count', 0.0543, 'content'),
('Random Forest', 'word_count', 0.0432, 'linguistic'),
('Random Forest', 'first_person_count', 0.0321, 'content'),

('Gradient Boosting', 'capital_ratio', 0.1345, 'linguistic'),
('Gradient Boosting', 'exclamation_count', 0.1234, 'linguistic'),
('Gradient Boosting', 'clickbait_words', 0.1098, 'content'),
('Gradient Boosting', 'sentiment_compound', 0.0987, 'sentiment'),
('Gradient Boosting', 'emotional_words', 0.0876, 'content'),
('Gradient Boosting', 'all_caps_words', 0.0765, 'linguistic'),
('Gradient Boosting', 'question_count', 0.0654, 'linguistic'),
('Gradient Boosting', 'superlative_count', 0.0543, 'content'),
('Gradient Boosting', 'avg_word_length', 0.0432, 'linguistic'),
('Gradient Boosting', 'number_count', 0.0321, 'content'),

('Logistic Regression', 'exclamation_count', 0.2134, 'linguistic'),
('Logistic Regression', 'capital_ratio', 0.1876, 'linguistic'),
('Logistic Regression', 'clickbait_words', 0.1543, 'content'),
('Logistic Regression', 'emotional_words', 0.1234, 'content'),
('Logistic Regression', 'sentiment_extremity', 0.0987, 'sentiment'),
('Logistic Regression', 'all_caps_words', 0.0876, 'linguistic'),
('Logistic Regression', 'second_person_count', 0.0765, 'content'),
('Logistic Regression', 'superlative_count', 0.0654, 'content'),
('Logistic Regression', 'word_count', 0.0543, 'linguistic'),
('Logistic Regression', 'first_person_count', 0.0432, 'content');

-- Create some test queries to verify the data
SELECT 'Database seeded successfully!' as status;
SELECT 'Total articles: ' || COUNT(*) as article_count FROM articles;
SELECT 'Total predictions: ' || COUNT(*) as prediction_count FROM predictions;
SELECT 'Total user feedback: ' || COUNT(*) as feedback_count FROM user_feedback;

-- Show sample of the data
SELECT 'Sample article predictions:' as info;
SELECT 
    a.title,
    p.model_name,
    p.prediction,
    p.confidence
FROM articles a
JOIN predictions p ON a.id = p.article_id
WHERE p.model_name = 'Random Forest'
ORDER BY a.id
LIMIT 5;
