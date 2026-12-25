import unittest
import sys
import os

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from lib.sentiment import Sentiment

class TestSentiment(unittest.TestCase):
    def test_sentiment_analysis(self):
        sentiment = Sentiment()
        result = sentiment.getInfo("Great coffee and excellent service!")
        self.assertEqual(result, "Positive")

if __name__ == '__main__':
    unittest.main()