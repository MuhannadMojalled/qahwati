from textblob import TextBlob
from nltk.sentiment import SentimentIntensityAnalyzer
import nltk
from sklearn.feature_extraction.text import TfidfVectorizer
import numpy as np
from nltk.corpus import stopwords
import string


nltk.download("stopwords")
nltk.download("vader_lexicon")


class Sentiment:
    def __init__(self):
        self.sia = SentimentIntensityAnalyzer()
        self.vectorizer = TfidfVectorizer(stop_words=stopwords.words("english"))

    def returnInfo(self, detailed_sentiment):
        return f"{detailed_sentiment['Review classification']}"

    def preprocess_text(self, text):
        # Convert to lowercase
        text = text.lower()
        # Remove punctuation
        text = text.translate(str.maketrans("", "", string.punctuation))
        return text

    def SentimentReview(self, review):
        # Preprocess the review
        review = self.preprocess_text(review)

        # Calculate TF-IDF scores to get the most important words
        tfidfMatrix = self.vectorizer.fit_transform([review])
        featureNames = self.vectorizer.get_feature_names_out()

        blob = TextBlob(review)
        vaderScores = self.sia.polarity_scores(review)
        tfidfScores = np.array(tfidfMatrix.todense()).flatten()

        # Find top 2 significant words based on TF-IDF scores
        top_indices = np.argsort(tfidfScores)[-2:]
        topWord = [
            featureNames[index] for index in top_indices if tfidfScores[index] > 0
        ]

        # Determine the sentiment classification
        def classify_sentiment(blob_polarity, vader_scores):
            compound = vader_scores["compound"]
            if compound > 0.1 or blob_polarity > 0.1:
                return "Positive"
            elif compound < -0.1 or blob_polarity < -0.1:
                return "Negative"
            else:
                return "Neutral"

        # Return the formatted sentiment
        detailed_sentiment = {
            "The Review": review,
            "Review classification": classify_sentiment(
                blob.sentiment.polarity, vaderScores
            ),
            "VADER Scores": vaderScores,
            "Top words": topWord,
        }

        return detailed_sentiment

    def getInfo(self, review):
        s = self.SentimentReview(review)
        sentiment = self.returnInfo(s)
        return sentiment
