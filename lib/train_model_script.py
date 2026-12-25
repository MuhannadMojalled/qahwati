# import pandas as pd
# from lightfm import LightFM
# from load_data import load_business_data, load_review_data
# from prepare_data import prepare_interactions
# from recommend import sample_recommendation
# import pickle
# from flask import Flask
# from flask_sqlalchemy import SQLAlchemy

# app = Flask(__name__)
# app.config['SQLALCHEMY_DATABASE_URI'] = 'postgresql://postgres:admin@localhost/yelp'
# app.config['SQLALCHEMY_TRACK_MODIFICATIONS'] = False
# db = SQLAlchemy(app)

# class Cafe(db.Model):
#     business_id = db.Column(db.String(22), primary_key=True)
#     name = db.Column(db.String(80), nullable=False)
#     stars = db.Column(db.Float, nullable=False)
#     city = db.Column(db.String(50), nullable=False)

# class Review(db.Model):
#     review_id = db.Column(db.String(22), primary_key=True)
#     user_id = db.Column(db.String(22), nullable=False)
#     business_id = db.Column(db.String(22), db.ForeignKey('cafe.business_id'), nullable=False)
#     stars = db.Column(db.Float, nullable=False)
#     date = db.Column(db.DateTime, nullable=False, server_default=db.func.now())
#     text = db.Column(db.Text, nullable=False)

# def train_lightfm_model(interactions):
#     model = LightFM(loss='warp')
#     model.fit(interactions, epochs=10, num_threads=2)
#     print("Model training complete.")
#     return model

# # Paths to the Yelp dataset files
# business_file = 'yelp_dataset/yelp_academic_dataset_business.json'
# review_file = 'yelp_dataset/yelp_academic_dataset_review.json'

# with app.app_context():
#     print("Connected to database.")

#     # Load and filter data
#     cafes_df = load_business_data(business_file, db.engine)
#     print(f"Business data loaded. Number of cafes: {cafes_df.shape[0]}")

#     cafe_reviews_df = load_review_data(review_file, db.engine)
#     print(f"Review data loaded. Number of reviews: {cafe_reviews_df.shape[0]}")

#     # Prepare interactions
#     interactions = prepare_interactions(cafe_reviews_df)

#     # Train model
#     model = train_lightfm_model(interactions)

#     # Save the model and mappings
#     with open('lightfm_model.pkl', 'wb') as f:
#         pickle.dump(model, f)
#     print("Model saved to 'lightfm_model.pkl'.")

#     user_mapping = cafe_reviews_df['user_id'].astype('category').cat.categories
#     cafe_mapping = cafes_df['name'].astype('category').cat.categories

#     # Generate recommendations for testing
#     sample_user_ids = [0, 1, 2, 3, 4, 5]
#     sample_recommendation(model, interactions, sample_user_ids, user_mapping, cafe_mapping)
#     print("Sample recommendations generated.")
import pandas as pd
from lightfm import LightFM
from prepare_data import prepare_interactions
import pickle
from flask import Flask
from flask_sqlalchemy import SQLAlchemy

app = Flask(__name__)
app.config["SQLALCHEMY_DATABASE_URI"] = "postgresql://postgres:admin@localhost/yelp"
app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
db = SQLAlchemy(app)


def train_lightfm_model(interactions):
    model = LightFM(loss="warp")
    model.fit(interactions, epochs=30, num_threads=2)
    print("Model training complete.")
    return model

with app.app_context():
    print("Connected to database.")

    # Load and filter data
    cafe_reviews_df = pd.read_sql_query("SELECT * FROM reviews", db.engine)
    print(f"Review data loaded. Number of reviews: {cafe_reviews_df.shape[0]}")

    # Prepare interactions
    interactions = prepare_interactions(cafe_reviews_df)

    # Train model
    model = train_lightfm_model(interactions)

    # Save the model
    with open("lightfm_model.pkl", "wb") as f:
        pickle.dump(model, f)
    print("Model saved to 'lightfm_model.pkl'.")

    # Generate mappings
    user_mapping = cafe_reviews_df["user_id"].astype("category").cat.categories
    cafes_df = pd.read_sql_query("SELECT * FROM cafes", db.engine)
    cafe_mapping = cafes_df["name"].astype("category").cat.categories

    print(f"Number of users: {len(user_mapping)}")
    print(f"Number of cafes: {len(cafe_mapping)}")
