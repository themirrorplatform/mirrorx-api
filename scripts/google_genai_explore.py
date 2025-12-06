import os
import google.generativeai as genai
from google.oauth2 import service_account

keyfile = os.getenv('GOOGLE_APPLICATION_CREDENTIALS') or 'mirrorx-workers-ab0d14c8188b.json'
creds = service_account.Credentials.from_service_account_file(keyfile)
genai.configure(credentials=creds)

print('Listing models and supported generation methods...')
gen_models = list(genai.list_models())
for m in gen_models:
    print('MODEL ID:', getattr(m, 'name', None))
    print('  display_name:', getattr(m, 'display_name', None))
    print('  methods:', getattr(m, 'supported_generation_methods', None))

# Try to find a text/generation-capable model
chosen = None
for m in gen_models:
    methods = getattr(m, 'supported_generation_methods', []) or []
    if any(x.lower().find('gen') != -1 or x.lower().find('chat') != -1 for x in methods):
        chosen = getattr(m, 'name', None)
        break

if not chosen and gen_models:
    # fallback to a common model id
    chosen = 'gemini-1.5'

print('\nChosen model for test:', chosen)

print('\nAttempting genai.responder.respond...')
try:
    if hasattr(genai, 'responder') and hasattr(genai.responder, 'respond'):
        resp = genai.responder.respond(model=chosen, prompt='Say hello in one sentence.')
        print('responder.respond OK:', resp)
    else:
        print('responder.respond not available on module')
except Exception as e:
    print('responder.respond failed:', type(e), e)

print('\nAttempting ChatSession flow...')
try:
    if hasattr(genai, 'ChatSession'):
        try:
            sess = genai.ChatSession.create(model=chosen)
        except Exception:
            sess = genai.ChatSession(model=chosen)
        print('session created:', type(sess))
        try:
            if hasattr(sess, 'send_message'):
                r = sess.send_message('Say hello in one sentence.')
                print('send_message response:', r)
            elif hasattr(sess, 'send'):
                r = sess.send('Say hello in one sentence.')
                print('send response:', r)
            else:
                print('ChatSession available but no send method found; session dir:', dir(sess))
        except Exception as e:
            print('ChatSession send failed:', type(e), e)
    else:
        print('ChatSession not available')
except Exception as e:
    print('ChatSession flow failed:', type(e), e)
