import httpx
import json
from uuid import uuid4

BASE_URL = "http://127.0.0.1:8000"

# 1. Create a user
print("1. Creating user...")
user_resp = httpx.post(f"{BASE_URL}/api/user/create", json={"name": "Test User"})
print(f"   Status: {user_resp.status_code}")
user_data = user_resp.json()
user_id = user_data.get("user_id")
print(f"   User ID: {user_id}")

# 2. Post a reflection
print("\n2. Posting reflection...")
reflection_text = "I've been feeling overwhelmed at work lately. There's a lot of pressure, and I'm struggling to balance my personal life with the demands of my job. I want to do well, but I'm worried about burning out."
reflect_resp = httpx.post(
    f"{BASE_URL}/api/reflect",
    json={"user_id": user_id, "reflection_text": reflection_text},
    timeout=60
)
print(f"   Status: {reflect_resp.status_code}")
reflect_data = reflect_resp.json()
print(f"   Response keys: {list(reflect_data.keys())}")
reflection_id = reflect_data.get("reflection_id")
print(f"   Reflection ID: {reflection_id}")
print(f"   Mirrorback (first 200 chars): {reflect_data.get('mirrorback', '')[:200]}")
print(f"   Tone: {reflect_data.get('tone')}")
print(f"   Lint passed: {reflect_data.get('lint_passed')}")

# 3. Fetch history and check for tone_snapshot
print("\n3. Fetching user history...")
history_resp = httpx.get(f"{BASE_URL}/api/user/{user_id}/history?limit=10")
print(f"   Status: {history_resp.status_code}")
history_data = history_resp.json()
print(f"   History items count: {len(history_data.get('items', []))}")

if history_data.get("items"):
    item = history_data["items"][0]
    print(f"   First item keys: {list(item.keys())}")
    print(f"   reflection_tone_snapshot present: {'reflection_tone_snapshot' in item}")
    if item.get("reflection_tone_snapshot"):
        print(f"   tone_snapshot: {json.dumps(item['reflection_tone_snapshot'], indent=2)}")
    else:
        print("   tone_snapshot: None or empty")

print("\n✓ Test complete!")
