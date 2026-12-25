import re
from flask import Flask, request, jsonify
from flask_bcrypt import Bcrypt
from flask_jwt_extended import (
    JWTManager,
    create_access_token,
    jwt_required,
    get_jwt_identity,
)
from flask_sqlalchemy import SQLAlchemy
import uuid
import base64
import pandas as pd
from scipy.sparse import coo_matrix, csr_matrix
from lightfm import LightFM
import numpy as np
import pickle
from datetime import datetime
from sentiment import Sentiment
import requests
import hashlib
from sqlalchemy import or_

app = Flask(__name__)
app.config["JWT_SECRET_KEY"] = (
    "3165dff5ceb3a85a1aaea8ec13541d9a63828a4711630e67a7c9d127c2cd3600"
)
app.config["SQLALCHEMY_DATABASE_URI"] = "postgresql://postgres:admin@localhost/yelp"
app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False
bcrypt = Bcrypt(app)
jwt = JWTManager(app)
db = SQLAlchemy(app)


# Define your models
class User(db.Model):
    __tablename__ = "users"
    id = db.Column(db.Integer, primary_key=True)
    username = db.Column(db.String(80), unique=True, nullable=False)
    email = db.Column(db.String(120), unique=True, nullable=False)
    password = db.Column(db.String(200), nullable=False)


class Cafe(db.Model):
    __tablename__ = "cafes"
    business_id = db.Column(db.String(22), primary_key=True)
    place_id = db.Column(db.String(255), unique=True, nullable=False)
    name = db.Column(db.String(80), nullable=False)
    stars = db.Column(db.Float, nullable=False)
    city = db.Column(db.String(50), nullable=False)
    state = db.Column(db.String(2), nullable=False)
    review_count = db.Column(db.Integer, nullable=False)
    latitude = db.Column(db.Float, nullable=True)
    longitude = db.Column(db.Float, nullable=True)
    is_user_submitted = db.Column(db.Boolean, default=False)


# class Review(db.Model):
#     __tablename__ = "reviews"
#     review_id = db.Column(db.String(22), primary_key=True)
#     user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
#     business_id = db.Column(
#         db.String(22), db.ForeignKey("cafes.business_id"), nullable=False
#     )
#     stars = db.Column(db.Float, nullable=False)
#     date = db.Column(db.DateTime, nullable=False, server_default=db.func.now())
#     text = db.Column(db.Text, nullable=False)

class Review(db.Model):
    __tablename__ = "reviews"
    review_id = db.Column(db.String(22), primary_key=True)
    # user_id = db.Column(db.String(22), db.ForeignKey("users.id"), nullable=False)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    business_id = db.Column(db.String(22), db.ForeignKey("cafes.business_id"), nullable=False)
    stars = db.Column(db.Float, nullable=False)
    date = db.Column(db.DateTime, nullable=False, server_default=db.func.now())
    text = db.Column(db.Text, nullable=False)

with open("lightfm_model.pkl", "rb") as f:
    model = pickle.load(f)


def generate_mappings():
    with app.app_context():
        cafe_reviews_df = pd.read_sql_query("SELECT * FROM reviews", db.engine)
        user_mapping = cafe_reviews_df["user_id"].astype("category").cat.categories
        cafes_df = pd.read_sql_query("SELECT * FROM cafes", db.engine)
        cafe_mapping = cafes_df["name"].astype("category").cat.categories
        return user_mapping, cafe_mapping


user_mapping, cafe_mapping = generate_mappings()


def generate_business_id(input_string):
    # Generate a SHA-256 hash of the input string
    hash_object = hashlib.sha256(input_string.encode())
    hash_digest = hash_object.digest()

    # Encode the hash digest to base64
    business_id = base64.urlsafe_b64encode(hash_digest).decode("utf-8")

    # Truncate to 22 characters and remove any padding
    return business_id[:22].rstrip("=")


def reverse_geocode(latitude, longitude):
    base_url = "https://maps.googleapis.com/maps/api/geocode/json"
    params = {
        "latlng": f"{latitude},{longitude}",
        "key": "AIzaSyAmfXrr8EECRcjuGRopYZ8EgFoVU-S0sS4",  # Replace with your actual API key
    }
    response = requests.get(base_url, params=params)
    data = response.json()

    if data["status"] == "OK":
        for result in data["results"]:
            for component in result["address_components"]:
                if "locality" in component["types"]:
                    city = component["long_name"]
                if "administrative_area_level_1" in component["types"]:
                    state = component["short_name"]
        return city, state
    return "San Francisco", "CA"


def is_password_strong(password):
    """Check if the password meets the strength criteria."""
    if len(password) < 8:
        return False
    if not re.search(r"[a-z]", password):
        return False
    if not re.search(r"[A-Z]", password):
        return False
    if not re.search(r"\d", password):
        return False
    if not re.search(r"[!@#$%^&*(),.?\":{}|<>]", password):
        return False
    return True


def is_email_valid(email):
    """Check if the email address is valid."""
    return re.match(r"^[^@]+@[^@]+\.[^@]+$", email) is not None


@app.route("/register", methods=["POST"])
def register():
    data = request.get_json()
    username = data.get("username")
    email = data.get("email")
    password = data.get("password")

    if not username or not email or not password:
        return jsonify({"error": "Missing required fields"}), 400

    if not is_email_valid(email):
        return jsonify({"error": "Invalid email address"}), 400

    if not is_password_strong(password):
        return jsonify({"error": "Password does not meet strength requirements"}), 400

    hashed_password = bcrypt.generate_password_hash(password).decode("utf-8")

    try:
        new_user = User(username=username, email=email, password=hashed_password)
        db.session.add(new_user)
        db.session.commit()
    except Exception as e:
        print(e)
        return jsonify({"error": "Registration failed"}), 500

    return jsonify({"message": "User registered successfully"}), 201


@app.route("/login", methods=["POST"])
def login():
    data = request.get_json()
    email = data.get("email")
    password = data.get("password")

    if not email or not password:
        return jsonify({"error": "Missing required fields"}), 400

    try:
        user = User.query.filter_by(email=email).first()
        if user and bcrypt.check_password_hash(user.password, password):
            access_token = create_access_token(
                identity={"id": user.id, "username": user.username}
            )
            return jsonify({"access_token": access_token}), 200
        else:
            return jsonify({"error": "Invalid email or password"}), 401

    except Exception as e:
        print(e)
        return jsonify({"error": "Login failed"}), 500


def generate_review_id():
    uuid_bytes = uuid.uuid4().bytes
    review_id = base64.urlsafe_b64encode(uuid_bytes).decode("utf-8").rstrip("=")
    return review_id[:22]


@app.route("/submit_review", methods=["POST"])
@jwt_required()
def submit_review():
    data = request.get_json()
    # user_id = get_jwt_identity()["id"]
    # user_id = get_jwt_identity()["id"].toString()
    user_id = str(get_jwt_identity()["id"])
    

    business_id = data.get("business_id")
    stars = data.get("stars")
    text = data.get("text")

    if not business_id:
        return jsonify({"error": "Missing business_id"}), 400
    if not stars:
        return jsonify({"error": "Missing stars"}), 400
    if not text:
        return jsonify({"error": "Missing text"}), 400

    review_id = generate_review_id()
    date = datetime.now()

    try:
        cafe = Cafe.query.filter_by(business_id=business_id).first()
        if not cafe:
            return jsonify({"error": "Invalid business_id"}), 400

        new_review = Review(
            review_id=review_id,
            user_id=user_id,
            business_id=business_id,
            stars=stars,
            text=text,
            date=date,
        )
        db.session.add(new_review)
        db.session.commit()

    except Exception as e:
        print(f"Error: {e}")
        return jsonify({"error": "Review submission failed", "details": str(e)}), 500

    return jsonify({"message": "Review submitted successfully"}), 201


@app.route("/user_reviews", methods=["GET"])
@jwt_required()
def user_reviews():
    user_id = str(get_jwt_identity()["id"])

    try:
        reviews = (
            Review.query.filter_by(user_id=user_id).order_by(Review.date.desc()).all()
        )

        if not reviews:
            return jsonify([]), 200

        reviews_list = [
            {
                "business_id": review.business_id,
                "stars": review.stars,
                "date": review.date.strftime("%Y-%m-%d"),
                "text": review.text,
                "cafe_name": Cafe.query.filter_by(business_id=review.business_id)
                .first()
                .name,
            }
            for review in reviews
        ]
        print(reviews_list)
        return jsonify(reviews_list), 200
    except Exception as e:
        print(e)
        return jsonify({"error": "Failed to fetch reviews"}), 500


def prepare_interactions(cafe_reviews_df):
    user_ids = cafe_reviews_df["user_id"].astype("category").cat.codes
    cafe_ids = cafe_reviews_df["business_id"].astype("category").cat.codes
    interactions = coo_matrix((cafe_reviews_df["stars"], (user_ids, cafe_ids)))
    interactions = interactions.tocsr()  # Convert to csr_matrix
    user_mapping = cafe_reviews_df["user_id"].astype("category").cat.categories
    cafe_mapping = cafe_reviews_df["business_id"].astype("category").cat.categories
    return interactions, user_mapping, cafe_mapping


@app.route("/recommendations", methods=["GET"])
@jwt_required()
def recommendations():
    try:
        user_id = get_jwt_identity()["id"]
        print(f"User ID: {user_id}")
        # Check if the user has any reviews
        # user_reviews = Review.query.filter_by(user_id=user_id).first()
        user_id_str = str(user_id)
        reviews = Review.query.filter_by(user_id=user_id_str).order_by(Review.date.desc()).all()
        if not user_reviews:
            return (
                jsonify(
                    {
                        "message": "You have not submitted any reviews yet. Please rate and review cafes to get recommendations."
                    }
                ),
                200,
            )  # Return 200 OK with a friendly message

        # Rest of the code for processing recommendationsh
        cafe_reviews_df = pd.read_sql_query("SELECT * FROM reviews", db.engine)
        interactions, user_mapping, cafe_mapping = prepare_interactions(cafe_reviews_df)

        print("Interactions prepared successfully")
        print(f"User mapping: {user_mapping}")
        print(f"Cafe mapping: {cafe_mapping}")

        # Ensure user_id is a string for comparison
        user_id_str = str(user_id)

        # Check if user_id is in user_mapping
        if user_id_str not in user_mapping:
            print("User ID not found in user mapping")
            return (
                jsonify(
                    {
                        "error": "User not found in interactions data. Please add more reviews to get recommendations."
                    }
                ),
                400,
            )

        # Get user index from user mapping
        user_index = np.where(user_mapping == user_id_str)[0][0]
        print(f"User index: {user_index}")

        # Predict scores for all items (cafes) for the given user
        scores = model.predict(int(user_index), np.arange(interactions.shape[1]))
        print(f"Scores: {scores}")

        # Get the top 10 items
        top_items = np.argsort(-scores)[:10]
        print(f"Top items: {top_items}")

        # Generate the list of recommended cafes with detailed information
        recommended_cafes = []
        for item in top_items:
            cafe_id = cafe_mapping[item]
            cafe = Cafe.query.filter_by(business_id=cafe_id).first()
            if cafe:
                recommended_cafes.append(
                    {
                        "name": cafe.name,
                        "stars": cafe.stars,
                        "city": cafe.city,
                        "latitude": cafe.latitude,
                        "longitude": cafe.longitude,
                        "is_user_submitted": cafe.is_user_submitted,
                    }
                )

        print(f"Recommended cafes: {recommended_cafes}")
        return jsonify(recommended_cafes), 200
    except Exception as e:
        print(f"Error in recommendations: {e}")
        return (
            jsonify({"error": "Failed to load recommendations", "details": str(e)}),
            500,
        )


@app.route("/cafes", methods=["GET"])
def cafes():
    city = request.args.get("city")
    include_user_submitted = (
        request.args.get("include_user_submitted", "false").lower() == "true"
    )

    if not city:
        return jsonify({"error": "City is required"}), 400

    try:
        query = Cafe.query.filter_by(city=city)

        # Debugging log
        app.logger.debug(f"Querying cafes in city: {city}")

        if not include_user_submitted:
            query = query.filter(
                or_(Cafe.is_user_submitted == False, Cafe.is_user_submitted == None)
            )
            app.logger.debug("Filtering out user-submitted cafes")

        cafes = query.all()
        print(cafes)
        if not cafes:
            return jsonify({"error": "No cafes found in the specified city"}), 404

        cafes_list = [
            {
                "business_id": cafe.business_id,
                "name": cafe.name,
                "stars": cafe.stars,
                "latitude": cafe.latitude,
                "longitude": cafe.longitude,
                "is_user_submitted": cafe.is_user_submitted,
            }
            for cafe in cafes
        ]

        return jsonify(cafes_list), 200

    except Exception as e:
        # Error logging
        app.logger.error(f"Error fetching cafes: {e}", exc_info=True)
        return jsonify({"error": "Failed to fetch cafes", "details": str(e)}), 500


@app.route("/reviews", methods=["GET"])
def reviews():
    business_id = request.args.get("business_id")
    if not business_id:
        return jsonify({"error": "Business ID is required"}), 400

    try:
        reviews = Review.query.filter_by(business_id=business_id).all()

        if not reviews:
            return (
                jsonify({"error": "No reviews found for the specified business"}),
                404,
            )
        reviews_list = [
            {
                "sentiment": Sentiment().getInfo(review.text),
                "user_id": review.user_id,
                "stars": review.stars,
                "date": review.date,
                "text": review.text,
            }
            for review in reviews
        ]

        print(f"Reviews list: {reviews_list}")  # Debug print
        return jsonify(reviews_list), 200
    except Exception as e:
        print(e)
        return jsonify({"error": "Failed to fetch reviews"}), 500


@app.route("/submit_coffee_shop", methods=["POST"])
@jwt_required()
def submit_coffee_shop():
    data = request.get_json()
    name = data.get("name")
    latitude = data.get("latitude")
    longitude = data.get("longitude")
    # user_id = get_jwt_identity()["id"]
    # user_id = get_jwt_identity()["id"].toString()
    user_id = str(get_jwt_identity()["id"])
    if not name or not latitude or not longitude:
        return jsonify({"error": "Missing required fields"}), 400

    try:
        city, state = reverse_geocode(latitude, longitude)

        new_cafe = Cafe(
            business_id=str(uuid.uuid4()),
            name=name,
            latitude=latitude,
            longitude=longitude,
            stars=0,
            review_count=0,
            city=city,
            state=state,
            is_user_submitted=True,
        )
        db.session.add(new_cafe)
        db.session.commit()

        return (
            jsonify(
                {
                    "message": "Coffee shop added successfully",
                    "cafe": {
                        "business_id": new_cafe.business_id,
                        "name": new_cafe.name,
                        "latitude": new_cafe.latitude,
                        "longitude": new_cafe.longitude,
                        "city": new_cafe.city,
                        "state": new_cafe.state,
                    },
                }
            ),
            201,
        )
    except Exception as e:
        print(e)
        db.session.rollback()
        return jsonify({"error": "Failed to add coffee shop"}), 500


@app.route("/ensure_cafe_exists", methods=["POST"])
def ensure_cafe_exists():
    data = request.get_json()
    place_id = data.get("place_id")
    name = data.get("name")
    latitude = data.get("latitude")
    longitude = data.get("longitude")
    is_user_submitted = data.get("is_user_submitted", False)

    if not all([place_id, name, latitude, longitude]):
        return jsonify({"error": "Missing required fields"}), 400

    try:
        # Check if a cafe with the given place_id exists
        cafe = Cafe.query.filter_by(place_id=place_id).first()

        if cafe:
            # Cafe exists, return its business_id
            return jsonify({"business_id": cafe.business_id, "exists": True}), 200
        else:
            # Cafe doesn't exist, create a new one
            city, state = reverse_geocode(latitude, longitude)

            # Generate a new business_id
            business_id = generate_business_id(name + place_id)

            new_cafe = Cafe(
                business_id=business_id,
                place_id=place_id,
                name=name,
                latitude=latitude,
                longitude=longitude,
                stars=0,
                review_count=0,
                city=city,
                state=state,
                is_user_submitted=is_user_submitted,
            )
            db.session.add(new_cafe)
            db.session.commit()

            return jsonify({"business_id": business_id, "exists": False}), 201

    except Exception as e:
        print(f"Error ensuring cafe exists: {e}")
        db.session.rollback()
        return jsonify({"error": str(e)}), 500


@app.route("/user_info", methods=["GET"])
@jwt_required()
def user_info():
    try:
        # user_id = get_jwt_identity()["id"]
        user_id = str(get_jwt_identity()["id"])  # Convert to string
        user = User.query.filter_by(id=user_id).first()

        if not user:
            return jsonify({"error": "User not found"}), 404

        user_info = {
            "username": user.username,
            "email": user.email,
        }

        return jsonify(user_info), 200

    except Exception as e:
        print(e)
        return jsonify({"error": "Failed to fetch user information"}), 500


if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0")

# if __name__ == "__main__":
#     app.run(debug=True)
