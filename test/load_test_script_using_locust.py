from locust import HttpUser, task, between

class CafeRecommendationUser(HttpUser):
    wait_time = between(1, 5)

    def on_start(self):
        # Login
        self.client.post("/login", json={
            "email": "test@example.com",
            "password": "password123"
        })

    @task(3)
    def view_recommendations(self):
        self.client.get("/recommendations")

    @task(2)
    def search_cafes(self):
        self.client.get("/cafes?city=New+York")

    @task(1)
    def submit_review(self):
        self.client.post("/submit_review", json={
            "business_id": "abc123",
            "stars": 4,
            "text": "Great coffee and atmosphere!"
        })

    @task(1)
    def view_user_profile(self):
        self.client.get("/user_info")