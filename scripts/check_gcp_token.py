from google.oauth2 import service_account
from google.auth.transport.requests import Request
creds = service_account.Credentials.from_service_account_file('mirrorx-workers-ab0d14c8188b.json', scopes=['https://www.googleapis.com/auth/cloud-platform'])
creds.refresh(Request())
print('token_present=', bool(creds.token))
print('token_len=', len(creds.token) if creds.token else 0)
print('project_id=', creds.project_id)
