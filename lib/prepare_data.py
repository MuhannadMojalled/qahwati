from scipy.sparse import coo_matrix

def prepare_interactions(cafe_reviews_df):
    user_ids = cafe_reviews_df['user_id'].astype('category').cat.codes
    cafe_ids = cafe_reviews_df['business_id'].astype('category').cat.codes
    interactions = coo_matrix((cafe_reviews_df['stars'], (user_ids, cafe_ids)))
    interactions = interactions.tocoo().copy()  # Ensure the matrix is writable
    print(f"COO interactions matrix created with shape: {interactions.shape}")
    return interactions
