"""Offline Telethon substitute, loaded only by test fixtures/worker launchers."""
import hashlib
import json
import os
from pathlib import Path
from types import SimpleNamespace


class UpdateMessageID:
    def __init__(self, random_id, id):
        self.random_id, self.id = random_id, id


types = SimpleNamespace(InputMediaUploadedDocument=lambda **kw: kw,
                        DocumentAttributeFilename=lambda name: name, UpdateMessageID=UpdateMessageID)
functions = SimpleNamespace(messages=SimpleNamespace(SendMediaRequest=lambda **kw: kw))


class TelegramClient:
    def __init__(self, *args, **kwargs): pass
    async def connect(self): pass
    async def disconnect(self): pass
    async def is_user_authorized(self): return True
    async def get_me(self): return SimpleNamespace(bot=True, username='thabit_mushaf_bot', id=123)
    async def get_input_entity(self, channel): return SimpleNamespace(channel_id=456)
    async def upload_file(self, path): return hashlib.sha256(Path(path).read_bytes()).hexdigest()

    async def __call__(self, request):
        path = Path(os.environ['FAKE_TELEGRAM_STATE'])
        state = json.loads(path.read_text()) if path.exists() else {'attempts': [], 'messages': {}}
        key = str(request['random_id'])
        state['attempts'].append(key)
        failure = os.environ.get('FAKE_FAILURE')
        first = key not in state['messages']
        if failure != 'send' and first:
            state['messages'][key] = {'id': len(state['messages']) + 42,
                                      'sha256': request['media']['file'], 'caption': request['message']}
        path.write_text(json.dumps(state))
        if failure == 'send' or (failure == 'ack' and first):
            raise RuntimeError('injected transport failure')
        return SimpleNamespace(updates=[UpdateMessageID(request['random_id'], state['messages'][key]['id'])])
