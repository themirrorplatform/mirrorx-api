import httpx
import json
from uuid import uuid4

BASE_URL = "http://127.0.0.1:8000"

# 1. Create a user
print("1. Creating user...")
user_resp = httpx.post(f"{BASE_URL}/api/user/create", json={"name": "Tone Test"})
user_id = user_resp.json().get("user_id")
print(f"   User ID: {user_id}")

# 2. Post a reflection
print("\n2. Posting reflection...")
reflect_resp = httpx.post(
    f"{BASE_URL}/api/reflect",
    json={"user_id": user_id, "reflection_text": "I feel anxious and uncertain about my future."},
    timeout=60
)
print(f"   Status: {reflect_resp.status_code}")
reflect_data = reflect_resp.json()
print(f"   Full response: {json.dumps(reflect_data, indent=2)}")

# 3. Fetch history
print("\n3. Fetching history...")
history_resp = httpx.get(f"{BASE_URL}/api/user/{user_id}/history?limit=10")
history_data = history_resp.json()
print(f"   Status: {history_resp.status_code}")
if history_data.get("items"):
    item = history_data["items"][0]
    print(f"   Full history item: {json.dumps(item, indent=2)}")
