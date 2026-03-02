import os
from flask import Flask, render_template, jsonify

app = Flask(__name__)

@app.route('/')
def home():
    return render_template('index.html')

@app.route('/api/hello')
def hello_api():
    return jsonify({'message': 'Hello from Flask API!'})

@app.route('/about')
def about():
    return '<h1>About Page</h1><p>This is a simple Flask application.</p>'

if __name__ == '__main__':
    # Get configuration from environment variables with fallbacks
    host = os.environ.get('FLASK_HOST', '0.0.0.0')
    port = int(os.environ.get('FLASK_PORT', '5000'))
    debug = os.environ.get('FLASK_DEBUG', 'False').lower() in ('true', '1', 'yes', 'on')
    
    app.run(debug=debug, host=host, port=port)