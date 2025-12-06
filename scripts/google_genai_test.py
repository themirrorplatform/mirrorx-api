import os
import google.generativeai as genai
from google.oauth2 import service_account
from google.auth.transport.requests import Request

keyfile = os.getenv('GOOGLE_APPLICATION_CREDENTIALS') or 'mirrorx-workers-ab0d14c8188b.json'
creds = service_account.Credentials.from_service_account_file(keyfile)
# configure client with credentials
try:
    genai.configure(api_key=None, credentials=creds)
except Exception as e:
    print('configure error', e)

print('configured; attempting to generate via client API...')
try:
    # new client API surfaces may expose 'Client' or 'chat' helpers; try chat.create then text.generate
    if hasattr(genai, 'chat'):
        resp = genai.chat.create(model='gemini-1.5', messages=[{"role":"user","content":"Say hello in one sentence."}])
        print('chat response:', resp)
    elif hasattr(genai, 'TextGenerationClient'):
        client = genai.TextGenerationClient()
        resp = client.generate(model='models/text-bison-001', input='Say hello in one sentence.')
        print('client response:', resp)
    else:
        print('No known generate API on google.generativeai; attempting other entrypoints...')
        tried = False
        # Try ChatSession
        try:
            if hasattr(genai, 'ChatSession'):
                print('Attempting ChatSession.create...')
                try:
                    sess = genai.ChatSession.create(model='gemini-1.5')
                except Exception:
                    sess = genai.ChatSession(model='gemini-1.5')
                print('session created:', type(sess))
                if hasattr(sess, 'send_message'):
                    resp = sess.send_message('Say hello in one sentence.')
                    print('ChatSession.send_message response:', resp)
                    tried = True
                elif hasattr(sess, 'send'):
                    resp = sess.send('Say hello in one sentence.')
                    print('ChatSession.send response:', resp)
                    tried = True
        except Exception as e:
            print('ChatSession attempt failed:', e)

        # Try responder helper
        try:
            if hasattr(genai, 'responder') and hasattr(genai.responder, 'respond'):
                print('Attempting genai.responder.respond...')
                resp = genai.responder.respond(model='gemini-1.5', prompt='Say hello in one sentence.')
                print('responder.respond response:', resp)
                tried = True
        except Exception as e:
            print('responder attempt failed:', e)

        if not tried:
            print('No working generation entrypoint found; module contents:', dir(genai))
except Exception as e:
    print('generation error:', type(e), e)

print('\nAttempting to list available models...')
try:
    models = genai.list_models()
    print('models:', models)
except Exception as e:
    print('list_models error:', type(e), e)
