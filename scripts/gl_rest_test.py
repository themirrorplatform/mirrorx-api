from google.ai import generativelanguage_v1beta2 as gl
from google.oauth2 import service_account
import os

keyfile = os.getenv('GOOGLE_APPLICATION_CREDENTIALS') or 'mirrorx-workers-ab0d14c8188b.json'
creds = service_account.Credentials.from_service_account_file(keyfile)

client = gl.TextServiceClient(credentials=creds)
req = gl.GenerateTextRequest(model='models/gemini-2.5-flash', input=gl.GenerateTextRequest.Input(text='Say hello in one sentence.'))
print('Sending GenerateTextRequest...')
resp = client.generate_text(request=req)
print('Response:', resp)
