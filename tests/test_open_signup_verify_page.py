"""Exercise the same browser confirmation path as the Android proof."""
import os
import time

import pytest
from invite_support import LocalPB

pytestmark = pytest.mark.skipif(not os.environ.get('PB_BIN'), reason='set PB_BIN')


def test_captured_email_uses_real_confirmation_page():
    from open_signup_live_proof import verify_email_link
    pb = LocalPB(owner='')
    try:
        address = 'verify-page@test.local'
        assert pb.signup(address)[0] == 201
        token = pb.login(address)
        user = pb.request('POST', '/api/collections/users/auth-refresh', token=token)[1]['record']
        assert user['verified'] is False
        for _ in range(50):
            messages = [raw for raw in pb.smtp.messages if address.encode() in raw]
            if messages: break
            time.sleep(.1)
        assert messages, 'signup mail missing'
        verify_email_link(pb.base, messages[-1])
        status, confirmed = pb.request('GET', '/api/collections/users/records/' + user['id'], token=token)
        assert status == 200 and confirmed['verified'] is True
    finally:
        pb.close()
