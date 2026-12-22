"""Usage: python3 tests/check_http.py http://127.0.0.1:3000 local"""
import json
import sys
import urllib.request

base = sys.argv[1].rstrip('/') if len(sys.argv) > 1 else 'http://127.0.0.1:3000'
mode = sys.argv[2] if len(sys.argv) > 2 else 'local'
for route, service in [('/health', 'express-frontend'), ('/api/health', 'flask-backend')]:
    with urllib.request.urlopen(base + route, timeout=10) as response:
        data = json.load(response)
        assert response.status == 200 and data == {'status': 'ok', 'service': service}, data
    print('PASS', route)
with urllib.request.urlopen(base + '/api/message', timeout=10) as response:
    data = json.load(response)
    assert data == {'message': 'Hello from Flask!', 'deployment': mode}, data
print('PASS /api/message:', data)
with urllib.request.urlopen(base, timeout=10) as response:
    assert b'AWS Deployment Lab' in response.read()
print('PASS frontend HTML')
