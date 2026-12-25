# QAHWATI – PERSONALIZED CAFES RECOMMENDATION SYSTEM USING MACHINE LEARNING ☕️

This project is a comprehensive coffee shop recommendation system built with Flutter for the frontend and Flask for the backend. It utilizes machine learning algorithms to provide personalized cafe recommendations based on user preferences and reviews.

## Features

- User authentication (login and registration)
- Geolocation-based nearby coffee shop search
- Personalized cafe recommendations
- User review submission and rating system
- Detailed coffee shops information and reviews
- Interactive map integration with Google Maps
- Sentiment analysis of user reviews

## Technologies Used

### Frontend
- Flutter
- Dart
- Google Maps Flutter plugin
- HTTP package for API requests
- Flutter Secure Storage for token management

### Backend
- Flask (Python)
- SQLAlchemy for database management
- LightFM for recommendation algorithm
- NLTK and TextBlob for sentiment analysis
- Google Maps API for geolocation services

### Machine Learning
- Collaborative filtering algorithm using LightFM
- TF-IDF vectorization for text processing

## Project Structure

- `lib/`: Contains the Flutter frontend code
  - `pages/`: Individual screen implementations
  - `themes/`: Color schemes and styling
  - `utils/`: Utility functions and constants
- `backend/`: Contains the Flask backend code
  - `app.py`: Main Flask application
  - `models.py`: Database models
  - `recommend.py`: Recommendation algorithm implementation
  - `sentiment.py`: Sentiment analysis implementation
