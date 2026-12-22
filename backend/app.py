import os
from flask import Flask, jsonify

app = Flask(__name__)


@app.get('/api/health')
def health():
    return jsonify(status='ok', service='flask-backend')


@app.get('/api/message')
def message():
    return jsonify(message='Hello from Flask!', deployment=os.getenv('DEPLOYMENT_MODE', 'local'))


if __name__ == '__main__':
    app.run(host='127.0.0.1', port=int(os.getenv('PORT', '5000')))
