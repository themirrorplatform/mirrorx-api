import os
import json
import httpx
from google.oauth2 import service_account
from google.auth.transport.requests import Request

GEMINI_URL = os.getenv("GEMINI_URL", "https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent")
GOOGLE_APPLICATION_CREDENTIALS = os.getenv("GOOGLE_APPLICATION_CREDENTIALS")

scopes = ["https://www.googleapis.com/auth/cloud-platform"]
creds = service_account.Credentials.from_service_account_file(GOOGLE_APPLICATION_CREDENTIALS, scopes=scopes)
creds.refresh(Request())

headers = {
    "Authorization": f"Bearer {creds.token}",
    "Content-Type": "application/json",
}

body = {
    "contents": [
        {"parts": [{"text": "{\"test\": true, \"message\": \"hello\"}"}]}
    ]
}

print('Calling', GEMINI_URL)
print('Using service account:', creds.service_account_email if hasattr(creds, 'service_account_email') else 'unknown')

with httpx.Client(timeout=30) as client:
    resp = client.post(GEMINI_URL, headers=headers, json=body)
    print('status_code=', resp.status_code)
    try:
        print('response_json=', json.dumps(resp.json(), indent=2))
    except Exception:
        print('response_text=', resp.text)
