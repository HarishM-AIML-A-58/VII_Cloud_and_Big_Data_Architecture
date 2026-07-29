import os
from flask import Flask, jsonify, render_template_string

app = Flask(__name__)

HTML_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>Google App Engine Cloud App</title>
    <style>
        body { font-family: Arial, sans-serif; background-color: #f4f7f6; margin: 40px; color: #333; }
        .card { background: white; padding: 30px; border-radius: 8px; box-shadow: 0 4px 6px rgba(0,0,0,0.1); max-width: 600px; margin: auto; }
        h1 { color: #4285F4; }
        .badge { background: #34A853; color: white; padding: 5px 10px; border-radius: 4px; font-weight: bold; }
        ul { line-height: 1.8; }
    </style>
</head>
<body>
    <div class="card">
        <h1>Google App Engine Flask Web Application</h1>
        <p>Status: <span class="badge">ACTIVE</span></p>
        <p>Welcome to Google App Engine PaaS Cloud Deployment demonstration!</p>
        <h3>Application Capabilities:</h3>
        <ul>
            <li><strong>Route /</strong>: Main landing portal</li>
            <li><strong>Route /api/info</strong>: App Environment Metadata JSON</li>
            <li><strong>Route /health</strong>: Cloud Health Check</li>
        </ul>
    </div>
</body>
</html>
"""

@app.route("/")
def hello():
    return render_template_string(HTML_TEMPLATE)

@app.route("/api/info")
def info():
    return jsonify({
        "app_name": "GAE Hello World Cloud Demo",
        "platform": "Google App Engine (Python 3.9 Runtime)",
        "status": "Healthy",
        "author": "IT23731 Cloud and Big Data Architecture Student"
    })

@app.route("/health")
def health():
    return jsonify({"status": "UP", "code": 200})

if __name__ == "__main__":
    port = int(os.environ.get("PORT", 8080))
    app.run(host="127.0.0.1", port=port, debug=True)
