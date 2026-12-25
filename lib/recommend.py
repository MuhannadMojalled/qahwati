import numpy as np

def sample_recommendation(model, interactions, user_ids, user_mapping, cafe_mapping):
    n_users, n_items = interactions.shape

    for user_id in user_ids:
        if user_id >= n_users:
            print(f"Skipping invalid user_id: {user_id}")
            continue

        scores = model.predict(user_id, np.arange(n_items))
        top_items = np.argsort(-scores)

        print(f"User {user_id}")
        print("     Known positives:")
        known_positives = cafe_mapping[interactions.getrow(user_id).indices]
        for x in known_positives[:3]:
            print(f"        {x}")

        print("     Recommended:")
        for x in top_items[:3]:
            if x < len(cafe_mapping):  # Ensure the index is within bounds
                print(f"        {cafe_mapping[x]}")
