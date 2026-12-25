import requests
import time
import statistics

BASE_URL = "http://localhost:5001"
NUM_REQUESTS = 100

def measure_response_time(endpoint, method="GET", data=None):
    url = f"{BASE_URL}{endpoint}"
    times = []

    for _ in range(NUM_REQUESTS):
        start_time = time.time()
        if method == "GET":
            response = requests.get(url)
        elif method == "POST":
            response = requests.post(url, json=data)
        end_time = time.time()

        if response.status_code == 200:
            times.append(end_time - start_time)
        else:
            print(f"Request failed with status code: {response.status_code}")

    return {
        "min": min(times),
        "max": max(times),
        "avg": statistics.mean(times),
        "median": statistics.median(times)
    }

# Test login endpoint
login_data = {"email": "test@example.com", "password": "password123"}
login_times = measure_response_time("/login", method="POST", data=login_data)
print("Login API Response Times:")
print(f"Min: {login_times['min']:.4f}s")
print(f"Max: {login_times['max']:.4f}s")
print(f"Avg: {login_times['avg']:.4f}s")
print(f"Median: {login_times['median']:.4f}s")

# Test recommendations endpoint
recommendations_times = measure_response_time("/recommendations")
print("\nRecommendations API Response Times:")
print(f"Min: {recommendations_times['min']:.4f}s")
print(f"Max: {recommendations_times['max']:.4f}s")
print(f"Avg: {recommendations_times['avg']:.4f}s")
print(f"Median: {recommendations_times['median']:.4f}s")

# Test cafe search endpoint
search_times = measure_response_time("/cafes?city=New+York")
print("\nCafe Search API Response Times:")
print(f"Min: {search_times['min']:.4f}s")
print(f"Max: {search_times['max']:.4f}s")
print(f"Avg: {search_times['avg']:.4f}s")
print(f"Median: {search_times['median']:.4f}s")