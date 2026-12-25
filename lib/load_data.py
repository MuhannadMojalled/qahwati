# import pandas as pd
# from sqlalchemy.orm import sessionmaker
# from sqlalchemy.sql import text
# from sqlalchemy import create_engine

# def load_business_data(business_file, engine):
#     Session = sessionmaker(bind=engine)
#     session = Session()

#     cafes = []
#     for chunk in pd.read_json(business_file, lines=True, chunksize=100000):
#         chunk_cafes = chunk[chunk['categories'].str.contains('Cafe', na=False)]
#         cafes.append(chunk_cafes)
#     cafes_df = pd.concat(cafes, ignore_index=True)

#     # Load data into PostgreSQL
#     for _, row in cafes_df.iterrows():
#         try:
#             session.execute(
#                 text("""
#                 INSERT INTO cafes (business_id, name, city, state, stars, review_count, latitude, longitude)
#                 VALUES (:business_id, :name, :city, :state, :stars, :review_count, :latitude, :longitude)
#                 ON CONFLICT (business_id) DO NOTHING
#                 """),
#                 {
#                     'business_id': row['business_id'],
#                     'name': row['name'],
#                     'city': row['city'],
#                     'state': row['state'],
#                     'stars': row['stars'],
#                     'review_count': row['review_count'],
#                     'latitude': row['latitude'],
#                     'longitude': row['longitude']
#                 }
#             )
#         except Exception as e:
#             print(f"Error inserting data: {e}")
#             session.rollback()
#     session.commit()
#     session.close()

#     return cafes_df

# def load_review_data(review_file, engine):
#     Session = sessionmaker(bind=engine)
#     session = Session()

#     cafe_reviews = []
#     try:
#         valid_business_ids = session.execute(text("SELECT business_id FROM cafes")).fetchall()
#         valid_business_ids = {row[0] for row in valid_business_ids}
#     except Exception as e:
#         print(f"Error fetching valid business IDs: {e}")
#         session.close()
#         return pd.DataFrame()

#     for chunk in pd.read_json(review_file, lines=True, chunksize=100000):
#         chunk_reviews = chunk[chunk['business_id'].isin(valid_business_ids)]
#         cafe_reviews.append(chunk_reviews)

#     cafe_reviews_df = pd.concat(cafe_reviews, ignore_index=True)

#     # Load data into PostgreSQL
#     for _, row in cafe_reviews_df.iterrows():
#         try:
#             session.execute(
#                 text("""
#                 INSERT INTO reviews (review_id, user_id, business_id, stars, date, text)
#                 VALUES (:review_id, :user_id, :business_id, :stars, :date, :text)
#                 ON CONFLICT (review_id) DO NOTHING
#                 """),
#                 {
#                     'review_id': row['review_id'],
#                     'user_id': row['user_id'],
#                     'business_id': row['business_id'],
#                     'stars': row['stars'],
#                     'date': row['date'],
#                     'text': row['text']
#                 }
#             )
#         except Exception as e:
#             print(f"Error inserting data: {e}")
#             session.rollback()
#     session.commit()
#     session.close()

#     return cafe_reviews_df

# def get_cafes_by_city(cafes_df, city):
#     cafes_in_city = cafes_df[cafes_df['city'].str.lower() == city.lower()]
#     cafes_sorted = cafes_in_city.sort_values(by='stars', ascending=False)
#     return cafes_sorted[['business_id', 'name', 'stars', 'latitude', 'longitude']]

# def get_reviews_by_business_id(review_file, business_id):
#     reviews = []
#     for chunk in pd.read_json(review_file, lines=True, chunksize=100000):
#         chunk_reviews = chunk[chunk['business_id'] == business_id]
#         reviews.append(chunk_reviews)
#     reviews_df = pd.concat(reviews, ignore_index=True)
#     return reviews_df[['user_id', 'stars', 'date', 'text']]

# # Usage
# engine = create_engine('postgresql://postgres:admin@localhost/yelp')

# # Adjust the path to your Yelp dataset
# business_file = 'yelp_dataset/yelp_academic_dataset_business.json'
# review_file = 'yelp_dataset/yelp_academic_dataset_review.json'

# # cafes_df = load_business_data(business_file, engine)
# reviews_df = load_review_data(review_file, engine)


import pandas as pd
from sqlalchemy.orm import sessionmaker
from sqlalchemy.sql import text
from sqlalchemy import create_engine
from datetime import datetime

def load_review_data(review_file, engine):
    Session = sessionmaker(bind=engine)
    session = Session()
    try:
        # Fetch valid business IDs from the cafes table
        valid_business_ids = session.execute(text("SELECT business_id FROM cafes")).fetchall()
        valid_business_ids = {row[0] for row in valid_business_ids}

        # Read and process the review file in chunks
        for chunk in pd.read_json(review_file, lines=True, chunksize=10000):
            # Filter reviews for valid business IDs
            chunk_reviews = chunk[chunk['business_id'].isin(valid_business_ids)]

            # Insert filtered reviews into the database
            for _, row in chunk_reviews.iterrows():
                try:
                    session.execute(
                        text("""
                        INSERT INTO reviews (review_id, user_id, business_id, stars, date, text)
                        VALUES (:review_id, :user_id, :business_id, :stars, :date, :text)
                        ON CONFLICT (review_id) DO NOTHING
                        """),
                        {
                            'review_id': row['review_id'],
                            'user_id': row['user_id'],
                            'business_id': row['business_id'],
                            'stars': row['stars'],
                            'date': row['date'].date() if isinstance(row['date'], pd.Timestamp) else datetime.strptime(row['date'], '%Y-%m-%d').date(),
                            'text': row['text']
                        }
                    )
                except Exception as e:
                    print(f"Error inserting review data: {e}")
                    print(f"Problematic row: {row}")
                    session.rollback()
            session.commit()
            print(f"Processed {len(chunk_reviews)} reviews")
    except Exception as e:
        print(f"Error loading review data: {e}")
    finally:
        session.close()

# Usage
if __name__ == "__main__":
    engine = create_engine('postgresql://postgres:admin@localhost/yelp')
    review_file = 'yelp_dataset/yelp_academic_dataset_review.json'
    load_review_data(review_file, engine)